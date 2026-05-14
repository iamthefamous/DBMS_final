"""seed safini catalogs

Revision ID: 20260326_0009
Revises: 20260326_0008
Create Date: 2026-03-26 16:00:00.000000

"""

from typing import Sequence, Union
from alembic import op
import sqlalchemy as sa

from migrations.schema import (
    get_app_schema_name,
    qualified_name,
    quote_literal,
    sql_jsonb,
)


# revision identifiers, used by Alembic.
revision: str = "20260326_0009"
down_revision: Union[str, None] = "20260326_0008"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    schema_name = get_app_schema_name()
    app_catalog_table = qualified_name(schema_name, "app_catalog")
    task_catalog_items_table = qualified_name(schema_name, "task_catalog_items")
    avatar_items_table = qualified_name(schema_name, "avatar_items")
    app_settings_table = qualified_name(schema_name, "app_settings")
    seed_metadata = sql_jsonb({"source": "seed"})
    starter_hair_metadata = sql_jsonb({"color": "gold"})
    starter_outfit_metadata = sql_jsonb({"theme": "explorer"})
    cosmic_cape_metadata = sql_jsonb({"theme": "cosmic"})
    achievement_milestones = quote_literal(
        '{"tasks":[1,5,10],"streaks":[3,7,14],"levels":[2,5,10]}'
    )
    op.execute(
        sa.text(
            f"""
            INSERT INTO {app_catalog_table} (
                slug,
                display_name,
                icon_url,
                default_daily_limit_minutes,
                default_redeem_coin_cost,
                default_redeem_reward_minutes,
                sort_order,
                is_active
            )
            VALUES
                ('youtube-kids', 'YouTube Kids', NULL, 60, 100, 30, 10, TRUE),
                ('roblox', 'Roblox', NULL, 60, 150, 20, 20, TRUE),
                ('brawl-stars', 'Brawl Stars', NULL, 45, 80, 15, 30, TRUE),
                ('minecraft', 'Minecraft', NULL, 90, 200, 45, 40, TRUE)
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            INSERT INTO {task_catalog_items_table} (
                id,
                catalog_key,
                task_type,
                title,
                description,
                category,
                proof_mode,
                verification_mode,
                recurrence_rule,
                default_coin_reward,
                default_xp_reward,
                target_value,
                target_unit,
                content_ref,
                metadata,
                is_default_for_new_child,
                sort_order
            )
            VALUES
                (
                    '50b7fedd-6288-470f-aafd-3576cce1a001'::uuid,
                    'duolingo-daily',
                    'duolingo',
                    'Complete Duolingo',
                    'Finish one Duolingo lesson or maintain your streak.',
                    'learn',
                    'text_image',
                    'parent_approval',
                    'daily',
                    20,
                    30,
                    1,
                    'lesson',
                    NULL,
                    {seed_metadata},
                    TRUE,
                    10
                ),
                (
                    '50b7fedd-6288-470f-aafd-3576cce1a002'::uuid,
                    'steps-daily',
                    'steps',
                    'Walk 5,000 Steps',
                    'Keep it moving and reach the daily step goal.',
                    'fitness',
                    'reported_metric',
                    'auto',
                    'daily',
                    10,
                    15,
                    5000,
                    'steps',
                    NULL,
                    {seed_metadata},
                    TRUE,
                    20
                ),
                (
                    '50b7fedd-6288-470f-aafd-3576cce1a003'::uuid,
                    'logic-daily',
                    'logic',
                    'Logical Puzzle',
                    'Solve a short brain-training challenge in the app.',
                    'logic',
                    'none',
                    'auto',
                    'daily',
                    15,
                    20,
                    1,
                    'set',
                    'logic-daily-01',
                    {seed_metadata},
                    TRUE,
                    30
                ),
                (
                    '50b7fedd-6288-470f-aafd-3576cce1a004'::uuid,
                    'chess-daily',
                    'chess',
                    'Chess Lesson',
                    'Finish today''s chess lesson or puzzle.',
                    'learn',
                    'text_image',
                    'parent_approval',
                    'daily',
                    25,
                    35,
                    1,
                    'lesson',
                    'chess-lesson-01',
                    {seed_metadata},
                    TRUE,
                    40
                )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            INSERT INTO {avatar_items_table} (
                id,
                item_key,
                name,
                description,
                slot,
                coin_cost,
                rarity,
                metadata,
                is_active
            )
            VALUES
                (
                    'd3624df7-3e3b-4507-8df8-1e9bfdbdb001'::uuid,
                    'starter-hair-01',
                    'Starter Hair',
                    'Default hair for new explorers.',
                    'hair',
                    0,
                    'common',
                    {starter_hair_metadata},
                    TRUE
                ),
                (
                    'd3624df7-3e3b-4507-8df8-1e9bfdbdb002'::uuid,
                    'starter-outfit-01',
                    'Starter Outfit',
                    'Default outfit for new explorers.',
                    'outfit',
                    0,
                    'common',
                    {starter_outfit_metadata},
                    TRUE
                ),
                (
                    'd3624df7-3e3b-4507-8df8-1e9bfdbdb003'::uuid,
                    'cosmic-cape',
                    'Cosmic Cape',
                    'A shiny cape for brave questers.',
                    'outfit',
                    120,
                    'rare',
                    {cosmic_cape_metadata},
                    TRUE
                )
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            INSERT INTO {app_settings_table} (key, value, description)
            VALUES
                (
                    'achievement_milestones',
                    {achievement_milestones},
                    'Placeholder achievement milestones for the MVP mobile UI.'
                ),
                (
                    'ai_prompt_version',
                    'safini-mvp-v1',
                    'Prompt version label used by the MVP AI endpoints.'
                )
            """
        )
    )


def downgrade() -> None:
    schema_name = get_app_schema_name()
    app_catalog_table = qualified_name(schema_name, "app_catalog")
    task_catalog_items_table = qualified_name(schema_name, "task_catalog_items")
    avatar_items_table = qualified_name(schema_name, "avatar_items")
    app_settings_table = qualified_name(schema_name, "app_settings")
    op.execute(
        sa.text(
            f"""
            DELETE FROM {app_settings_table}
            WHERE key IN ('achievement_milestones', 'ai_prompt_version')
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            DELETE FROM {avatar_items_table}
            WHERE item_key IN ('starter-hair-01', 'starter-outfit-01', 'cosmic-cape')
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            DELETE FROM {task_catalog_items_table}
            WHERE catalog_key IN ('duolingo-daily', 'steps-daily', 'logic-daily', 'chess-daily')
            """
        )
    )
    op.execute(
        sa.text(
            f"""
            DELETE FROM {app_catalog_table}
            WHERE slug IN ('youtube-kids', 'roblox', 'brawl-stars', 'minecraft')
            """
        )
    )
