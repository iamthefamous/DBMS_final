"""bootstrap safini api

Revision ID: 20260326_0001
Revises:
Create Date: 2026-03-26 00:00:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name, quote_identifier


# revision identifiers, used by Alembic.
revision: str = "20260326_0001"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    schema = quote_identifier(schema_name)
    app_settings_table = qualified_name(schema_name, "app_settings")
    op.execute(sa.text(f"CREATE SCHEMA IF NOT EXISTS {schema}"))
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {app_settings_table} (
                key VARCHAR(128) PRIMARY KEY,
                value TEXT NOT NULL,
                description TEXT,
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            INSERT INTO {app_settings_table} (key, value, description)
            VALUES ('service_name', 'safini-api', 'Bootstrap service identifier')
            """
        )
    )


def downgrade() -> None:
    schema_name = get_app_schema_name()
    app_settings_table = qualified_name(schema_name, "app_settings")
    op.execute(sa.text(f"DROP TABLE {app_settings_table}"))
    op.execute(sa.text(f"DROP SCHEMA IF EXISTS {quote_identifier(schema_name)}"))
