-- Lens Lab: Supabase schema
-- 1) เปิด Authentication > Providers > Anonymous Sign-Ins
-- 2) สมัครบัญชีครูผ่าน Authentication > Users (email/password)
-- 3) หลังสมัครครูแล้ว รัน SQL ด้านล่างเพื่อให้ role=teacher
create extension if not exists pgcrypto;
create table if not exists public.profiles(
 user_id uuid primary key references auth.users(id) on delete cascade,
 role text not null default 'student' check(role in ('student','teacher')),
 created_at timestamptz default now()
);
create table if not exists public.students(
 id uuid primary key default gen_random_uuid(),
 user_id uuid unique not null references auth.users(id) on delete cascade,
 full_name text not null,
 student_no text not null,
 class_name text not null,
 created_at timestamptz default now()
);
create table if not exists public.test_results(
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id) on delete cascade,
 test_type text not null check(test_type in ('pre','post')),
 score int not null,
 total int not null,
 created_at timestamptz default now()
);
create table if not exists public.lab_records(
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id) on delete cascade,
 task_index int not null,
 object_distance numeric not null,
 focal_length numeric not null,
 answer_di numeric not null,
 image_description text not null,
 observation text,
 correct boolean default false,
 created_at timestamptz default now()
);
create table if not exists public.lessons(
 id uuid primary key default gen_random_uuid(),
 title text not null,
 url text not null,
 created_at timestamptz default now()
);
alter table public.profiles enable row level security;
alter table public.students enable row level security;
alter table public.test_results enable row level security;
alter table public.lab_records enable row level security;
alter table public.lessons enable row level security;
-- สร้าง profile นักเรียนอัตโนมัติเมื่อมี auth user (role เริ่มต้น student)
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(user_id,role) values(new.id,'student') on conflict do nothing; return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
create or replace function public.is_teacher() returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.profiles where user_id=auth.uid() and role='teacher'); $$;
create policy "profile self read" on public.profiles for select to authenticated using(user_id=auth.uid() or public.is_teacher());
create policy "student profile self insert" on public.students for insert to authenticated with check(user_id=auth.uid());
create policy "student profile self read or teacher" on public.students for select to authenticated using(user_id=auth.uid() or public.is_teacher());
create policy "student profile self update" on public.students for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "teacher delete students" on public.students for delete to authenticated using(public.is_teacher());
create policy "student own test insert" on public.test_results for insert to authenticated with check(exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "student own test read or teacher" on public.test_results for select to authenticated using(exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()) or public.is_teacher());
create policy "student own lab insert" on public.lab_records for insert to authenticated with check(exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()));
create policy "student own lab read or teacher" on public.lab_records for select to authenticated using(exists(select 1 from public.students s where s.id=student_id and s.user_id=auth.uid()) or public.is_teacher());
create policy "teacher manage lessons" on public.lessons for all to authenticated using(public.is_teacher()) with check(public.is_teacher());
-- หลังสร้างบัญชีครูแล้ว ให้แทน UUID ด้วย user id ของครู:
-- insert into public.profiles(user_id, role) values ('UUID-ครู', 'teacher')
-- on conflict(user_id) do update set role='teacher';
