-- Run once in the Supabase project's SQL Editor. Each player can access only their own cloud save.
create table if not exists public.player_backups (
  user_id uuid primary key references auth.users(id) on delete cascade,
  revision integer not null default 1 check (revision > 0),
  snapshot jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.player_backups enable row level security;
revoke all on public.player_backups from anon;
grant select, insert, update on public.player_backups to authenticated;
drop policy if exists "Players can read own backups" on public.player_backups;
create policy "Players can read own backups" on public.player_backups for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Players can create own backups" on public.player_backups;
create policy "Players can create own backups" on public.player_backups for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Players can update own backups" on public.player_backups;
create policy "Players can update own backups" on public.player_backups for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
