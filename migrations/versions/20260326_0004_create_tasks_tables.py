"""create task catalog and task tables

Revision ID: 20260326_0004
Revises: 20260326_0003
Create Date: 2026-03-26 15:10:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name


# revision identifiers, used by Alembic.
revision: str = "20260326_0004"
down_revision: Union[str, None] = "20260326_0003"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    task_catalog_items_table = qualified_name(schema_name, "task_catalog_items")
    task_templates_table = qualified_name(schema_name, "task_templates")
    task_instances_table = qualified_name(schema_name, "task_instances")
    task_reviews_table = qualified_name(schema_name, "task_reviews")
    children_table = qualified_name(schema_name, "children")
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {task_catalog_items_table} (
                id UUID PRIMARY KEY,
                catalog_key VARCHAR(80) NOT NULL,
                task_type VARCHAR(40) NOT NULL,
                title VARCHAR(120) NOT NULL,
                description TEXT,
                category VARCHAR(40) NOT NULL,
                proof_mode VARCHAR(30) NOT NULL,
                verification_mode VARCHAR(30) NOT NULL,
                recurrence_rule VARCHAR(20) NOT NULL,
                default_coin_reward INTEGER NOT NULL,
                default_xp_reward INTEGER NOT NULL,
                target_value INTEGER,
                target_unit VARCHAR(30),
                content_ref VARCHAR(120),
                metadata JSONB,
                is_default_for_new_child BOOLEAN NOT NULL DEFAULT FALSE,
                sort_order INTEGER NOT NULL DEFAULT 0,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_task_catalog_items_default_coin_reward CHECK (default_coin_reward >= 0),
                CONSTRAINT ck_task_catalog_items_default_xp_reward CHECK (default_xp_reward >= 0),
                CONSTRAINT uq_task_catalog_items_catalog_key UNIQUE (catalog_key)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {task_templates_table} (
                id UUID PRIMARY KEY,
                child_id UUID NOT NULL,
                catalog_item_id UUID,
                created_by_user_id UUID,
                source VARCHAR(20) NOT NULL,
                task_type VARCHAR(40) NOT NULL,
                title VARCHAR(120) NOT NULL,
                description TEXT,
                category VARCHAR(40) NOT NULL,
                proof_mode VARCHAR(30) NOT NULL,
                verification_mode VARCHAR(30) NOT NULL,
                recurrence_rule VARCHAR(20) NOT NULL,
                coin_reward INTEGER NOT NULL,
                xp_reward INTEGER NOT NULL,
                target_value INTEGER,
                target_unit VARCHAR(30),
                content_ref VARCHAR(120),
                metadata JSONB,
                status VARCHAR(20) NOT NULL DEFAULT 'active',
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_task_templates_coin_reward CHECK (coin_reward >= 0),
                CONSTRAINT ck_task_templates_xp_reward CHECK (xp_reward >= 0),
                CONSTRAINT fk_task_templates_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id),
                CONSTRAINT fk_task_templates_catalog_item_id
                    FOREIGN KEY (catalog_item_id) REFERENCES {task_catalog_items_table} (id)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {task_instances_table} (
                id UUID PRIMARY KEY,
                template_id UUID NOT NULL,
                child_id UUID NOT NULL,
                due_on DATE NOT NULL,
                status VARCHAR(20) NOT NULL,
                reward_coin_amount INTEGER NOT NULL,
                reward_xp_amount INTEGER NOT NULL,
                progress_payload JSONB,
                submission_note TEXT,
                submission_payload JSONB,
                submission_image_url TEXT,
                submission_image_object_key TEXT,
                submitted_at TIMESTAMPTZ,
                reviewed_by_user_id UUID,
                review_note TEXT,
                reviewed_at TIMESTAMPTZ,
                completed_at TIMESTAMPTZ,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT ck_task_instances_reward_coin_amount CHECK (reward_coin_amount >= 0),
                CONSTRAINT ck_task_instances_reward_xp_amount CHECK (reward_xp_amount >= 0),
                CONSTRAINT fk_task_instances_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id),
                CONSTRAINT fk_task_instances_template_id
                    FOREIGN KEY (template_id) REFERENCES {task_templates_table} (id),
                CONSTRAINT uq_task_instances_template_due_on UNIQUE (template_id, due_on)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {task_reviews_table} (
                id UUID PRIMARY KEY,
                task_instance_id UUID NOT NULL,
                reviewer_user_id UUID NOT NULL,
                decision VARCHAR(20) NOT NULL,
                note TEXT,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT fk_task_reviews_task_instance_id
                    FOREIGN KEY (task_instance_id) REFERENCES {task_instances_table} (id)
            )
            """
        )
    )


def downgrade() -> None:
    schema_name = get_app_schema_name()
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'task_reviews')}"))
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'task_instances')}"))
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'task_templates')}"))
    op.execute(
        sa.text(f"DROP TABLE {qualified_name(schema_name, 'task_catalog_items')}")
    )
