"""create ai tables

Revision ID: 20260326_0008
Revises: 20260326_0007
Create Date: 2026-03-26 15:50:00.000000

"""

from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa

from migrations.schema import get_app_schema_name, qualified_name


# revision identifiers, used by Alembic.
revision: str = "20260326_0008"
down_revision: Union[str, None] = "20260326_0007"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    ai_conversations_table = qualified_name(schema_name, "ai_conversations")
    ai_messages_table = qualified_name(schema_name, "ai_messages")
    families_table = qualified_name(schema_name, "families")
    children_table = qualified_name(schema_name, "children")
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {ai_conversations_table} (
                id UUID PRIMARY KEY,
                family_id UUID NOT NULL,
                child_id UUID,
                created_by_user_id UUID,
                surface VARCHAR(30) NOT NULL,
                status VARCHAR(20) NOT NULL,
                title VARCHAR(160),
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT fk_ai_conversations_family_id
                    FOREIGN KEY (family_id) REFERENCES {families_table} (id),
                CONSTRAINT fk_ai_conversations_child_id
                    FOREIGN KEY (child_id) REFERENCES {children_table} (id)
            )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            CREATE TABLE {ai_messages_table} (
                id UUID PRIMARY KEY,
                conversation_id UUID NOT NULL,
                role VARCHAR(20) NOT NULL,
                content TEXT NOT NULL,
                safety_outcome VARCHAR(20) NOT NULL,
                prompt_version VARCHAR(40),
                metadata JSONB,
                created_by_user_id UUID,
                created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
                CONSTRAINT fk_ai_messages_conversation_id
                    FOREIGN KEY (conversation_id) REFERENCES {ai_conversations_table} (id)
            )
            """
        )
    )


def downgrade() -> None:
    schema_name = get_app_schema_name()
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'ai_messages')}"))
    op.execute(sa.text(f"DROP TABLE {qualified_name(schema_name, 'ai_conversations')}"))
