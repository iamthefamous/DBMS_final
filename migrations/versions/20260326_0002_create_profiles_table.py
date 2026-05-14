"""create profiles table

Revision ID: 20260326_0002
Revises: 20260326_0001
Create Date: 2026-03-26 13:00:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name


# revision identifiers, used by Alembic.
revision: str = "20260326_0002"
down_revision: Union[str, None] = "20260326_0001"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    profiles_table = qualified_name(schema_name, "profiles")
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {profiles_table} (
                user_id UUID PRIMARY KEY,
                email VARCHAR(320),
                display_name VARCHAR(120),
                avatar_url TEXT,
                bio TEXT,
                timezone VARCHAR(80),
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
            )
            """
        )
    )


def downgrade() -> None:
    op.execute(
        sa.text(f"DROP TABLE {qualified_name(get_app_schema_name(), 'profiles')}")
    )
