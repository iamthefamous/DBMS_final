-- Clean SQL without a custom schema prefix.
-- PostgreSQL-compatible schema for the DBMS final project.

CREATE TABLE profiles (
  user_id uuid NOT NULL,
  email character varying,
  display_name character varying,
  avatar_url text,
  bio text,
  timezone character varying,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT profiles_pkey PRIMARY KEY (user_id)
);

CREATE TABLE families (
  id uuid NOT NULL,
  owner_user_id uuid NOT NULL UNIQUE,
  name character varying,
  timezone character varying,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  parent_invite_code character varying UNIQUE,
  parent_invite_expires_at timestamp with time zone,
  CONSTRAINT families_pkey PRIMARY KEY (id)
);

CREATE TABLE app_catalog (
  slug character varying NOT NULL,
  display_name character varying NOT NULL,
  icon_url text,
  default_daily_limit_minutes integer NOT NULL DEFAULT 60,
  default_redeem_coin_cost integer NOT NULL DEFAULT 100,
  default_redeem_reward_minutes integer NOT NULL DEFAULT 30,
  sort_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT app_catalog_pkey PRIMARY KEY (slug)
);

CREATE TABLE app_settings (
  key character varying NOT NULL,
  value text NOT NULL,
  description text,
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT app_settings_pkey PRIMARY KEY (key)
);

CREATE TABLE avatar_items (
  id uuid NOT NULL,
  item_key character varying NOT NULL UNIQUE,
  name character varying NOT NULL,
  description text,
  slot character varying NOT NULL,
  coin_cost integer NOT NULL CHECK (coin_cost >= 0),
  rarity character varying NOT NULL,
  metadata jsonb,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT avatar_items_pkey PRIMARY KEY (id)
);

CREATE TABLE task_catalog_items (
  id uuid NOT NULL,
  catalog_key character varying NOT NULL UNIQUE,
  task_type character varying NOT NULL,
  title character varying NOT NULL,
  description text,
  category character varying NOT NULL,
  proof_mode character varying NOT NULL,
  verification_mode character varying NOT NULL,
  recurrence_rule character varying NOT NULL,
  default_coin_reward integer NOT NULL CHECK (default_coin_reward >= 0),
  default_xp_reward integer NOT NULL CHECK (default_xp_reward >= 0),
  target_value integer,
  target_unit character varying,
  content_ref character varying,
  metadata jsonb,
  is_default_for_new_child boolean NOT NULL DEFAULT false,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT task_catalog_items_pkey PRIMARY KEY (id)
);

CREATE TABLE waiting_list (
  id uuid NOT NULL,
  email text NOT NULL UNIQUE,
  utm_source text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT waiting_list_pkey PRIMARY KEY (id)
);

CREATE TABLE family_parents (
  id uuid NOT NULL,
  family_id uuid NOT NULL,
  user_id uuid NOT NULL UNIQUE,
  role character varying NOT NULL DEFAULT 'admin'::character varying CHECK (role::text = 'admin'::text),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT family_parents_pkey PRIMARY KEY (id),
  CONSTRAINT fk_family_parents_family_id FOREIGN KEY (family_id) REFERENCES families(id)
);

CREATE TABLE children (
  id uuid NOT NULL,
  family_id uuid NOT NULL,
  nickname character varying NOT NULL,
  age integer NOT NULL CHECK (age >= 0 AND age <= 18),
  gender character varying,
  claimed_by_user_id uuid UNIQUE,
  invite_code character varying UNIQUE,
  invite_code_expires_at timestamp with time zone,
  avatar_state jsonb,
  level integer NOT NULL DEFAULT 1,
  xp integer NOT NULL DEFAULT 0,
  current_streak_days integer NOT NULL DEFAULT 0,
  longest_streak_days integer NOT NULL DEFAULT 0,
  tasks_completed_count integer NOT NULL DEFAULT 0,
  last_completed_on date,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT children_pkey PRIMARY KEY (id),
  CONSTRAINT fk_children_family_id FOREIGN KEY (family_id) REFERENCES families(id)
);

CREATE TABLE ai_conversations (
  id uuid NOT NULL,
  family_id uuid NOT NULL,
  child_id uuid,
  created_by_user_id uuid,
  surface character varying NOT NULL,
  status character varying NOT NULL,
  title character varying,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ai_conversations_pkey PRIMARY KEY (id),
  CONSTRAINT fk_ai_conversations_family_id FOREIGN KEY (family_id) REFERENCES families(id),
  CONSTRAINT fk_ai_conversations_child_id FOREIGN KEY (child_id) REFERENCES children(id)
);

CREATE TABLE ai_messages (
  id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  role character varying NOT NULL,
  content text NOT NULL,
  safety_outcome character varying NOT NULL,
  prompt_version character varying,
  metadata jsonb,
  created_by_user_id uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ai_messages_pkey PRIMARY KEY (id),
  CONSTRAINT fk_ai_messages_conversation_id FOREIGN KEY (conversation_id) REFERENCES ai_conversations(id)
);

CREATE TABLE app_time_grants (
  id uuid NOT NULL,
  child_id uuid NOT NULL,
  app_slug character varying NOT NULL,
  granted_minutes integer NOT NULL CHECK (granted_minutes >= 0),
  remaining_minutes integer NOT NULL CHECK (remaining_minutes >= 0),
  status character varying NOT NULL,
  granted_by_user_id uuid,
  granted_via character varying NOT NULL,
  expires_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT app_time_grants_pkey PRIMARY KEY (id),
  CONSTRAINT fk_app_time_grants_child_id FOREIGN KEY (child_id) REFERENCES children(id),
  CONSTRAINT fk_app_time_grants_app_slug FOREIGN KEY (app_slug) REFERENCES app_catalog(slug)
);

CREATE TABLE child_app_rules (
  id uuid NOT NULL,
  child_id uuid NOT NULL,
  app_slug character varying NOT NULL,
  is_enabled boolean NOT NULL DEFAULT true,
  daily_limit_minutes integer NOT NULL CHECK (daily_limit_minutes >= 0),
  redeem_coin_cost integer NOT NULL CHECK (redeem_coin_cost >= 0),
  redeem_reward_minutes integer NOT NULL CHECK (redeem_reward_minutes >= 0),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT child_app_rules_pkey PRIMARY KEY (id),
  CONSTRAINT fk_child_app_rules_child_id FOREIGN KEY (child_id) REFERENCES children(id),
  CONSTRAINT fk_child_app_rules_app_slug FOREIGN KEY (app_slug) REFERENCES app_catalog(slug),
  CONSTRAINT uq_child_app_rules_child_app UNIQUE (child_id, app_slug)
);

CREATE TABLE child_app_usage (
  id uuid NOT NULL,
  child_id uuid NOT NULL,
  app_slug character varying NOT NULL,
  usage_date date NOT NULL,
  used_minutes integer NOT NULL CHECK (used_minutes >= 0),
  source character varying NOT NULL,
  reported_by_user_id uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT child_app_usage_pkey PRIMARY KEY (id),
  CONSTRAINT fk_child_app_usage_child_id FOREIGN KEY (child_id) REFERENCES children(id),
  CONSTRAINT fk_child_app_usage_app_slug FOREIGN KEY (app_slug) REFERENCES app_catalog(slug),
  CONSTRAINT uq_child_app_usage_child_app_date UNIQUE (child_id, app_slug, usage_date)
);

CREATE TABLE child_avatar_inventory (
  id uuid NOT NULL,
  child_id uuid NOT NULL,
  avatar_item_id uuid NOT NULL,
  source character varying NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT child_avatar_inventory_pkey PRIMARY KEY (id),
  CONSTRAINT fk_child_avatar_inventory_child_id FOREIGN KEY (child_id) REFERENCES children(id),
  CONSTRAINT fk_child_avatar_inventory_avatar_item_id FOREIGN KEY (avatar_item_id) REFERENCES avatar_items(id),
  CONSTRAINT uq_child_avatar_inventory_child_item UNIQUE (child_id, avatar_item_id)
);

CREATE TABLE coin_ledger_entries (
  id uuid NOT NULL,
  child_id uuid NOT NULL,
  entry_type character varying NOT NULL,
  amount integer NOT NULL,
  balance_after integer NOT NULL CHECK (balance_after >= 0),
  reference_type character varying,
  reference_id uuid,
  description text,
  created_by_user_id uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT coin_ledger_entries_pkey PRIMARY KEY (id),
  CONSTRAINT fk_coin_ledger_entries_child_id FOREIGN KEY (child_id) REFERENCES children(id)
);

CREATE TABLE task_templates (
  id uuid NOT NULL,
  child_id uuid NOT NULL,
  catalog_item_id uuid,
  created_by_user_id uuid,
  source character varying NOT NULL,
  task_type character varying NOT NULL,
  title character varying NOT NULL,
  description text,
  category character varying NOT NULL,
  proof_mode character varying NOT NULL,
  verification_mode character varying NOT NULL,
  recurrence_rule character varying NOT NULL,
  coin_reward integer NOT NULL CHECK (coin_reward >= 0),
  xp_reward integer NOT NULL CHECK (xp_reward >= 0),
  target_value integer,
  target_unit character varying,
  content_ref character varying,
  metadata jsonb,
  status character varying NOT NULL DEFAULT 'active'::character varying,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT task_templates_pkey PRIMARY KEY (id),
  CONSTRAINT fk_task_templates_child_id FOREIGN KEY (child_id) REFERENCES children(id),
  CONSTRAINT fk_task_templates_catalog_item_id FOREIGN KEY (catalog_item_id) REFERENCES task_catalog_items(id)
);

CREATE TABLE task_instances (
  id uuid NOT NULL,
  template_id uuid NOT NULL,
  child_id uuid NOT NULL,
  due_on date NOT NULL,
  status character varying NOT NULL,
  reward_coin_amount integer NOT NULL CHECK (reward_coin_amount >= 0),
  reward_xp_amount integer NOT NULL CHECK (reward_xp_amount >= 0),
  progress_payload jsonb,
  submission_note text,
  submission_payload jsonb,
  submission_image_url text,
  submission_image_object_key text,
  submitted_at timestamp with time zone,
  reviewed_by_user_id uuid,
  review_note text,
  reviewed_at timestamp with time zone,
  completed_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT task_instances_pkey PRIMARY KEY (id),
  CONSTRAINT fk_task_instances_child_id FOREIGN KEY (child_id) REFERENCES children(id),
  CONSTRAINT fk_task_instances_template_id FOREIGN KEY (template_id) REFERENCES task_templates(id),
  CONSTRAINT uq_task_instances_template_due_on UNIQUE (template_id, due_on)
);

CREATE TABLE task_reviews (
  id uuid NOT NULL,
  task_instance_id uuid NOT NULL,
  reviewer_user_id uuid NOT NULL,
  decision character varying NOT NULL,
  note text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT task_reviews_pkey PRIMARY KEY (id),
  CONSTRAINT fk_task_reviews_task_instance_id FOREIGN KEY (task_instance_id) REFERENCES task_instances(id)
);
