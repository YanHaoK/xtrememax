import importlib.util
import json
import os
from pathlib import Path
import sys
import types
import unittest
from unittest.mock import MagicMock, patch

ROOT = Path(__file__).resolve().parents[2]
# Test doubles ensure these tests cannot make AWS or MySQL calls.
sys.modules['boto3'] = types.SimpleNamespace(client=MagicMock())
sys.modules['pymysql'] = types.SimpleNamespace(connect=MagicMock())
spec = importlib.util.spec_from_file_location('db_initializer', ROOT / 'school-cloud-platform/bootstrap/database/handler.py')
initializer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(initializer)


class MissingSecret(Exception):
    pass


class BootstrapTests(unittest.TestCase):
    def setUp(self):
        self.sm = MagicMock()
        self.sm.exceptions.ResourceNotFoundException = MissingSecret
        self.conn = MagicMock()
        initializer.boto3.client.reset_mock()
        initializer.pymysql.connect.reset_mock()
        initializer.boto3.client.return_value = self.sm
        initializer.pymysql.connect.return_value = self.conn
        self.env = patch.dict(os.environ, {'MASTER_SECRET_ARN':'master', 'APP_SECRET_ARN':'app', 'DB_HOST':'private-db'})
        self.env.start()
        self.addCleanup(self.env.stop)
        self.tls = patch.object(initializer.ssl, 'create_default_context', return_value='verified-tls-context')
        self.tls.start()
        self.addCleanup(self.tls.stop)
        self.master = {'username':'dbadmin', 'password':'never-return-this'}
        self.app = {'username':'wordpress_app','password':'stable-app-password','dbname':'wordpress','host':'private-db','salts':{'AUTH_KEY':'stable-salt'}}

    def invoke(self):
        return initializer.handler({'operation':'ensure_wordpress_user'}, None)

    def test_first_run_persists_secret_and_grants_only_schema(self):
        self.sm.get_secret_value.side_effect = [{'SecretString':json.dumps(self.master)}, MissingSecret()]
        result = self.invoke()
        app = json.loads(self.sm.put_secret_value.call_args.kwargs['SecretString'])
        self.assertEqual(len(app['password']), 48)
        self.assertEqual(set(app['salts']), set(initializer.SALT_KEYS))
        statements = [call.args[0] for call in self.conn.cursor.return_value.__enter__.return_value.execute.call_args_list]
        self.assertIn('ON wordpress.*', statements[-1])
        self.assertNotIn('GRANT ALL', statements[-1])
        self.assertEqual(result, {'status':'ready'})
        self.assertNotIn(self.master['password'], json.dumps(result))
        self.assertEqual(initializer.pymysql.connect.call_args.kwargs['ssl'], 'verified-tls-context')

    def test_retry_reuses_password_and_salts(self):
        self.sm.get_secret_value.side_effect = [{'SecretString':json.dumps(self.master)}, {'SecretString':json.dumps(self.app)}]
        self.invoke()
        self.sm.put_secret_value.assert_not_called()
        calls = self.conn.cursor.return_value.__enter__.return_value.execute.call_args_list
        self.assertEqual(calls[1].args[1], ('stable-app-password',))

    def test_replacement_updates_host_without_rotating_password(self):
        self.app['host'] = 'old-db'
        self.sm.get_secret_value.side_effect = [{'SecretString':json.dumps(self.master)}, {'SecretString':json.dumps(self.app)}]
        self.invoke()
        updated = json.loads(self.sm.put_secret_value.call_args.kwargs['SecretString'])
        self.assertEqual(updated['host'], 'private-db')
        self.assertEqual(updated['password'], self.app['password'])

    def test_unexpected_identity_is_rejected(self):
        self.app['username'] = 'dbadmin'
        self.sm.get_secret_value.side_effect = [{'SecretString':json.dumps(self.master)}, {'SecretString':json.dumps(self.app)}]
        with self.assertRaises(ValueError):
            self.invoke()
        initializer.pymysql.connect.assert_not_called()

    def test_unsupported_operation_is_rejected_before_aws_access(self):
        with self.assertRaises(ValueError):
            initializer.handler({'operation':'drop_database'}, None)
        initializer.boto3.client.assert_not_called()


if __name__ == '__main__':
    unittest.main()
