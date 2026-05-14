import json
from typing import Any

from app.utils.config import get_env_config


def get_app_schema_name() -> str:
    return get_env_config().APP_SCHEMA


def quote_identifier(identifier: str) -> str:
    escaped_identifier = identifier.replace('"', '""')
    return f'"{escaped_identifier}"'


def qualified_name(schema_name: str, identifier: str) -> str:
    return f"{quote_identifier(schema_name)}.{quote_identifier(identifier)}"


def quote_literal(value: str) -> str:
    escaped_value = value.replace("'", "''")
    return f"'{escaped_value}'"


def sql_bool(value: bool) -> str:
    return "TRUE" if value else "FALSE"


def sql_jsonb(value: Any) -> str:
    payload = json.dumps(value, separators=(",", ":"))
    return f"{quote_literal(payload)}::jsonb"


def sql_uuid(value: Any) -> str:
    return f"{quote_literal(str(value))}::uuid"
