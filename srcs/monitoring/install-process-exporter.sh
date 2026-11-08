#!/usr/bin/env bash
# Run as root inside the target WSL. Only the exporter is restarted.
set -euo pipefail
node="${1:?Usage: sudo bash install-process-exporter.sh NODE}"
case "$node" in 199|200|201|202|203|204|205|206) ;; *) exit 2;; esac
[[ $EUID -eq 0 ]] || { echo 'Run with sudo'; exit 1; }
base="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
for source in process-exporter.yml process-exporter.override.conf; do
    [[ -s "$base/$source" ]] || { echo "Missing $source"; exit 1; }
done
if ! dpkg-query -W -f='${Status}' prometheus-process-exporter 2>/dev/null | grep -qx 'install ok installed'; then
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y prometheus-process-exporter
fi
backup="/var/backups/metaverse-process-exporter/$(date -u +%Y%m%dT%H%M%SZ)"
install -d -m 700 "$backup"
for file in /etc/prometheus/process-exporter.yml /etc/default/prometheus-process-exporter /etc/systemd/system/prometheus-process-exporter.service.d/override.conf; do
    if [[ -f "$file" ]]; then cp --parents "$file" "$backup"; fi
done
install -d -m 755 /etc/prometheus /etc/systemd/system/prometheus-process-exporter.service.d
install -m 644 "$base/process-exporter.yml" /etc/prometheus/process-exporter.yml
install -m 644 "$base/process-exporter.override.conf" /etc/systemd/system/prometheus-process-exporter.service.d/override.conf
listen=0.0.0.0:9256
[[ "$node" != 206 ]] || listen=127.0.0.1:9256
if [[ "$node" == 199 || "$node" == 200 ]]; then
    command -v iptables >/dev/null
    command -v ip6tables >/dev/null
    cat > /etc/systemd/system/metaverse-process-firewall.service <<'UNIT'
[Unit]
Description=Restrict mirrored WSL process metrics to monitoring node
Before=prometheus-process-exporter.service
After=network.target
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -ec 'iptables -N MV_PROCESS 2>/dev/null || true; iptables -F MV_PROCESS; iptables -A MV_PROCESS -i lo -j ACCEPT; iptables -A MV_PROCESS -s 192.168.0.206/32 -j ACCEPT; iptables -A MV_PROCESS -j REJECT; iptables -C INPUT -p tcp --dport 9256 -j MV_PROCESS 2>/dev/null || iptables -I INPUT 1 -p tcp --dport 9256 -j MV_PROCESS; ip6tables -N MV_PROCESS 2>/dev/null || true; ip6tables -F MV_PROCESS; ip6tables -A MV_PROCESS -i lo -j ACCEPT; ip6tables -A MV_PROCESS -j REJECT; ip6tables -C INPUT -p tcp --dport 9256 -j MV_PROCESS 2>/dev/null || ip6tables -I INPUT 1 -p tcp --dport 9256 -j MV_PROCESS'
[Install]
WantedBy=multi-user.target
UNIT
    systemctl daemon-reload
    systemctl enable metaverse-process-firewall
    systemctl restart metaverse-process-firewall
fi
printf 'ARGS="-config.path=/etc/prometheus/process-exporter.yml -web.listen-address=%s -threads=false -children=false -gather-smaps=true"\n' "$listen" > /etc/default/prometheus-process-exporter
systemctl daemon-reload
systemctl enable prometheus-process-exporter
systemctl restart prometheus-process-exporter
systemctl is-active --quiet prometheus-process-exporter
echo "Process exporter installed for home-$node. LAN firewall and Prometheus targets are separate."
