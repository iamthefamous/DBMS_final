-- Safini DBMS final project: indexing strategy.
-- Run after migrations and constraints.sql.

CREATE INDEX IF NOT EXISTS idx_profiles_email
    ON profiles (lower(email))
    WHERE email IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_children_family_id
    ON children (family_id);

CREATE INDEX IF NOT EXISTS idx_task_templates_child_status
    ON task_templates (child_id, status);

CREATE INDEX IF NOT EXISTS idx_task_templates_parent_template_id
    ON task_templates (parent_template_id)
    WHERE parent_template_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_task_instances_child_due_status
    ON task_instances (child_id, due_on, status);

CREATE INDEX IF NOT EXISTS idx_task_instances_template_due
    ON task_instances (template_id, due_on);

CREATE INDEX IF NOT EXISTS idx_task_reviews_instance_created
    ON task_reviews (task_instance_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_child_app_usage_child_date
    ON child_app_usage (child_id, usage_date DESC);

CREATE INDEX IF NOT EXISTS idx_child_app_usage_app_date
    ON child_app_usage (app_slug, usage_date DESC);

CREATE INDEX IF NOT EXISTS idx_app_time_grants_child_status
    ON app_time_grants (child_id, status, expires_at);

CREATE INDEX IF NOT EXISTS idx_coin_ledger_entries_child_created
    ON coin_ledger_entries (child_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_ai_conversations_family_updated
    ON ai_conversations (family_id, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_ai_messages_conversation_created
    ON ai_messages (conversation_id, created_at);
