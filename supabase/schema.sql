-- 小满孕记 (XiaoMan Bump) Supabase PostgreSQL Schema
-- 在 Supabase Dashboard -> SQL Editor 中执行本文件，即可开启夫妻双端云同步

create extension if not exists "uuid-ossp";

-- 1. 家庭空间
create table if not exists families (
  id uuid primary key default uuid_generate_v4(),
  invite_code text unique not null,
  created_at timestamptz not null default now()
);

-- 2. 用户资料 (关联 auth.users)
create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  family_id uuid references families(id) on delete set null,
  role text not null check (role in ('mom', 'dad')),
  nickname text not null default '',
  created_at timestamptz not null default now()
);

-- 3. 孕期建档配置
create table if not exists pregnancy_config (
  id uuid primary key default uuid_generate_v4(),
  family_id uuid unique not null references families(id) on delete cascade,
  lmp_date date not null,
  due_date date not null,
  pre_height_cm double precision,
  pre_weight_kg double precision,
  baby_nickname text default '小宝贝',
  updated_at timestamptz not null default now()
);

-- 4. 数胎动记录
create table if not exists kick_sessions (
  id uuid primary key default uuid_generate_v4(),
  family_id uuid not null references families(id) on delete cascade,
  start_time timestamptz not null,
  end_time timestamptz not null,
  effective_count integer not null default 0,
  total_taps integer not null default 0,
  tap_timestamps jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

-- 5. 宫缩记录
create table if not exists contraction_logs (
  id uuid primary key default uuid_generate_v4(),
  family_id uuid not null references families(id) on delete cascade,
  start_time timestamptz not null,
  end_time timestamptz not null,
  duration_sec integer not null,
  interval_sec integer,
  intensity text default 'moderate' check (intensity in ('mild', 'moderate', 'strong')),
  created_at timestamptz not null default now()
);

-- 6. 体征记录 (体重 / 血糖 / 血压)
create table if not exists health_metrics (
  id uuid primary key default uuid_generate_v4(),
  family_id uuid not null references families(id) on delete cascade,
  metric_type text not null check (metric_type in ('weight', 'blood_sugar', 'blood_pressure')),
  value_primary double precision not null,
  value_secondary double precision,
  tag text,
  recorded_at timestamptz not null default now(),
  note text
);

-- 7. 产检日程与 AI 报告存档
create table if not exists checkups (
  id uuid primary key default uuid_generate_v4(),
  family_id uuid not null references families(id) on delete cascade,
  week_number integer not null,
  title text not null,
  description text,
  scheduled_date date,
  status text not null default 'pending' check (status in ('pending', 'completed')),
  report_image_urls jsonb not null default '[]'::jsonb,
  ai_analysis jsonb,
  note text,
  updated_at timestamptz not null default now()
);

-- 8. 共享待产包清单
create table if not exists checklist_items (
  id uuid primary key default uuid_generate_v4(),
  family_id uuid not null references families(id) on delete cascade,
  category text not null check (category in ('mom', 'baby', 'docs', 'dad')),
  title text not null,
  quantity integer not null default 1,
  is_checked boolean not null default false,
  note text,
  updated_at timestamptz not null default now()
);

-- 9. 孕期日记
create table if not exists diary_entries (
  id uuid primary key default uuid_generate_v4(),
  family_id uuid not null references families(id) on delete cascade,
  author_id uuid references profiles(id) on delete set null,
  week_number integer not null,
  content text not null,
  image_urls jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

-- 开启行级安全策略 (RLS)
alter table families enable row level security;
alter table profiles enable row level security;
alter table pregnancy_config enable row level security;
alter table kick_sessions enable row level security;
alter table contraction_logs enable row level security;
alter table health_metrics enable row level security;
alter table checkups enable row level security;
alter table checklist_items enable row level security;
alter table diary_entries enable row level security;

-- 辅助函数：获取当前用户的 family_id
create or replace function get_my_family_id()
returns uuid
language sql
security definer
stable
as $$
  select family_id from profiles where id = auth.uid() limit 1;
$$;

-- 示例策略：同家庭成员可读写本家庭数据
create policy "Family members access pregnancy_config" on pregnancy_config
  for all using (family_id = get_my_family_id());
create policy "Family members access kick_sessions" on kick_sessions
  for all using (family_id = get_my_family_id());
create policy "Family members access contraction_logs" on contraction_logs
  for all using (family_id = get_my_family_id());
create policy "Family members access health_metrics" on health_metrics
  for all using (family_id = get_my_family_id());
create policy "Family members access checkups" on checkups
  for all using (family_id = get_my_family_id());
create policy "Family members access checklist_items" on checklist_items
  for all using (family_id = get_my_family_id());
create policy "Family members access diary_entries" on diary_entries
  for all using (family_id = get_my_family_id());

-- 10. 轻量级双人同步快照表（开箱即用，按 invite_code 同步）
create table if not exists family_sync_snapshots (
  invite_code text primary key,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);
