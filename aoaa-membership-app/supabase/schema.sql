-- LEGACY EXAMPLE ONLY: do not run against the live AOAA database.
-- This minimal account-foundation schema is not the complete AOAA production schema.
-- Public registration always creates a standard member account.
create type public.aoaa_role as enum ('member','bailiff','committee','administrator');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 email text,
 full_name text,
 role public.aoaa_role not null default 'member',
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
create policy "Members can read own profile" on public.profiles for select to authenticated using (auth.uid() = id);
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
-- No browser-side UPDATE permission: users cannot alter their own role or trusted fields.
create or replace function public.handle_new_aoaa_user() returns trigger language plpgsql security definer set search_path = '' as $$
begin
 insert into public.profiles(id,email,full_name,role)
 values(new.id,new.email,nullif(trim(new.raw_user_meta_data ->> 'full_name'),''),'member'::public.aoaa_role);
 return new;
end; $$;
drop trigger if exists on_aoaa_auth_user_created on auth.users;
create trigger on_aoaa_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_aoaa_user();
create or replace function public.set_updated_at() returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at=now(); return new; end; $$;
create trigger profiles_set_updated_at before update on public.profiles for each row execute procedure public.set_updated_at();
-- Assign staff roles only through a trusted administrative process. Never expose service-role credentials in browser code.
