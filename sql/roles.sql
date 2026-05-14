-- DBMS final project: role-based security model.
-- Run as a PostgreSQL superuser or database owner after schema creation.

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbms_admin') THEN
        CREATE ROLE dbms_admin;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbms_parent_app') THEN
        CREATE ROLE dbms_parent_app;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbms_child_app') THEN
        CREATE ROLE dbms_child_app;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbms_analyst') THEN
        CREATE ROLE dbms_analyst;
    END IF;
END $$;

GRANT USAGE ON SCHEMA public TO dbms_admin, dbms_parent_app, dbms_child_app, dbms_analyst;

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO dbms_admin;

GRANT SELECT ON
    profiles,
    families,
    children,
    task_catalog_items,
    task_templates,
    task_instances,
    task_reviews,
    app_catalog,
    child_app_rules,
    child_app_usage,
    app_time_grants,
    coin_ledger_entries,
    avatar_items,
    child_avatar_inventory,
    ai_conversations,
    ai_messages,
    vw_child_dashboard,
    vw_task_completion_summary,
    vw_app_usage_daily,
    vw_family_activity,
    vw_active_task_queue
TO dbms_parent_app;

GRANT INSERT, UPDATE ON
    task_instances,
    child_app_usage,
    app_time_grants,
    ai_conversations,
    ai_messages
TO dbms_parent_app;

GRANT SELECT ON
    children,
    task_catalog_items,
    task_templates,
    task_instances,
    app_catalog,
    child_app_rules,
    app_time_grants,
    avatar_items,
    child_avatar_inventory,
    coin_ledger_entries,
    vw_child_dashboard,
    vw_active_task_queue
TO dbms_child_app;

GRANT INSERT, UPDATE ON
    task_instances,
    child_app_usage,
    ai_conversations,
    ai_messages
TO dbms_child_app;

GRANT SELECT ON
    vw_child_dashboard,
    vw_task_completion_summary,
    vw_app_usage_daily,
    vw_family_activity
TO dbms_analyst;

REVOKE INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public FROM dbms_analyst;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO dbms_admin;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO dbms_analyst;
