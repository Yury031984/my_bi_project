import os
import clickhouse_connect
from clickhouse_connect import common

common.set_setting("naive_datetime_insert", "server")

CH_HOST     = os.getenv("CH_HOST", "localhost")
CH_PORT     = int(os.getenv("CH_PORT", "8123"))
CH_USER     = os.getenv("CH_USER", "analytics")
CH_PASSWORD = os.getenv("CH_PASSWORD", "")
CH_DATABASE = os.getenv("CH_DATABASE", "tumodo")


def get_client(database: str | None = None):
    return clickhouse_connect.get_client(
        host=CH_HOST,
        port=CH_PORT,
        username=CH_USER,
        password=CH_PASSWORD,
        database=database or CH_DATABASE,
        connect_timeout=10,
        send_receive_timeout=600,
        tz_source="local",
    )
