"""create apps and time tables

Revision ID: 20260326_0005
Revises: 20260326_0004
Create Date: 2026-03-26 15:20:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name


# revision identifiers, used by Alembic.
revision: str = "20260326_0005"
down_revision: Union[str, None] = "20260326_0004"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    app_catalog_table = qualified_name(schema_name, "app_catalog")
    child_app_rules_table = qualified_name(schema_name, "child_app_rules")
    child_app_usage_table = qualified_name(schema_name, "child_app_usage")
    app_time_grants_table = qualified_name(schema_name, "app_time_grants")
    children_table = qualified_name(schema_name, "children")
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {app_catalog_table} (
                slug VARCHAR(60) PRIMARY KEY,
                display_name VARCHAR(120) NOT NULL,
                icon_url TEXT,
                default_daily_limit_minutes INTEGER NOT NULL DEFAULT 60,
                default_redeem_coin_cost INTEGER NOT NULL DEFAULT 100,
                default_redeem_reward_minutes INTEGER NOT NULL DEFAULT 30,
                sort_order INTEGER NOT NULL DEFAULT 0,
                is_active BOOLEAN NOT NULL DEFAULT TRUE,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {child_app_rules_table} (
                id UUID PRIMARY KEY,
                child_id UUID NOT NULL,
                app_slug VARCHAR(60) NOT NULL,
                is_enabled BOOLEAN NOT NULL DEFAULT TRUE,
                daily_limit_minutes INTEGER NOT NULL,
                redeem_coin_cost INTEGER NOT NULL,
                redeem_reward_minutes INTEGER NOT NULL,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_child_app_rules_daily_limit_minutes CHECK (daily_limit_minutes >= 0),
                CONSTRAINT ck_child_app_rules_redeem_coin_cost CHECK (redeem_coin_cost >= 0),
                CONSTRAINT ck_child_app_rules_redeem_reward_minutes CHECK (redeem_reward_minutes >= 0),
                CONSTRAINT fk_child_app_rules_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id),
                CONSTRAINT fk_child_app_rules_app_slug
                    FOREIGN KEY (app_slug) REFERENCES {app_catalog_table} (slug),
                CONSTRAINT uq_child_app_rules_child_app UNIQUE (child_id, app_slug)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {child_app_usage_table} (
                id UUID PRIMARY KEY,
                child_id UUID NOT NULL,
                app_slug VARCHAR(60) NOT NULL,
                usage_date DATE NOT NULL,
                used_minutes INTEGER NOT NULL,
                source VARCHAR(20) NOT NULL,
                reported_by_user_id UUID,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_child_app_usage_used_minutes CHECK (used_minutes >= 0),
                CONSTRAINT fk_child_app_usage_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id),
                CONSTRAINT fk_child_app_usage_app_slug
                    FOREIGN KEY (app_slug) REFERENCES {app_catalog_table} (slug),
                CONSTRAINT uq_child_app_usage_child_app_date
                    UNIQUE (child_id, app_slug, usage_date)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {app_time_grants_table} (
                id UUID PRIMARY KEY,
                child_id UUID NOT NULL,
                app_slug VARCHAR(60) NOT NULL,
                granted_minutes INTEGER NOT NULL,
                remaining_minutes INTEGER NOT NULL,
                status VARCHAR(20) NOT NULL,
                granted_by_user_id UUID,
                granted_via VARCHAR(20) NOT NULL,
                expires_at TIMESTAMPTZ,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_app_time_grants_granted_minutes CHECK (granted_minutes >= 0),
                CONSTRAINT ck_app_time_grants_remaining_minutes CHECK (remaining_minutes >= 0),
                CONSTRAINT fk_app_time_grants_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id),
                CONSTRAINT fk_app_time_grants_app_slug
                    FOREIGN KEY (app_slug) REFERENCES {app_catalog_table} (slug)
            )
            """
        )
    )


def downgrade() -> None:
    schema_name = get_app_schema_name()
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'app_time_grants')}"))
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'child_app_usage')}"))
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'child_app_rules')}"))
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'app_catalog')}"))
