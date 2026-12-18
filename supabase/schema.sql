-- v2: run once per project (also safe to rerun on a v1 installation).
-- Keep old data for manual recovery; never grant ownership based on a v1 code.
begin;
alter table if exists public.family_sync_snapshots enable row level security;
do $$ begin
  if to_regclass('public.family_sync_snapshots') is not null then
    revoke all on public.family_sync_snapshots from public, anon, authenticated;
  end if;
end $$;

create table if not exists public.bump_families (
  id uuid primary key default gen_random_uuid(),
  code_hash text unique not null
);
create table if not exists public.bump_members (
  family_id uuid references public.bump_families on delete cascade,
  user_id uuid references auth.users on delete cascade,
  primary key (family_id, user_id)
);
create table if not exists public.bump_snapshots (
  family_id uuid primary key references public.bump_families on delete cascade,
  revision integer not null,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.bump_families enable row level security;
alter table public.bump_members enable row level security;
alter table public.bump_snapshots enable row level security;
revoke all on public.bump_families, public.bump_members, public.bump_snapshots from public, anon, authenticated;
grant select on public.bump_members, public.bump_snapshots to authenticated;
drop policy if exists own_memberships on public.bump_members;
create policy own_memberships on public.bump_members for select to authenticated
  using (user_id = (select auth.uid()));
drop policy if exists family_read on public.bump_snapshots;
create policy family_read on public.bump_snapshots for select to authenticated
  using (family_id in (select m.family_id from public.bump_members m));

-- Serialize enrolment for each family, including concurrent first joins.
create or replace function public.join_bump(code text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare f uuid; u uuid := auth.uid();
begin
  if u is null or code is null or code !~ '^[0-9a-f]{64}$' then
    raise exception 'invalid';
  end if;
  insert into public.bump_families(code_hash) values(code) on conflict do nothing;
  select id into strict f from public.bump_families where code_hash=code for update;
  if not exists (select from public.bump_members where family_id=f and user_id=u) then
    if (select count(*) from public.bump_members where family_id=f) >= 2 then
      raise exception 'full';
    end if;
    insert into public.bump_members values(f,u);
  end if;
  return f;
end $$;

create or replace function public.save_bump(f uuid, expected integer, data jsonb) returns integer
language plpgsql security definer set search_path = '' as $$
declare next_revision integer;
begin
  if not exists (select from public.bump_members where family_id=f and user_id=auth.uid()) then
    raise exception 'denied';
  end if;
  if expected=0 then
    insert into public.bump_snapshots(family_id,revision,payload) values(f,1,data)
      on conflict do nothing returning revision into next_revision;
  else
    update public.bump_snapshots set revision=revision+1, payload=data, updated_at=now()
      where family_id=f and revision=expected returning revision into next_revision;
  end if;
  if next_revision is null then raise exception 'conflict'; end if;
  return next_revision;
end $$;
revoke all on function public.join_bump(text), public.save_bump(uuid,integer,jsonb) from public, anon;
grant execute on function public.join_bump(text), public.save_bump(uuid,integer,jsonb) to authenticated;

insert into storage.buckets(id,name,public) values ('family-media','family-media',false)
  on conflict(id) do update set public=false;
drop policy if exists bump_read on storage.objects;
create policy bump_read on storage.objects for select to authenticated using (
  bucket_id='family-media' and split_part(name,'/',1) in
    (select m.family_id::text from public.bump_members m));
drop policy if exists bump_insert on storage.objects;
create policy bump_insert on storage.objects for insert to authenticated with check (
  bucket_id='family-media' and split_part(name,'/',1) in
    (select m.family_id::text from public.bump_members m));
commit;
