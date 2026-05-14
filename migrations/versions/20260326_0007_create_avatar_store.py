"""create avatar store tables

Revision ID: 20260326_0007
Revises: 20260326_0006
Create Date: 2026-03-26 15:40:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name


# revision identifiers, used by Alembic.
revision: str = "20260326_0007"
down_revision: Union[str, None] = "20260326_0006"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    avatar_items_table = qualified_name(schema_name, "avatar_items")
    child_avatar_inventory_table = qualified_name(schema_name, "child_avatar_inventory")
    children_table = qualified_name(schema_name, "children")
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {avatar_items_table} (
                id UUID PRIMARY KEY,
                item_key VARCHAR(80) NOT NULL,
                name VARCHAR(120) NOT NULL,
                description TEXT,
                slot VARCHAR(30) NOT NULL,
                coin_cost INTEGER NOT NULL,
                rarity VARCHAR(20) NOT NULL,
                metadata JSONB,
                is_active BOOLEAN NOT NULL DEFAULT TRUE,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_avatar_items_coin_cost CHECK (coin_cost >= 0),
                CONSTRAINT uq_avatar_items_item_key UNIQUE (item_key)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {child_avatar_inventory_table} (
                id UUID PRIMARY KEY,
                child_id UUID NOT NULL,
                avatar_item_id UUID NOT NULL,
                source VARCHAR(20) NOT NULL,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT fk_child_avatar_inventory_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id),
                CONSTRAINT fk_child_avatar_inventory_avatar_item_id
                    FOREIGN KEY (avatar_item_id) REFERENCES {avatar_items_table} (id),
                CONSTRAINT uq_child_avatar_inventory_child_item UNIQUE (child_id, avatar_item_id)
            )
            """
        )
    )


def downgrade() -> None:
    schema_name = get_app_schema_name()
    op.execute(
        sa.text(f"DROP TABLE {qualified_name(schema_name, 'child_avatar_inventory')}")
    )
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'avatar_items')}"))
