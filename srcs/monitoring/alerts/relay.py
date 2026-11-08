"""Local Grafana -> Discord relay with persistent per-incident deduplication."""
import hashlib
import hmac
import json
import math
import os
import re
import sqlite3
import time
import urllib.request
import urllib.parse
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

NAMES = {
    'home-199': '이동 서버 · 199', 'home-200': '서비스 서버 · 200',
    'home-201': 'Kafka·PostgreSQL · 201', 'home-202': 'Kafka·PostgreSQL · 202',
    'home-203': 'Kafka·PostgreSQL · 203', 'home-204': '광고 서버 · 204',
    'home-205': '포인트 동기화 · 205', 'home-206': '모니터링 서버 · 206',
}

SERVICE_NAMES = {
    'kafka': 'Kafka', 'postgresql': 'PostgreSQL', 'kafka-connect': 'Kafka Connect',
    'patroni': 'Patroni', 'etcd': 'etcd', 'haproxy': 'HAProxy', 'nginx': 'Nginx',
    'redis': 'Redis', 'django-asgi': 'Django/ASGI', 'campus-jobs': 'Campus Jobs',
    'app-launcher': '앱 실행기', 'prometheus': 'Prometheus', 'grafana': 'Grafana',
    'grafana-plugins': 'Grafana 플러그인', 'alert-relay': '알림 중계',
    'node-exporter': 'Node Exporter', 'process-exporter': 'Process Exporter',
    'cloudflared': 'Cloudflared', 'tailscale': 'Tailscale',
}


def process_query(node):
    if node not in NAMES:
        raise ValueError('Unknown home node')
    selector = f'job="home-process",environment="home",node="{node}"'
    host = f'job="node",environment="home",node="{node}"'
    expressions = {
        'cpu': f'100 * sum by (groupname) (rate(namedprocess_namegroup_cpu_seconds_total{{{selector}}}[1m])) / scalar(count(node_cpu_seconds_total{{{host},mode="idle"}}))',
        'memory': f'100 * sum by (groupname) (namedprocess_namegroup_memory_bytes{{{selector},memtype="proportionalResident"}}) / scalar(max(node_memory_MemTotal_bytes{{{host}}}))',
        'processes': f'sum by (groupname) (namedprocess_namegroup_num_procs{{{selector}}})',
        'process_up': f'min(up{{{selector}}})',
        'node_up': f'min(up{{{host}}})',
    }
    return ' or '.join(f'label_replace(({expr}), "measure", "{key}", "__name__", ".*")'
                       for key, expr in expressions.items())


def format_process_context(result):
    groups, health = {}, {}
    for sample in result:
        metric = sample['metric']
        value = float(sample['value'][1])
        if not math.isfinite(value):
            continue
        measure = metric.get('measure')
        group = metric.get('groupname')
        if group in SERVICE_NAMES:
            groups.setdefault(group, {})[measure] = value
        elif measure in ('process_up', 'node_up'):
            health[measure] = value
    if health.get('process_up') != 1 or health.get('node_up') != 1:
        return '\n서비스별 지표: 수집 상태 확인 필요 (0%로 간주하지 않음)'
    active = [(name, stats) for name, stats in groups.items() if stats.get('processes', 0) > 0]
    active.sort(key=lambda item: max(item[1].get('cpu', 0), item[1].get('memory', 0)), reverse=True)
    if not active:
        return '\n서비스별 지표: 등록된 실행 프로세스 없음'
    lines = ['\n조회 시점 서비스 사용량 · WSL 전체 자원 대비']
    for name, stats in active[:8]:
        cpu = f'{stats["cpu"]:.1f}%' if 'cpu' in stats else '미수집'
        memory = f'{stats["memory"]:.1f}%' if 'memory' in stats else '미수집'
        lines.append(f'• {SERVICE_NAMES[name]}: CPU {cpu} / 메모리(PSS) {memory}')
    if len(active) > 8:
        lines.append(f'외 {len(active) - 8}개 그룹 생략')
    lines.append('관측한 서비스 비교이며 원인 확정은 아님. 디스크 사용 원인은 별도 확인.')
    return '\n'.join(lines)


def process_context(node):
    query = urllib.parse.urlencode({'query': process_query(node)})
    with urllib.request.urlopen('http://127.0.0.1:9090/api/v1/query?' + query, timeout=3) as response:
        payload = json.load(response)
    if payload.get('status') != 'success' or payload['data'].get('resultType') != 'vector':
        raise ValueError('Prometheus query failed')
    context = format_process_context(payload['data']['result'])
    if node in ('home-204', 'home-205'):
        context += '\n광고·포인트 앱은 현재 배포 전이며 앱별 수집 설정은 배포 시 확인 필요.'
    return context


def credential(name):
    return (Path(os.environ['CREDENTIALS_DIRECTORY']) / name).read_text().strip()


def discord_send(content):
    url = credential('discord-webhook')
    if not re.fullmatch(r'https://(?:discord\.com|discordapp\.com)/api/webhooks/\d+/[A-Za-z0-9_-]+(?:\?[^\s]*)?', url):
        raise RuntimeError('Discord webhook is not configured')
    # wait=true asks Discord to acknowledge that a message was created.
    url = url.split('?', 1)[0] + '?wait=true'
    body = json.dumps({'content': content[:1900], 'allowed_mentions': {'parse': []}}).encode()
    request = urllib.request.Request(url, data=body, headers={
        'Content-Type': 'application/json', 'User-Agent': 'MetaverseMonitoring/1.0'})
    with urllib.request.urlopen(request, timeout=10) as response:
        if response.status != 200:
            raise RuntimeError('Discord did not acknowledge message creation')


class Relay:
    def __init__(self, database, send=discord_send, clock=time.time, context=None):
        self.db = sqlite3.connect(database)
        self.send, self.clock = send, clock
        self.context = context
        self.db.execute('''CREATE TABLE IF NOT EXISTS incidents (
            key TEXT PRIMARY KEY, active INTEGER NOT NULL,
            last_sent REAL NOT NULL, touched REAL NOT NULL)''')
        self.db.commit()

    def handle(self, payload):
        alerts = payload.get('alerts')
        if not isinstance(alerts, list) or len(alerts) > 100:
            raise ValueError('Expected at most 100 alerts')
        # Validate the whole batch before sending anything.
        for alert in alerts:
            if not isinstance(alert, dict) or alert.get('status') not in ('firing', 'resolved'):
                raise ValueError('Invalid alert status')
            labels = alert.get('labels', {})
            if not isinstance(labels, dict) or labels.get('project') != 'metaverse':
                raise ValueError('Unexpected project')
            if labels.get('kind') not in ('availability', 'resource') or not alert.get('startsAt'):
                raise ValueError('Missing incident identity')
            if not isinstance(alert.get('annotations', {}), dict):
                raise ValueError('Invalid annotations')
        for alert in alerts:
            self.deliver(alert)

    def deliver(self, alert):
        labels = alert['labels']
        identity = json.dumps([labels, alert['startsAt']], sort_keys=True)
        key = hashlib.sha256(identity.encode()).hexdigest()
        now = self.clock()
        row = self.db.execute('SELECT active,last_sent FROM incidents WHERE key=?', (key,)).fetchone()
        resolved = alert['status'] == 'resolved'
        if resolved and alert.get('annotations', {}).get('grafana_state_reason') in ('MissingSeries', 'Paused'):
            return  # Missing telemetry or a paused rule is not a confirmed recovery.
        if resolved and (row is None or not row[0]):
            # A recovery is only useful after a successfully delivered incident.
            return
        if not resolved and row is not None:
            if not row[0] or labels['kind'] == 'availability' or now - row[1] < 600:
                return
        node = labels.get('node', labels.get('instance', labels.get('environment', '모니터링')))
        name = NAMES.get(node, node)
        title = labels.get('alertname', '모니터링 알림')
        summary = alert.get('annotations', {}).get('summary', '')
        if resolved:
            summary = ('지표 수집이 다시 확인되었습니다.' if labels['kind'] == 'availability'
                       else '사용률 초과 알림 조건이 해제되었습니다.')
        status = '🟢 복구' if resolved else '🔴 경고'
        value = alert.get('values', {}).get('A') if isinstance(alert.get('values', {}), dict) else None
        detail = ''
        if not resolved and labels['kind'] == 'resource' and isinstance(value, (int, float)):
            detail = f'\n현재 사용률: {value:.1f}%'
        if not resolved and labels['kind'] == 'resource' and self.context and node in NAMES:
            try:
                detail += self.context(node)
            except Exception:
                detail += '\n서비스별 지표 조회 실패: 기본 경고는 정상 전달합니다.'
        self.send(f'{status} | {name}\n{title}\n{summary}{detail}')
        self.db.execute('INSERT OR REPLACE INTO incidents VALUES (?,?,?,?)',
                        (key, int(not resolved), now, now))
        # Keep active incidents indefinitely; retain resolved dedup keys for 30 days.
        self.db.execute('DELETE FROM incidents WHERE active=0 AND touched<?', (now - 30 * 86400,))
        self.db.commit()


class Handler(BaseHTTPRequestHandler):
    relay = None
    token = ''

    def log_message(self, *_args):
        pass  # Never log request headers, bodies or webhook credentials.

    def reply(self, status):
        self.send_response(status)
        self.end_headers()

    def do_GET(self):
        self.reply(200 if self.path == '/health' else 404)

    def do_POST(self):
        if self.path != '/grafana':
            return self.reply(404)
        expected = 'Bearer ' + self.token
        if not hmac.compare_digest(self.headers.get('Authorization', ''), expected):
            return self.reply(401)
        try:
            length = int(self.headers.get('Content-Length', '0'))
            if length <= 0 or length > 262144:
                return self.reply(413)
            payload = json.loads(self.rfile.read(length))
            self.relay.handle(payload)
        except (ValueError, TypeError, AttributeError):
            return self.reply(400)
        except Exception:
            # Return a failure so Grafana retries. Exception text may contain the URL.
            print('Notification delivery failed; retry is required', flush=True)
            return self.reply(503)
        self.reply(200)


if __name__ == '__main__':
    Handler.token = credential('relay-token')
    if len(Handler.token) < 32:
        raise SystemExit('Relay token is not configured')
    Handler.relay = Relay('/var/lib/metaverse-alert-relay/incidents.sqlite3', context=process_context)
    server = HTTPServer(('127.0.0.1', 9188), Handler)
    server.timeout = 15
    server.serve_forever()
