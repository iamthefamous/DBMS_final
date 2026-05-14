-- Safini DBMS final project: transaction demonstration.
-- Scenario: approve a submitted task, award coins, update child progress,
-- and create an app-time grant. The transaction rolls back if no submitted task exists.

BEGIN;

DO $$
DECLARE
    v_task task_instances%ROWTYPE;
    v_current_balance INTEGER;
BEGIN
    SELECT *
    INTO v_task
    FROM task_instances
    WHERE status = 'submitted'
    ORDER BY submitted_at NULLS LAST, created_at
    LIMIT 1
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No submitted task is available for transaction demo';
    END IF;

    PERFORM 1
    FROM children
    WHERE id = v_task.child_id
    FOR UPDATE;

    SELECT COALESCE(max(balance_after), 0)
    INTO v_current_balance
    FROM coin_ledger_entries
    WHERE child_id = v_task.child_id;

    UPDATE task_instances
    SET
        status = 'approved',
        reviewed_by_user_id = '00000000-0000-0000-0000-000000000001'::uuid,
        review_note = 'Approved during transaction demo.',
        reviewed_at = now(),
        completed_at = now(),
        updated_at = now()
    WHERE id = v_task.id;

    INSERT INTO task_reviews (
        id, task_instance_id, reviewer_user_id, decision, note, created_at
    )
    VALUES (
        ('c1000000-0000-0000-0000-' || right(lpad((floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint)::text, 12, '0'), 12))::uuid,
        v_task.id,
        '00000000-0000-0000-0000-000000000001'::uuid,
        'approved',
        'Approved during transaction demo.',
        now()
    );

    INSERT INTO coin_ledger_entries (
        id, child_id, entry_type, amount, balance_after, reference_type,
        reference_id, description, created_by_user_id, created_at
    )
    VALUES (
        ('c2000000-0000-0000-0000-' || right(lpad((floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint)::text, 12, '0'), 12))::uuid,
        v_task.child_id,
        'earn',
        v_task.reward_coin_amount,
        v_current_balance + v_task.reward_coin_amount,
        'task_instance',
        v_task.id,
        'Coins awarded inside approval transaction',
        '00000000-0000-0000-0000-000000000001'::uuid,
        now()
    );

    UPDATE children
    SET
        xp = xp + v_task.reward_xp_amount,
        tasks_completed_count = tasks_completed_count + 1,
        last_completed_on = current_date,
        updated_at = now()
    WHERE id = v_task.child_id;

    INSERT INTO app_time_grants (
        id, child_id, app_slug, granted_minutes, remaining_minutes, status,
        granted_by_user_id, granted_via, expires_at, created_at, updated_at
    )
    VALUES (
        ('c3000000-0000-0000-0000-' || right(lpad((floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint)::text, 12, '0'), 12))::uuid,
        v_task.child_id,
        'youtube-kids',
        15,
        15,
        'active',
        '00000000-0000-0000-0000-000000000001'::uuid,
        'task_reward',
        now() + interval '7 days',
        now(),
        now()
    );
END $$;

COMMIT;

-- Rollback demonstration for defense:
-- BEGIN;
-- UPDATE app_time_grants
-- SET remaining_minutes = remaining_minutes - 999
-- WHERE id = (
--     SELECT id FROM app_time_grants WHERE status = 'active' LIMIT 1
-- );
-- ROLLBACK;
