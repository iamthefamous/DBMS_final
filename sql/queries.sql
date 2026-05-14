-- Safini DBMS final project: demonstration queries.
-- Each query is preceded by a comment explaining the purpose.

-- 1. Join query: show each child with parent, family, and current dashboard metrics.
SELECT child_id, nickname, family_name, parent_name, level, xp, coin_balance, open_tasks
FROM vw_child_dashboard
ORDER BY family_name, nickname
LIMIT 25;

-- 2. Aggregation query: rank children by approved tasks and earned coins.
SELECT
    nickname,
    sum(approved_tasks) AS approved_tasks,
    sum(COALESCE(coins_earned, 0)) AS coins_earned
FROM vw_task_completion_summary
GROUP BY nickname
ORDER BY approved_tasks DESC, coins_earned DESC
LIMIT 10;

-- 3. Date grouping query: weekly approval rate across the whole system.
SELECT
    week_start,
    sum(approved_tasks) AS approved_tasks,
    sum(total_tasks) AS total_tasks,
    round(100.0 * sum(approved_tasks) / NULLIF(sum(total_tasks), 0), 2) AS approval_rate_percent
FROM vw_task_completion_summary
GROUP BY week_start
ORDER BY week_start;

-- 4. Subquery query: find children who earned more coins than the average child.
SELECT child_id, nickname, coin_balance
FROM vw_child_dashboard
WHERE coin_balance > (
    SELECT avg(coin_balance)
    FROM vw_child_dashboard
)
ORDER BY coin_balance DESC;

-- 5. HAVING query: families with at least two children and more than ten task instances.
SELECT
    f.name AS family_name,
    count(DISTINCT c.id) AS children_count,
    count(ti.id) AS task_count
FROM families f
JOIN children c ON c.family_id = f.id
JOIN task_instances ti ON ti.child_id = c.id
GROUP BY f.id, f.name
HAVING count(DISTINCT c.id) >= 2
   AND count(ti.id) > 10
ORDER BY task_count DESC;

-- 6. Window function query: show each child app-usage day compared to their average usage.
SELECT
    nickname,
    app_name,
    usage_date,
    used_minutes,
    round(avg(used_minutes) OVER (PARTITION BY child_id, app_slug), 2) AS avg_minutes_for_app,
    used_minutes - round(avg(used_minutes) OVER (PARTITION BY child_id, app_slug), 2) AS difference_from_average
FROM vw_app_usage_daily
ORDER BY usage_date DESC, nickname
LIMIT 40;

-- 7. Anti-join query: children registered in the system but with no approved tasks yet.
SELECT c.id, c.nickname, f.name AS family_name
FROM children c
JOIN families f ON f.id = c.family_id
LEFT JOIN task_instances ti
    ON ti.child_id = c.id
   AND ti.status = 'approved'
WHERE ti.id IS NULL
ORDER BY f.name, c.nickname;

-- 8. Recursive CTE query: trace customized task templates back to their root template.
WITH RECURSIVE template_chain AS (
    SELECT
        id,
        parent_template_id,
        child_id,
        title,
        1 AS depth,
        title::text AS path
    FROM task_templates
    WHERE parent_template_id IS NULL

    UNION ALL

    SELECT
        tt.id,
        tt.parent_template_id,
        tt.child_id,
        tt.title,
        tc.depth + 1,
        tc.path || ' -> ' || tt.title
    FROM task_templates tt
    JOIN template_chain tc ON tc.id = tt.parent_template_id
)
SELECT depth, path, id AS template_id
FROM template_chain
WHERE depth > 1
ORDER BY depth DESC, path
LIMIT 30;

-- 9. Constraint/audit query: detect app usage over a child's configured daily limit.
SELECT nickname, app_name, usage_date, used_minutes, daily_limit_minutes, minutes_over_limit
FROM vw_app_usage_daily
WHERE minutes_over_limit > 0
ORDER BY minutes_over_limit DESC, usage_date DESC
LIMIT 25;

-- 10. Pareto distribution query: top children by approved task activity.
SELECT
    c.nickname,
    count(*) AS approved_tasks,
    round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS percent_of_all_approved_tasks
FROM task_instances ti
JOIN children c ON c.id = ti.child_id
WHERE ti.status = 'approved'
GROUP BY c.id, c.nickname
ORDER BY approved_tasks DESC
LIMIT 10;

-- 11. JSONB query: read seeded avatar state and task metadata.
SELECT
    c.nickname,
    c.avatar_state ->> 'hair' AS hair_item,
    c.avatar_state ->> 'outfit' AS outfit_item,
    tt.title,
    tt.metadata ->> 'seeded' AS task_seeded
FROM children c
JOIN task_templates tt ON tt.child_id = c.id
WHERE tt.metadata ? 'seeded'
ORDER BY c.nickname
LIMIT 20;

-- 12. View-based operational query: active queue for parent review.
SELECT task_instance_id, family_name, nickname, title, due_on, status, reward_coin_amount
FROM vw_active_task_queue
ORDER BY due_on, family_name, nickname
LIMIT 30;
