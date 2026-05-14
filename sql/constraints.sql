-- Safini DBMS final project: missing schema constraints.
-- Run after schema.sql.

ALTER TABLE task_templates
    ADD COLUMN IF NOT EXISTS parent_template_id UUID;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_families_owner_user_id'
    ) THEN
        ALTER TABLE families
            ADD CONSTRAINT fk_families_owner_user_id
            FOREIGN KEY (owner_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_children_claimed_by_user_id'
    ) THEN
        ALTER TABLE children
            ADD CONSTRAINT fk_children_claimed_by_user_id
            FOREIGN KEY (claimed_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_task_templates_created_by_user_id'
    ) THEN
        ALTER TABLE task_templates
            ADD CONSTRAINT fk_task_templates_created_by_user_id
            FOREIGN KEY (created_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_task_templates_parent_template_id'
    ) THEN
        ALTER TABLE task_templates
            ADD CONSTRAINT fk_task_templates_parent_template_id
            FOREIGN KEY (parent_template_id) REFERENCES task_templates (id)
            ON DELETE SET NULL;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_task_instances_reviewed_by_user_id'
    ) THEN
        ALTER TABLE task_instances
            ADD CONSTRAINT fk_task_instances_reviewed_by_user_id
            FOREIGN KEY (reviewed_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_task_reviews_reviewer_user_id'
    ) THEN
        ALTER TABLE task_reviews
            ADD CONSTRAINT fk_task_reviews_reviewer_user_id
            FOREIGN KEY (reviewer_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_child_app_usage_reported_by_user_id'
    ) THEN
        ALTER TABLE child_app_usage
            ADD CONSTRAINT fk_child_app_usage_reported_by_user_id
            FOREIGN KEY (reported_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_app_time_grants_granted_by_user_id'
    ) THEN
        ALTER TABLE app_time_grants
            ADD CONSTRAINT fk_app_time_grants_granted_by_user_id
            FOREIGN KEY (granted_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_coin_ledger_entries_created_by_user_id'
    ) THEN
        ALTER TABLE coin_ledger_entries
            ADD CONSTRAINT fk_coin_ledger_entries_created_by_user_id
            FOREIGN KEY (created_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_ai_conversations_created_by_user_id'
    ) THEN
        ALTER TABLE ai_conversations
            ADD CONSTRAINT fk_ai_conversations_created_by_user_id
            FOREIGN KEY (created_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_ai_messages_created_by_user_id'
    ) THEN
        ALTER TABLE ai_messages
            ADD CONSTRAINT fk_ai_messages_created_by_user_id
            FOREIGN KEY (created_by_user_id) REFERENCES profiles (user_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_profiles_email_format'
    ) THEN
        ALTER TABLE profiles
            ADD CONSTRAINT ck_profiles_email_format
            CHECK (email IS NULL OR email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$');
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_task_templates_status'
    ) THEN
        ALTER TABLE task_templates
            ADD CONSTRAINT ck_task_templates_status
            CHECK (status IN ('active', 'paused', 'archived'));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_task_instances_status'
    ) THEN
        ALTER TABLE task_instances
            ADD CONSTRAINT ck_task_instances_status
            CHECK (status IN ('scheduled', 'submitted', 'approved', 'rejected', 'expired'));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_task_reviews_decision'
    ) THEN
        ALTER TABLE task_reviews
            ADD CONSTRAINT ck_task_reviews_decision
            CHECK (decision IN ('approved', 'rejected', 'needs_changes'));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_coin_ledger_entries_entry_type'
    ) THEN
        ALTER TABLE coin_ledger_entries
            ADD CONSTRAINT ck_coin_ledger_entries_entry_type
            CHECK (entry_type IN ('earn', 'spend', 'adjustment', 'refund'));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_app_time_grants_status'
    ) THEN
        ALTER TABLE app_time_grants
            ADD CONSTRAINT ck_app_time_grants_status
            CHECK (status IN ('active', 'used', 'expired', 'cancelled'));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_ai_conversations_status'
    ) THEN
        ALTER TABLE ai_conversations
            ADD CONSTRAINT ck_ai_conversations_status
            CHECK (status IN ('open', 'closed', 'archived'));
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'ck_ai_messages_role'
    ) THEN
        ALTER TABLE ai_messages
            ADD CONSTRAINT ck_ai_messages_role
            CHECK (role IN ('system', 'user', 'assistant'));
    END IF;
END $$;
