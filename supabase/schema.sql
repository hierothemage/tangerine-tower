-- Tangerine Tower: shared leaderboard
-- Run this once in Supabase: Dashboard -> SQL Editor -> New query -> paste -> Run.

create table if not exists public.scores (
  id          bigint generated always as identity primary key,
  name        text        not null check (char_length(name) between 1 and 14),
  tangerines  int         not null check (tangerines between 0 and 5000),
  level       int         not null check (level between 1 and 100),
  meters      int         not null default 0 check (meters between 0 and 100000),
  hero        text        not null check (hero in ('puppy', 'princess')),
  created_at  timestamptz not null default now()
);

-- Row Level Security: the browser (anon role, publishable key) may only READ and ADD scores.
-- Nobody using the publishable key can edit or delete rows.
alter table public.scores enable row level security;

-- Supabase may give new tables extra default permissions; remove them all first,
-- then give the browser only what it needs (read + add).
revoke all on public.scores from anon, authenticated;
grant select, insert on public.scores to anon;

drop policy if exists "anyone can read scores" on public.scores;
create policy "anyone can read scores" on public.scores
  for select to anon using (true);

drop policy if exists "anyone can add a score" on public.scores;
create policy "anyone can add a score" on public.scores
  for insert to anon with check (true);

-- Speeds up the top-10 query.
create index if not exists scores_rank_idx
  on public.scores (tangerines desc, level desc, meters desc, created_at asc);

-- ---------------------------------------------------------------
-- Maintenance (run by hand in the SQL Editor when needed; not part of setup)
--
-- See the newest scores:
--   select * from public.scores order by created_at desc limit 50;
--
-- Remove a fake or rude score (replace 123 with the row's id):
--   delete from public.scores where id = 123;
-- ---------------------------------------------------------------
