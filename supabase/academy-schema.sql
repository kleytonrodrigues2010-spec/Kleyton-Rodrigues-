begin;
create table public.kr_academy_members (
 user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.kr_academy_members enable row level security;
revoke all on public.kr_academy_members from public, anon, authenticated;
grant select on public.kr_academy_members to authenticated;
create policy kr_academy_member_read on public.kr_academy_members for select to authenticated using (user_id = (select auth.uid()) AND coalesce((select auth.jwt())->>'is_anonymous','false') = 'false');

create table public.kr_academy_progress (
 user_id uuid primary key references public.kr_academy_members(user_id) on delete cascade,
 revision bigint not null check (revision > 0),
 data jsonb not null check (jsonb_typeof(data) = 'object' and octet_length(data::text) <= 6000000)
);
alter table public.kr_academy_progress enable row level security;
revoke all on public.kr_academy_progress from public, anon, authenticated;
grant select, insert, update on public.kr_academy_progress to authenticated;
create policy kr_academy_progress_read on public.kr_academy_progress for select to authenticated using (user_id = (select auth.uid()) and exists (select 1 from public.kr_academy_members m where m.user_id = (select auth.uid())));
create policy kr_academy_progress_insert on public.kr_academy_progress for insert to authenticated with check (user_id = (select auth.uid()) and exists (select 1 from public.kr_academy_members m where m.user_id = (select auth.uid())));
create policy kr_academy_progress_update on public.kr_academy_progress for update to authenticated using (user_id = (select auth.uid()) and exists (select 1 from public.kr_academy_members m where m.user_id = (select auth.uid()))) with check (user_id = (select auth.uid()) and exists (select 1 from public.kr_academy_members m where m.user_id = (select auth.uid())));
commit;
-- A associação da conta autorizada é configurada separadamente no projeto.
