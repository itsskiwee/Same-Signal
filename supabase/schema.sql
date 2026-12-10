-- Paste into Supabase dashboard > SQL Editor and run once.
-- Also enable: Authentication > Sign In / Providers > "Allow anonymous sign-ins".

create table if not exists public.responses (
  user_id    uuid primary key default auth.uid() references auth.users on delete cascade,
  choice     smallint not null check (choice between 0 and 3),
  guess      smallint not null check (guess between 0 and 100),
  created_at timestamptz not null default now()
);

alter table public.responses enable row level security;

-- Each (anonymous) user can insert and read only their own answer.
drop policy if exists "insert own" on public.responses;
create policy "insert own" on public.responses
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "select own" on public.responses;
create policy "select own" on public.responses
  for select to authenticated using (user_id = auth.uid());

-- Aggregate counts per choice (0-3), including zeros. No individual rows exposed.
create or replace function public.get_results()
returns table (choice smallint, votes bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select c::smallint as choice, count(r.user_id) as votes
  from generate_series(0, 3) as c
  left join public.responses r on r.choice = c
  group by c
  order by c;
$$;

revoke execute on function public.get_results() from public, anon;
grant execute on function public.get_results() to authenticated;
