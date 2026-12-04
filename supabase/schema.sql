-- S3DEX G4MING: banco do site (rode uma vez no SQL Editor do Supabase)

create table if not exists public.docs (
  collection text not null check (collection in ('posts','teams','players','site','camps')),
  id text not null check (char_length(id) between 1 and 80),
  data jsonb not null default '{}'::jsonb check (pg_column_size(data) < 20000),
  author_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (collection, id)
);

create table if not exists public.membros (
  email text primary key check (email = lower(email)),
  role text not null default 'membro' check (role in ('membro','admin')),
  created_at timestamptz not null default now()
);

create schema if not exists private;
grant usage on schema private to authenticated;

create or replace function private.is_member() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.membros m where m.email = lower(coalesce(auth.jwt()->>'email','')));
$$;

create or replace function private.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.membros m where m.email = lower(coalesce(auth.jwt()->>'email','')) and m.role = 'admin');
$$;

revoke execute on function private.is_member() from public, anon;
revoke execute on function private.is_admin() from public, anon;
grant execute on function private.is_member() to authenticated;
grant execute on function private.is_admin() to authenticated;

create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;

drop trigger if exists docs_touch on public.docs;
create trigger docs_touch before update on public.docs
for each row execute function public.touch_updated_at();

alter table public.docs enable row level security;
alter table public.membros enable row level security;

drop policy if exists docs_read on public.docs;
create policy docs_read on public.docs for select using (true);

drop policy if exists docs_insert on public.docs;
create policy docs_insert on public.docs for insert to authenticated with check (
  case when collection = 'site' then private.is_admin()
       else private.is_admin() or (private.is_member() and author_id = auth.uid()) end
);

drop policy if exists docs_update on public.docs;
create policy docs_update on public.docs for update to authenticated
using (
  case when collection = 'site' then private.is_admin()
       else private.is_admin() or (private.is_member() and author_id = auth.uid()) end
)
with check (
  case when collection = 'site' then private.is_admin()
       else private.is_admin() or (private.is_member() and author_id = auth.uid()) end
);

drop policy if exists docs_delete on public.docs;
create policy docs_delete on public.docs for delete to authenticated using (
  private.is_admin() or (collection <> 'site' and private.is_member() and author_id = auth.uid())
);

drop policy if exists membros_read on public.membros;
create policy membros_read on public.membros for select to authenticated
using (email = lower(coalesce(auth.jwt()->>'email','')) or private.is_admin());

drop policy if exists membros_insert on public.membros;
create policy membros_insert on public.membros for insert to authenticated
with check (private.is_admin() and role = 'membro');

drop policy if exists membros_delete on public.membros;
create policy membros_delete on public.membros for delete to authenticated
using (private.is_admin() and role = 'membro');

-- atualização ao vivo
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

-- fotos e vídeos (público pra ler, só membros sobem na própria pasta)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('midia', 'midia', true, 20971520,
        array['image/png','image/jpeg','image/gif','image/webp','video/mp4','video/webm'])
on conflict (id) do nothing;

drop policy if exists midia_upload on storage.objects;
create policy midia_upload on storage.objects for insert to authenticated
with check (bucket_id = 'midia' and private.is_member() and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists midia_delete on storage.objects;
create policy midia_delete on storage.objects for delete to authenticated
using (bucket_id = 'midia' and (owner_id = auth.uid()::text or private.is_admin()));
