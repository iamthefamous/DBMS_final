"""create coin ledger entries

Revision ID: 20260326_0006
Revises: 20260326_0005
Create Date: 2026-03-26 15:30:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name


# revision identifiers, used by Alembic.
revision: str = "20260326_0006"
down_revision: Union[str, None] = "20260326_0005"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    coin_ledger_entries_table = qualified_name(schema_name, "coin_ledger_entries")
    children_table = qualified_name(schema_name, "children")
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {coin_ledger_entries_table} (
                id UUID PRIMARY KEY,
                child_id UUID NOT NULL,
                entry_type VARCHAR(30) NOT NULL,
                amount INTEGER NOT NULL,
                balance_after INTEGER NOT NULL,
                reference_type VARCHAR(30),
                reference_id UUID,
                description TEXT,
                created_by_user_id UUID,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_coin_ledger_entries_balance_after CHECK (balance_after >= 0),
                CONSTRAINT fk_coin_ledger_entries_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id)
            )
            """
        )
    )


def downgrade() -> None:
    op.execute(
        sa.text(
            f"DROP TABLE {qualified_name(get_app_schema_name(), 'coin_ledger_entries')}"
        )
    )
