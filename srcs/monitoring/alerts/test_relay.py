"""No network requests; verify notification lifecycle and persistence."""
import copy
import tempfile
import unittest
from pathlib import Path
from relay import Relay, format_process_context, process_query


def alert(kind='availability', status='firing', start='2026-11-08T09:00:00Z'):
    return {'status': status, 'startsAt': start, 'labels': {
        'project': 'metaverse', 'kind': kind, 'node': 'home-203', 'alertname': 'test'},
        'annotations': {'summary': 'test'}, 'values': {'A': 65}}


class LifecycleTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.path = str(Path(self.directory.name) / 'state.db')
        self.messages, self.now = [], 1000
        self.relay = Relay(self.path, self.messages.append, lambda: self.now)

    def tearDown(self):
        self.relay.db.close()
        self.directory.cleanup()

    def emit(self, item):
        self.relay.handle({'alerts': [item]})

    def test_down_once_recovery_once_and_new_incident(self):
        self.emit(alert()); self.now += 90000; self.emit(alert())
        self.assertEqual(len(self.messages), 1)
        self.relay.db.close()
        self.relay = Relay(self.path, self.messages.append, lambda: self.now)
        self.emit(alert()); self.assertEqual(len(self.messages), 1)
        self.emit(alert(status='resolved')); self.emit(alert(status='resolved'))
        self.assertEqual(len(self.messages), 2)
        self.emit(alert()); self.assertEqual(len(self.messages), 2)
        self.emit(alert(start='2026-11-09T09:00:00Z'))
        self.assertEqual(len(self.messages), 3)

    def test_resource_repeats_after_ten_minutes(self):
        self.emit(alert('resource')); self.now += 599; self.emit(alert('resource'))
        self.assertEqual(len(self.messages), 1)
        self.now += 1; self.emit(alert('resource'))
        self.assertEqual(len(self.messages), 2)
        self.emit(alert('resource', 'resolved'))
        self.assertEqual(len(self.messages), 3)

    def test_failure_is_not_recorded_as_delivered(self):
        def fail(_): raise OSError('offline')
        self.relay.send = fail
        with self.assertRaises(OSError): self.emit(alert())
        self.relay.send = self.messages.append
        self.emit(alert()); self.assertEqual(len(self.messages), 1)

    def test_recovery_without_notified_failure_is_ignored(self):
        self.emit(alert(status='resolved')); self.assertEqual(self.messages, [])

    def test_disappeared_series_is_not_a_recovery(self):
        self.emit(alert())
        missing = alert(status='resolved')
        missing['annotations']['grafana_state_reason'] = 'MissingSeries'
        self.emit(missing)
        self.assertEqual(len(self.messages), 1)

    def test_invalid_batch_sends_nothing(self):
        bad = copy.deepcopy(alert()); bad['labels']['project'] = 'other'
        with self.assertRaises(ValueError): self.relay.handle({'alerts': [alert(), bad]})
        self.assertEqual(self.messages, [])

    def test_context_only_for_new_resource_notifications(self):
        calls = []
        def context(node):
            calls.append(node)
            return '\nKafka: CPU 3.0% / 메모리(PSS) 12.0%'
        self.relay.context = context
        self.emit(alert('resource')); self.emit(alert('resource'))
        self.assertEqual(calls, ['home-203'])
        self.assertIn('Kafka:', self.messages[0])
        self.emit(alert('resource', 'resolved'))
        self.emit(alert())
        self.assertEqual(len(calls), 1)

    def test_context_failure_does_not_drop_resource_warning(self):
        def fail(_): raise TimeoutError()
        self.relay.context = fail
        self.emit(alert('resource'))
        self.assertIn('서비스별 지표 조회 실패', self.messages[0])


class ProcessContextTests(unittest.TestCase):
    @staticmethod
    def sample(measure, value, group=None):
        metric = {'measure': measure}
        if group: metric['groupname'] = group
        return {'metric': metric, 'value': [1000, str(value)]}

    def test_offline_never_displays_stale_service_values(self):
        rows = [self.sample('process_up', 0), self.sample('node_up', 1),
                self.sample('cpu', 50, 'kafka'), self.sample('processes', 1, 'kafka')]
        result = format_process_context(rows)
        self.assertIn('수집 상태 확인 필요', result)
        self.assertNotIn('50.0%', result)

    def test_pss_missing_and_inactive_groups(self):
        rows = [self.sample('process_up', 1), self.sample('node_up', 1),
                self.sample('processes', 1, 'kafka'), self.sample('cpu', 2, 'kafka'),
                self.sample('memory', 'NaN', 'kafka'),
                self.sample('processes', 0, 'postgresql')]
        result = format_process_context(rows)
        self.assertIn('Kafka: CPU 2.0% / 메모리(PSS) 미수집', result)
        self.assertNotIn('PostgreSQL:', result)
        self.assertIn('원인 확정은 아님', result)

    def test_query_restricts_nodes_and_normalizes_cpu(self):
        with self.assertRaises(ValueError): process_query('home-999')
        query = process_query('home-200')
        self.assertIn('node="home-200"', query)
        self.assertIn('proportionalResident', query)
        self.assertIn('scalar(count(node_cpu_seconds_total', query)


if __name__ == '__main__':
    unittest.main()
