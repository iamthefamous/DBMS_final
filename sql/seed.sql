-- DBMS final project: realistic seed data.
-- Run after schema.sql, constraints.sql, and indexes.sql.

INSERT INTO app_settings (key, value, description)
VALUES
    ('service_name', 'family-rewards-db', 'Database project service identifier'),
    ('achievement_milestones', '{"tasks":[1,5,10],"streaks":[3,7,14],"levels":[2,5,10]}', 'Achievement milestones for children'),
    ('ai_prompt_version', 'family-rewards-v1', 'Prompt version label for AI conversations')
ON CONFLICT (key) DO NOTHING;

INSERT INTO app_catalog (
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
ON CONFLICT (slug) DO NOTHING;

INSERT INTO task_catalog_items (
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
        '{"source":"seed"}'::jsonb,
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
        '{"source":"seed"}'::jsonb,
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
        '{"source":"seed"}'::jsonb,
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
        '{"source":"seed"}'::jsonb,
        TRUE,
        40
    )
ON CONFLICT (catalog_key) DO NOTHING;

INSERT INTO avatar_items (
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
        '{"color":"gold"}'::jsonb,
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
        '{"theme":"explorer"}'::jsonb,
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
        '{"theme":"cosmic"}'::jsonb,
        TRUE
    )
ON CONFLICT (item_key) DO NOTHING;

WITH profile_seed(user_id, email, display_name, timezone, created_at) AS (
    VALUES
    ('00000000-0000-0000-0000-000000000001'::uuid, 'aigerim.sultanova@gmail.com', 'Aigerim Sultanova', 'Asia/Bishkek', '2025-01-12 09:15+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000002'::uuid, 'nurlan.bekov@mail.ru', 'Nurlan Bekov', 'Asia/Bishkek', '2025-01-13 18:20+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000003'::uuid, 'elena.petrova@yandex.ru', 'Elena Petrova', 'Asia/Bishkek', '2025-01-15 11:05+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000004'::uuid, 'bakyt.asanov@gmail.com', 'Bakyt Asanov', 'Asia/Bishkek', '2025-01-16 15:44+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000005'::uuid, 'cholpon.mamatova@mail.ru', 'Cholpon Mamatova', 'Asia/Bishkek', '2025-01-18 10:31+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000006'::uuid, 'aziza.karimova@gmail.com', 'Aziza Karimova', 'Asia/Bishkek', '2025-01-19 12:22+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000007'::uuid, 'talgat.nurpeisov@yandex.ru', 'Talgat Nurpeisov', 'Asia/Bishkek', '2025-01-21 17:09+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000008'::uuid, 'gulnara.omurova@gmail.com', 'Gulnara Omurova', 'Asia/Bishkek', '2025-01-23 08:54+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000009'::uuid, 'sergey.ivanov88@mail.ru', 'Sergey Ivanov', 'Asia/Bishkek', '2025-01-24 19:10+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000010'::uuid, 'aizada.toktomusheva@gmail.com', 'Aizada Toktomusheva', 'Asia/Bishkek', '2025-01-26 14:02+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000011'::uuid, 'dmitry.volkov@yandex.ru', 'Dmitry Volkov', 'Asia/Bishkek', '2025-01-27 09:40+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000012'::uuid, 'meerim.osmonova@gmail.com', 'Meerim Osmonova', 'Asia/Bishkek', '2025-01-28 16:35+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000013'::uuid, 'ruslan.tokobaev@mail.ru', 'Ruslan Tokobaev', 'Asia/Bishkek', '2025-01-30 13:12+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000014'::uuid, 'dinara.isakova@gmail.com', 'Dinara Isakova', 'Asia/Bishkek', '2025-02-01 10:07+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000015'::uuid, 'timur.ibragimov@mail.ru', 'Timur Ibragimov', 'Asia/Bishkek', '2025-02-02 18:33+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000016'::uuid, 'aliya.sadykova@yandex.ru', 'Aliya Sadykova', 'Asia/Bishkek', '2025-02-03 11:28+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000017'::uuid, 'maksat.turdubaev@gmail.com', 'Maksat Turdubaev', 'Asia/Bishkek', '2025-02-04 15:55+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000018'::uuid, 'saule.abdullaeva@mail.ru', 'Saule Abdullaeva', 'Asia/Bishkek', '2025-02-05 09:18+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000019'::uuid, 'erlan.kydyraliev@gmail.com', 'Erlan Kydyraliev', 'Asia/Bishkek', '2025-02-06 12:49+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000020'::uuid, 'oksana.smirnova@yandex.ru', 'Oksana Smirnova', 'Asia/Bishkek', '2025-02-07 17:26+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000021'::uuid, 'nurzat.kojonalieva@gmail.com', 'Nurzat Kojonalieva', 'Asia/Bishkek', '2025-02-08 08:45+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000022'::uuid, 'ulan.sheraliev@mail.ru', 'Ulan Sheraliev', 'Asia/Bishkek', '2025-02-09 20:11+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000023'::uuid, 'madina.kasymova@gmail.com', 'Madina Kasymova', 'Asia/Bishkek', '2025-02-11 10:39+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000024'::uuid, 'azamat.nogoibaev@mail.ru', 'Azamat Nogoibaev', 'Asia/Bishkek', '2025-02-12 14:16+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000025'::uuid, 'tatiana.kuznetsova@yandex.ru', 'Tatiana Kuznetsova', 'Asia/Bishkek', '2025-02-13 18:04+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000026'::uuid, 'samara.borubaeva@gmail.com', 'Samara Borubaeva', 'Asia/Bishkek', '2025-02-14 09:51+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000027'::uuid, 'kanat.omuraliev@mail.ru', 'Kanat Omuraliev', 'Asia/Bishkek', '2025-02-15 16:48+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000028'::uuid, 'aliya.musaeva@gmail.com', 'Aliya Musaeva', 'Asia/Bishkek', '2025-02-16 11:03+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000029'::uuid, 'roman.orlov@mail.ru', 'Roman Orlov', 'Asia/Bishkek', '2025-02-17 19:32+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000030'::uuid, 'gulzat.esenalieva@gmail.com', 'Gulzat Esenalieva', 'Asia/Bishkek', '2025-02-18 13:20+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000031'::uuid, 'adilet.moldobaev@gmail.com', 'Adilet Moldobaev', 'Asia/Bishkek', '2025-02-20 08:59+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000032'::uuid, 'lara.popova@mail.ru', 'Lara Popova', 'Asia/Bishkek', '2025-02-21 12:44+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000033'::uuid, 'bekbolot.tashiev@gmail.com', 'Bekbolot Tashiev', 'Asia/Bishkek', '2025-02-22 17:12+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000034'::uuid, 'ainura.kadyrova@yandex.ru', 'Ainura Kadyrova', 'Asia/Bishkek', '2025-02-23 09:23+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000035'::uuid, 'vadim.sokolov@mail.ru', 'Vadim Sokolov', 'Asia/Bishkek', '2025-02-24 16:00+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000036'::uuid, 'begimai.akunova@gmail.com', 'Begimai Akunova', 'Asia/Bishkek', '2025-02-25 14:40+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000037'::uuid, 'temirlan.saparov@mail.ru', 'Temirlan Saparov', 'Asia/Bishkek', '2025-02-26 10:27+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000038'::uuid, 'zarina.muratova@gmail.com', 'Zarina Muratova', 'Asia/Bishkek', '2025-02-27 18:52+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000039'::uuid, 'anton.belov@yandex.ru', 'Anton Belov', 'Asia/Bishkek', '2025-02-28 11:37+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000040'::uuid, 'aiperi.tursunova@gmail.com', 'Aiperi Tursunova', 'Asia/Bishkek', '2025-03-01 15:21+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000041'::uuid, 'azizbek.kochkorbaev@mail.ru', 'Azizbek Kochkorbaev', 'Asia/Bishkek', '2025-03-02 09:06+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000042'::uuid, 'dariya.melnikova@gmail.com', 'Dariya Melnikova', 'Asia/Bishkek', '2025-03-03 12:18+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000043'::uuid, 'samat.esenov@mail.ru', 'Samat Esenov', 'Asia/Bishkek', '2025-03-04 17:43+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000044'::uuid, 'kamila.rakhimova@yandex.ru', 'Kamila Rakhimova', 'Asia/Bishkek', '2025-03-05 08:37+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000045'::uuid, 'murat.isaev@gmail.com', 'Murat Isaev', 'Asia/Bishkek', '2025-03-06 13:58+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000046'::uuid, 'elina.romanova@mail.ru', 'Elina Romanova', 'Asia/Bishkek', '2025-03-07 19:05+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000047'::uuid, 'arsen.akunov@gmail.com', 'Arsen Akunov', 'Asia/Bishkek', '2025-03-08 10:24+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000048'::uuid, 'gulmira.salieva@yandex.ru', 'Gulmira Salieva', 'Asia/Bishkek', '2025-03-09 16:46+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000049'::uuid, 'pavel.nikitin@mail.ru', 'Pavel Nikitin', 'Asia/Bishkek', '2025-03-10 11:15+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000050'::uuid, 'roza.tokoeva@gmail.com', 'Roza Tokoeva', 'Asia/Bishkek', '2025-03-11 14:33+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000051'::uuid, 'aidana.child@gmail.com', 'Aidana Bekova', 'Asia/Bishkek', '2025-03-12 17:20+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000052'::uuid, 'daniel.child@mail.ru', 'Daniel Petrov', 'Asia/Bishkek', '2025-03-13 12:41+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000053'::uuid, 'aliya.child@gmail.com', 'Aliya Asanova', 'Asia/Bishkek', '2025-03-14 09:36+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000054'::uuid, 'umar.child@yandex.ru', 'Umar Karimov', 'Asia/Bishkek', '2025-03-15 15:22+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000055'::uuid, 'diana.child@mail.ru', 'Diana Ivanova', 'Asia/Bishkek', '2025-03-16 11:11+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000056'::uuid, 'arslan.child@gmail.com', 'Arslan Osmonov', 'Asia/Bishkek', '2025-03-17 18:05+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000057'::uuid, 'malika.child@yandex.ru', 'Malika Sadykova', 'Asia/Bishkek', '2025-03-18 13:14+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000058'::uuid, 'amir.child@mail.ru', 'Amir Sheraliev', 'Asia/Bishkek', '2025-03-19 10:48+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000059'::uuid, 'sofia.child@gmail.com', 'Sofia Kuznetsova', 'Asia/Bishkek', '2025-03-20 16:19+06'::timestamptz),
    ('00000000-0000-0000-0000-000000000060'::uuid, 'emil.child@mail.ru', 'Emil Moldobaev', 'Asia/Bishkek', '2025-03-21 08:50+06'::timestamptz)
)
INSERT INTO profiles (user_id, email, display_name, timezone, created_at, updated_at)
SELECT user_id, email, display_name, timezone, created_at, created_at + interval '3 days'
FROM profile_seed
ON CONFLICT (user_id) DO NOTHING;

WITH family_seed AS (
    SELECT
        ('10000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid AS id,
        ('00000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid AS owner_user_id,
        (ARRAY['Sultanov', 'Bekov', 'Petrov', 'Asanov', 'Mamatov', 'Karimov', 'Nurpeisov', 'Omurov', 'Ivanov', 'Toktomushev'])[1 + ((gs - 1) % 10)] || ' family' AS name,
        'Asia/Bishkek' AS timezone,
        '2025-02-01 09:00+06'::timestamptz + (gs * interval '9 hours') AS created_at
    FROM generate_series(1, 50) AS gs
)
INSERT INTO families (id, owner_user_id, name, timezone, created_at, updated_at)
SELECT id, owner_user_id, name, timezone, created_at, created_at + interval '2 days'
FROM family_seed
ON CONFLICT (id) DO NOTHING;

WITH child_seed AS (
    SELECT
        ('20000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid AS id,
        ('10000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid AS family_id,
        (ARRAY['Aidana', 'Daniel', 'Aliya', 'Umar', 'Diana', 'Arslan', 'Malika', 'Amir', 'Sofia', 'Emil', 'Aruuke', 'Timur', 'Meerim', 'Ruslan'])[1 + ((gs - 1) % 14)] AS nickname,
        7 + (gs % 10) AS age,
        CASE WHEN gs % 2 = 0 THEN 'boy' ELSE 'girl' END AS gender,
        CASE WHEN gs <= 10 THEN ('00000000-0000-0000-0000-' || lpad((50 + gs)::text, 12, '0'))::uuid ELSE NULL END AS claimed_by_user_id,
        1 + (gs % 8) AS level,
        40 + gs * 13 AS xp,
        gs % 11 AS current_streak_days,
        3 + (gs % 20) AS longest_streak_days,
        5 + (gs % 35) AS tasks_completed_count,
        '2026-03-01'::date + ((gs % 40) || ' days')::interval AS last_completed_on,
        '2025-03-01 10:00+06'::timestamptz + (gs * interval '5 hours') AS created_at
    FROM generate_series(1, 70) AS gs
)
INSERT INTO children (
    id, family_id, nickname, age, gender, claimed_by_user_id, invite_code,
    invite_code_expires_at, avatar_state, level, xp, current_streak_days,
    longest_streak_days, tasks_completed_count, last_completed_on, created_at, updated_at
)
SELECT
    id, family_id, nickname, age, gender, claimed_by_user_id,
    'SFN' || lpad(row_number() OVER (ORDER BY id)::text, 5, '0'),
    now() + interval '30 days',
    jsonb_build_object('hair', 'starter-hair-01', 'outfit', 'starter-outfit-01'),
    level, xp, current_streak_days, longest_streak_days, tasks_completed_count,
    last_completed_on::date, created_at, created_at + interval '1 day'
FROM child_seed
ON CONFLICT (id) DO NOTHING;

WITH tpl AS (
    SELECT
        ('30000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid AS id,
        ('20000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 70))::text, 12, '0'))::uuid AS child_id,
        (ARRAY[
            '50b7fedd-6288-470f-aafd-3576cce1a001',
            '50b7fedd-6288-470f-aafd-3576cce1a002',
            '50b7fedd-6288-470f-aafd-3576cce1a003',
            '50b7fedd-6288-470f-aafd-3576cce1a004'
        ])[1 + ((gs - 1) % 4)]::uuid AS catalog_item_id,
        ('00000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid AS created_by_user_id,
        CASE WHEN gs <= 20 THEN NULL ELSE ('30000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 20))::text, 12, '0'))::uuid END AS parent_template_id,
        (ARRAY['Complete Duolingo lesson', 'Walk outside after school', 'Solve logic puzzle', 'Chess puzzle practice', 'Read 15 pages'])[1 + ((gs - 1) % 5)] AS title,
        (ARRAY['learn', 'fitness', 'logic', 'learn', 'reading'])[1 + ((gs - 1) % 5)] AS category,
        (ARRAY['duolingo', 'steps', 'logic', 'chess', 'reading'])[1 + ((gs - 1) % 5)] AS task_type,
        10 + (gs % 4) * 5 AS coin_reward,
        15 + (gs % 5) * 5 AS xp_reward,
        '2025-03-15 09:00+06'::timestamptz + (gs * interval '3 hours') AS created_at
    FROM generate_series(1, 140) AS gs
)
INSERT INTO task_templates (
    id, child_id, catalog_item_id, created_by_user_id, parent_template_id, source,
    task_type, title, description, category, proof_mode, verification_mode,
    recurrence_rule, coin_reward, xp_reward, target_value, target_unit,
    metadata, status, created_at, updated_at
)
SELECT
    id, child_id, catalog_item_id, created_by_user_id, parent_template_id,
    CASE WHEN parent_template_id IS NULL THEN 'catalog' ELSE 'custom' END,
    task_type, title,
    'Parent-approved habit task with rewards adjusted for the child.',
    category,
    CASE WHEN task_type IN ('steps', 'logic') THEN 'reported_metric' ELSE 'text_image' END,
    CASE WHEN task_type IN ('steps', 'logic') THEN 'auto' ELSE 'parent_approval' END,
    'daily', coin_reward, xp_reward,
    CASE WHEN task_type = 'steps' THEN 5000 ELSE 1 END,
    CASE WHEN task_type = 'steps' THEN 'steps' ELSE 'lesson' END,
    jsonb_build_object('seeded', true),
    CASE WHEN id::text LIKE '%000000000137' THEN 'paused' ELSE 'active' END,
    created_at, created_at + interval '1 day'
FROM tpl
ON CONFLICT (id) DO NOTHING;

WITH inst AS (
    SELECT
        ('40000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid AS id,
        ('30000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 140))::text, 12, '0'))::uuid AS template_id,
        ('20000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 70))::text, 12, '0'))::uuid AS child_id,
        '2026-03-01'::date + ((gs - 1) % 45) AS due_on,
        CASE
            WHEN gs % 20 = 0 THEN 'rejected'
            WHEN gs % 10 = 0 THEN 'submitted'
            WHEN gs % 8 = 0 THEN 'scheduled'
            ELSE 'approved'
        END AS status,
        10 + (gs % 4) * 5 AS reward_coin_amount,
        15 + (gs % 5) * 5 AS reward_xp_amount,
        ('00000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid AS reviewed_by_user_id,
        '2026-03-01 16:00+06'::timestamptz + (gs * interval '4 hours') AS created_at
    FROM generate_series(1, 320) AS gs
)
INSERT INTO task_instances (
    id, template_id, child_id, due_on, status, reward_coin_amount, reward_xp_amount,
    progress_payload, submission_note, reviewed_by_user_id, review_note, submitted_at,
    reviewed_at, completed_at, created_at, updated_at
)
SELECT
    id, template_id, child_id, due_on, status, reward_coin_amount, reward_xp_amount,
    jsonb_build_object('progress', CASE WHEN status = 'approved' THEN 100 ELSE 50 END),
    CASE WHEN status IN ('approved', 'submitted', 'rejected') THEN 'Done after school, photo sent to parent.' ELSE NULL END,
    CASE WHEN status IN ('approved', 'rejected') THEN reviewed_by_user_id ELSE NULL END,
    CASE WHEN status = 'approved' THEN 'Looks good, reward approved.' WHEN status = 'rejected' THEN 'Need a clearer proof photo.' ELSE NULL END,
    CASE WHEN status IN ('approved', 'submitted', 'rejected') THEN created_at + interval '2 hours' ELSE NULL END,
    CASE WHEN status IN ('approved', 'rejected') THEN created_at + interval '3 hours' ELSE NULL END,
    CASE WHEN status = 'approved' THEN created_at + interval '3 hours' ELSE NULL END,
    created_at, created_at + interval '3 hours'
FROM inst
ON CONFLICT (template_id, due_on) DO NOTHING;

INSERT INTO task_reviews (id, task_instance_id, reviewer_user_id, decision, note, created_at)
SELECT
    ('50000000-0000-0000-0000-' || lpad(row_number() OVER (ORDER BY ti.id)::text, 12, '0'))::uuid,
    ti.id,
    ti.reviewed_by_user_id,
    CASE WHEN ti.status = 'approved' THEN 'approved' ELSE 'rejected' END,
    ti.review_note,
    ti.reviewed_at
FROM task_instances ti
WHERE ti.status IN ('approved', 'rejected')
  AND ti.reviewed_by_user_id IS NOT NULL
ON CONFLICT (id) DO NOTHING;

INSERT INTO child_app_rules (
    id, child_id, app_slug, is_enabled, daily_limit_minutes, redeem_coin_cost,
    redeem_reward_minutes, created_at, updated_at
)
SELECT
    ('60000000-0000-0000-0000-' || lpad(row_number() OVER (ORDER BY c.id, a.slug)::text, 12, '0'))::uuid,
    c.id, a.slug, true,
    a.default_daily_limit_minutes,
    a.default_redeem_coin_cost,
    a.default_redeem_reward_minutes,
    c.created_at, c.updated_at
FROM children c
CROSS JOIN app_catalog a
WHERE c.id::text BETWEEN '20000000-0000-0000-0000-000000000001' AND '20000000-0000-0000-0000-000000000070'
ON CONFLICT (child_id, app_slug) DO NOTHING;

WITH usage_seed AS (
    SELECT
        ('70000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid AS id,
        ('20000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 70))::text, 12, '0'))::uuid AS child_id,
        (ARRAY['youtube-kids', 'roblox', 'brawl-stars', 'minecraft'])[1 + ((gs - 1) % 4)] AS app_slug,
        '2026-03-01'::date + ((gs - 1) % 45) AS usage_date,
        CASE WHEN gs % 7 = 0 THEN 95 WHEN gs % 5 = 0 THEN 70 ELSE 25 + (gs % 35) END AS used_minutes,
        ('00000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid AS reported_by_user_id
    FROM generate_series(1, 360) AS gs
)
INSERT INTO child_app_usage (id, child_id, app_slug, usage_date, used_minutes, source, reported_by_user_id, created_at, updated_at)
SELECT
    id, child_id, app_slug, usage_date, used_minutes,
    CASE WHEN used_minutes > 80 THEN 'parent' ELSE 'device' END,
    reported_by_user_id,
    usage_date::timestamptz + interval '20 hours',
    usage_date::timestamptz + interval '20 hours'
FROM usage_seed
ON CONFLICT (child_id, app_slug, usage_date) DO NOTHING;

INSERT INTO coin_ledger_entries (
    id, child_id, entry_type, amount, balance_after, reference_type,
    reference_id, description, created_by_user_id, created_at
)
SELECT
    ('80000000-0000-0000-0000-' || lpad(row_number() OVER (ORDER BY ti.completed_at, ti.id)::text, 12, '0'))::uuid,
    ti.child_id,
    'earn',
    ti.reward_coin_amount,
    sum(ti.reward_coin_amount) OVER (PARTITION BY ti.child_id ORDER BY ti.completed_at, ti.id),
    'task_instance',
    ti.id,
    'Coins earned for approved task',
    ti.reviewed_by_user_id,
    ti.completed_at
FROM task_instances ti
WHERE ti.status = 'approved'
ON CONFLICT (id) DO NOTHING;

INSERT INTO app_time_grants (
    id, child_id, app_slug, granted_minutes, remaining_minutes, status,
    granted_by_user_id, granted_via, expires_at, created_at, updated_at
)
SELECT
    ('90000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid,
    ('20000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 70))::text, 12, '0'))::uuid,
    (ARRAY['youtube-kids', 'roblox', 'brawl-stars', 'minecraft'])[1 + ((gs - 1) % 4)],
    15 + (gs % 3) * 15,
    CASE WHEN gs % 4 = 0 THEN 0 ELSE 15 + (gs % 3) * 15 END,
    CASE WHEN gs % 4 = 0 THEN 'used' WHEN gs % 9 = 0 THEN 'expired' ELSE 'active' END,
    ('00000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid,
    CASE WHEN gs % 3 = 0 THEN 'coin_redemption' ELSE 'parent_bonus' END,
    now() + interval '14 days',
    '2026-03-05 18:00+06'::timestamptz + (gs * interval '8 hours'),
    '2026-03-05 18:00+06'::timestamptz + (gs * interval '8 hours')
FROM generate_series(1, 120) AS gs
ON CONFLICT (id) DO NOTHING;

INSERT INTO ai_conversations (
    id, family_id, child_id, created_by_user_id, surface, status, title, created_at, updated_at
)
SELECT
    ('a0000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid,
    ('10000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid,
    ('20000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 70))::text, 12, '0'))::uuid,
    ('00000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid,
    CASE WHEN gs % 2 = 0 THEN 'parent_dashboard' ELSE 'child_coach' END,
    CASE WHEN gs % 10 = 0 THEN 'closed' ELSE 'open' END,
    CASE WHEN gs % 2 = 0 THEN 'Weekly habit advice' ELSE 'Homework encouragement' END,
    '2026-03-10 09:00+06'::timestamptz + (gs * interval '12 hours'),
    '2026-03-10 09:00+06'::timestamptz + (gs * interval '12 hours') + interval '20 minutes'
FROM generate_series(1, 60) AS gs
ON CONFLICT (id) DO NOTHING;

INSERT INTO ai_messages (
    id, conversation_id, role, content, safety_outcome, prompt_version, metadata, created_by_user_id, created_at
)
SELECT
    ('b0000000-0000-0000-0000-' || lpad(gs::text, 12, '0'))::uuid,
    ('a0000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 60))::text, 12, '0'))::uuid,
    (ARRAY['user', 'assistant', 'user'])[1 + ((gs - 1) % 3)],
    (ARRAY[
        'How can I keep screen time fair after homework?',
        'Try a clear daily routine: homework first, then a small app-time reward.',
        'Жакшы, but my child forgets the walking task after school.'
    ])[1 + ((gs - 1) % 3)],
    'allowed',
    'family-rewards-v1',
    jsonb_build_object('seeded', true),
    ('00000000-0000-0000-0000-' || lpad((1 + ((gs - 1) % 50))::text, 12, '0'))::uuid,
    '2026-03-10 09:00+06'::timestamptz + (gs * interval '4 hours')
FROM generate_series(1, 180) AS gs
ON CONFLICT (id) DO NOTHING;
