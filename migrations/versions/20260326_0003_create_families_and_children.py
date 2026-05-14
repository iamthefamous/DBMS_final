"""create families and children

Revision ID: 20260326_0003
Revises: 20260326_0002
Create Date: 2026-03-26 15:00:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name


# revision identifiers, used by Alembic.
revision: str = "20260326_0003"
down_revision: Union[str, None] = "20260326_0002"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    families_table = qualified_name(schema_name, "families")
    children_table = qualified_name(schema_name, "children")
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {families_table} (
                id UUID PRIMARY KEY,
                owner_user_id UUID NOT NULL,
                name VARCHAR(120),
                timezone VARCHAR(80),
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT uq_families_owner_user_id UNIQUE (owner_user_id)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {children_table} (
                id UUID PRIMARY KEY,
                family_id UUID NOT NULL,
                nickname VARCHAR(80) NOT NULL,
                age INTEGER NOT NULL,
                gender VARCHAR(30),
                claimed_by_user_id UUID,
                invite_code VARCHAR(16),
                invite_code_expires_at TIMESTAMPTZ,
                avatar_state JSONB,
                level INTEGER NOT NULL DEFAULT 1,
                xp INTEGER NOT NULL DEFAULT 0,
                current_streak_days INTEGER NOT NULL DEFAULT 0,
                longest_streak_days INTEGER NOT NULL DEFAULT 0,
                tasks_completed_count INTEGER NOT NULL DEFAULT 0,
                last_completed_on DATE,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_children_age_range CHECK (age >= 0 AND age <= 18),
                CONSTRAINT fk_children_family_id
                    FOREIGN KEY (family_id) REFERENCES {families_table} (id),
                CONSTRAINT uq_children_claimed_by_user_id UNIQUE (claimed_by_user_id),
                CONSTRAINT uq_children_invite_code UNIQUE (invite_code)
            )
            """
        )
    )


def downgrade() -> None:
    schema_name = get_app_schema_name()
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'children')}"))
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'families')}"))
