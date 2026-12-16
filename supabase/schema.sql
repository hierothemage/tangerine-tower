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

-- Anti-spam guard: runs before every new score is added.
--   * Stamps the real time, so nobody can fake when a score was made.
--   * Refuses new scores if more than 20 arrived in the last minute (for the whole game).
--   * Refuses new scores once the table holds 20,000 rows, so the free database can't fill up.
-- When a score is refused, the game keeps it on the player's device instead.
create index if not exists scores_created_idx on public.scores (created_at);

create or replace function public.scores_guard()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.created_at := now();

  if (select count(*) from public.scores
      where created_at > now() - interval '1 minute') >= 20 then
    raise exception 'Too many scores right now. Please try again in a minute.';
  end if;

  if (select count(*) from public.scores) >= 20000 then
    raise exception 'The leaderboard is full.';
  end if;

  return new;
end;
$$;

-- Nobody needs to call this function directly; the trigger still runs it.
revoke all on function public.scores_guard() from public, anon, authenticated;

drop trigger if exists scores_guard on public.scores;
create trigger scores_guard
  before insert on public.scores
  for each row execute function public.scores_guard();

-- ---------------------------------------------------------------
-- Maintenance (run by hand in the SQL Editor when needed; not part of setup)
--
-- See the newest scores:
--   select * from public.scores order by created_at desc limit 50;
--
-- Remove a fake or rude score (replace 123 with the row's id):
--   delete from public.scores where id = 123;
-- ---------------------------------------------------------------
