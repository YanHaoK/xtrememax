"""Idempotently create a schema-scoped application user; never return/log secrets."""
import json
import os
import secrets
import string
import ssl

import boto3
import pymysql

SALT_KEYS = (
    "AUTH_KEY", "SECURE_AUTH_KEY", "LOGGED_IN_KEY", "NONCE_KEY",
    "AUTH_SALT", "SECURE_AUTH_SALT", "LOGGED_IN_SALT", "NONCE_SALT",
)


def handler(event, context):
    if event.get("operation") != "ensure_wordpress_user":
        raise ValueError("Unsupported operation")
    sm = boto3.client("secretsmanager")
    master = json.loads(sm.get_secret_value(SecretId=os.environ["MASTER_SECRET_ARN"])["SecretString"])
    try:
        app = json.loads(sm.get_secret_value(SecretId=os.environ["APP_SECRET_ARN"])["SecretString"])
    except sm.exceptions.ResourceNotFoundException:
        # A newly-created secret container has no AWSCURRENT version.
        app = {
            "username": "wordpress_app",
            "password": "".join(secrets.choice(string.ascii_letters + string.digits) for _ in range(48)),
            "dbname": "wordpress",
            "host": os.environ["DB_HOST"],
            "salts": {key: secrets.token_hex(32) for key in SALT_KEYS},
        }
        # Persist first: if SQL subsequently fails, retry uses the same credentials.
        sm.put_secret_value(SecretId=os.environ["APP_SECRET_ARN"], SecretString=json.dumps(app))
    if app["username"] != "wordpress_app" or app["dbname"] != "wordpress":
        raise ValueError("Unexpected application identity")
    tls = ssl.create_default_context(cafile=os.path.join(os.path.dirname(__file__), "global-bundle.pem"))
    conn = pymysql.connect(
        host=os.environ["DB_HOST"], user=master["username"], password=master["password"],
        ssl=tls, connect_timeout=15, read_timeout=30, write_timeout=30, autocommit=True,
    )
    try:
        with conn.cursor() as cursor:
            cursor.execute("CREATE USER IF NOT EXISTS 'wordpress_app'@'%%' IDENTIFIED BY %s REQUIRE SSL", (app["password"],))
            cursor.execute("ALTER USER 'wordpress_app'@'%%' IDENTIFIED BY %s REQUIRE SSL", (app["password"],))
            # These cover WordPress installation/upgrades within its own schema only.
            cursor.execute("GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, DROP, ALTER, INDEX ON wordpress.* TO 'wordpress_app'@'%'")
        if app["host"] != os.environ["DB_HOST"]:
            app["host"] = os.environ["DB_HOST"]
            sm.put_secret_value(SecretId=os.environ["APP_SECRET_ARN"], SecretString=json.dumps(app))
    finally:
        conn.close()
    return {"status": "ready"}
