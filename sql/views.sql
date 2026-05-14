-- Safini DBMS final project: view definitions.
-- Run after seed.sql.

CREATE OR REPLACE VIEW vw_child_dashboard AS
SELECT
    c.id AS child_id,
    c.nickname,
    c.age,
    f.name AS family_name,
    p.display_name AS parent_name,
    c.level,
    c.xp,
    c.current_streak_days,
    c.longest_streak_days,
    COALESCE(cb.coin_balance, 0) AS coin_balance,
    COALESCE(t.open_tasks, 0) AS open_tasks,
    COALESCE(t.approved_tasks, 0) AS approved_tasks
FROM children c
JOIN families f ON f.id = c.family_id
JOIN profiles p ON p.user_id = f.owner_user_id
LEFT JOIN (
    SELECT child_id, max(balance_after) AS coin_balance
    FROM coin_ledger_entries
    GROUP BY child_id
) cb ON cb.child_id = c.id
LEFT JOIN (
    SELECT
        child_id,
        count(*) FILTER (WHERE status IN ('scheduled', 'submitted')) AS open_tasks,
        count(*) FILTER (WHERE status = 'approved') AS approved_tasks
    FROM task_instances
    GROUP BY child_id
) t ON t.child_id = c.id;

CREATE OR REPLACE VIEW vw_task_completion_summary AS
SELECT
    c.id AS child_id,
    c.nickname,
    date_trunc('week', ti.due_on)::date AS week_start,
    count(*) AS total_tasks,
    count(*) FILTER (WHERE ti.status = 'approved') AS approved_tasks,
    count(*) FILTER (WHERE ti.status = 'rejected') AS rejected_tasks,
    round(
        100.0 * count(*) FILTER (WHERE ti.status = 'approved') / NULLIF(count(*), 0),
        2
    ) AS approval_rate_percent,
    sum(ti.reward_coin_amount) FILTER (WHERE ti.status = 'approved') AS coins_earned
FROM children c
JOIN task_instances ti ON ti.child_id = c.id
GROUP BY c.id, c.nickname, date_trunc('week', ti.due_on);

CREATE OR REPLACE VIEW vw_app_usage_daily AS
SELECT
    c.id AS child_id,
    c.nickname,
    cau.usage_date,
    cau.app_slug,
    ac.display_name AS app_name,
    cau.used_minutes,
    car.daily_limit_minutes,
    greatest(cau.used_minutes - car.daily_limit_minutes, 0) AS minutes_over_limit
FROM child_app_usage cau
JOIN children c ON c.id = cau.child_id
JOIN app_catalog ac ON ac.slug = cau.app_slug
LEFT JOIN child_app_rules car
    ON car.child_id = cau.child_id
   AND car.app_slug = cau.app_slug;

CREATE OR REPLACE VIEW vw_family_activity AS
SELECT
    f.id AS family_id,
    f.name AS family_name,
    p.display_name AS owner_name,
    count(DISTINCT c.id) AS children_count,
    count(DISTINCT ti.id) AS task_instance_count,
    count(DISTINCT cau.id) AS app_usage_count,
    count(DISTINCT ai.id) AS ai_conversation_count,
    max(greatest(
        COALESCE(ti.updated_at, 'epoch'::timestamptz),
        COALESCE(cau.updated_at, 'epoch'::timestamptz),
        COALESCE(ai.updated_at, 'epoch'::timestamptz)
    )) AS last_activity_at
FROM families f
JOIN profiles p ON p.user_id = f.owner_user_id
LEFT JOIN children c ON c.family_id = f.id
LEFT JOIN task_instances ti ON ti.child_id = c.id
LEFT JOIN child_app_usage cau ON cau.child_id = c.id
LEFT JOIN ai_conversations ai ON ai.family_id = f.id
GROUP BY f.id, f.name, p.display_name;

CREATE OR REPLACE VIEW vw_active_task_queue AS
SELECT
    ti.id AS task_instance_id,
    c.nickname,
    f.name AS family_name,
    tt.title,
    tt.category,
    ti.due_on,
    ti.status,
    ti.reward_coin_amount,
    ti.reward_xp_amount
FROM task_instances ti
JOIN task_templates tt ON tt.id = ti.template_id
JOIN children c ON c.id = ti.child_id
JOIN families f ON f.id = c.family_id
WHERE ti.status IN ('scheduled', 'submitted')
ORDER BY ti.due_on, f.name, c.nickname;
