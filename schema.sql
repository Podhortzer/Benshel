-- =====================================================================
--  הבן של ביאטו: הגדרת הדאטה-בייס
--  הדביקו את כל הקובץ ב-Supabase ← SQL Editor ← New query, ולחצו Run.
--  לפני כן החליפו בשורה האחרונה את YOUR_EMAIL@gmail.com במייל שלכם.
-- =====================================================================

-- כל תרגיל שמשתמש סיים = שורה אחת
create table if not exists public.results (
  id         bigint generated always as identity primary key,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  day        date not null,          -- התאריך המקומי של המשתמש
  mode       text not null,          -- סוג התרגיל (ivu, ivd, ch, sc, nt, md, pr, rh, sgu, sgd...)
  item       text,                   -- למשל איזה מרווח / אקורד
  diff       text,                   -- רמת הקושי שהמשתמש בחר
  ok         boolean not null
);
create index if not exists results_user_day on public.results (user_id, day);

-- אבטחה: כל משתמש יכול להוסיף ולקרוא רק את השורות של עצמו
alter table public.results enable row level security;
drop policy if exists "insert own results" on public.results;
create policy "insert own results" on public.results
  for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "read own results" on public.results;
create policy "read own results" on public.results
  for select to authenticated using (user_id = auth.uid());

-- רשימת המנהלים (לפי מייל). אין אליה גישה מהאפליקציה.
create table if not exists public.admins (email text primary key);
alter table public.admins enable row level security;

-- הדוח האישי של המשתמש: סיכום לפי יום וסוג תרגיל
create or replace function public.my_daily()
returns table (day date, mode text, n bigint, correct bigint)
language sql stable security invoker set search_path = public as $$
  select r.day, r.mode, count(*), count(*) filter (where r.ok)
  from results r where r.user_id = auth.uid()
  group by r.day, r.mode order by r.day;
$$;

-- האם המשתמש המחובר הוא מנהל
create or replace function public.is_admin()
returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from admins a where lower(a.email) = lower(auth.jwt() ->> 'email'));
$$;

-- למנהל: פעילות יומית של כל המשתמשים יחד (בלי שמות)
create or replace function public.admin_activity()
returns table (day date, users bigint, new_users bigint, n bigint, correct bigint)
language sql stable security definer set search_path = public as $$
  with f as (select user_id, min(day) as d0 from results group by user_id)
  select r.day, count(distinct r.user_id),
         count(distinct case when r.day = f.d0 then r.user_id end),
         count(*), count(*) filter (where r.ok)
  from results r join f on f.user_id = r.user_id
  where public.is_admin()
  group by r.day order by r.day;
$$;

-- למנהל: הצלחה לפי "כמה ימים עברו מאז שהמשתמש התחיל", סוג תרגיל ורמת קושי
create or replace function public.admin_progress()
returns table (dss int, mode text, diff text, users bigint, n bigint, correct bigint)
language sql stable security definer set search_path = public as $$
  with f as (select user_id, min(day) as d0 from results group by user_id)
  select (r.day - f.d0)::int, r.mode, coalesce(r.diff, ''), count(distinct r.user_id),
         count(*), count(*) filter (where r.ok)
  from results r join f on f.user_id = r.user_id
  where public.is_admin()
  group by 1, 2, 3;
$$;

-- למנהל: כמה משתמשים יש בסך הכול ומתי כל אחד התחיל (בלי זהות)
create or replace function public.admin_users()
returns table (users bigint, active7 bigint, total_results bigint)
language sql stable security definer set search_path = public as $$
  select count(distinct user_id),
         count(distinct user_id) filter (where day >= current_date - 6),
         count(*)
  from results where public.is_admin();
$$;

revoke all on function public.is_admin(), public.admin_activity(), public.admin_progress(), public.admin_users() from public, anon;
grant execute on function public.my_daily(), public.is_admin(), public.admin_activity(), public.admin_progress(), public.admin_users() to authenticated;

-- ↓↓↓ החליפו במייל שלכם (המייל של חשבון Google שאיתו תתחברו)
insert into public.admins (email) values ('YOUR_EMAIL@gmail.com') on conflict do nothing;
