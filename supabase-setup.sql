-- ROBERT HAUS · configuração do banco e armazenamento
-- Execute todo este arquivo no Supabase > SQL Editor.

begin;

create table if not exists public.rh_user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.rh_user_data enable row level security;

revoke all on table public.rh_user_data from anon;
grant select, insert, update, delete on table public.rh_user_data to authenticated;

drop policy if exists "Usuário lê os próprios dados" on public.rh_user_data;
create policy "Usuário lê os próprios dados"
on public.rh_user_data
for select
to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "Usuário cria os próprios dados" on public.rh_user_data;
create policy "Usuário cria os próprios dados"
on public.rh_user_data
for insert
to authenticated
with check ((select auth.uid()) = user_id);

drop policy if exists "Usuário atualiza os próprios dados" on public.rh_user_data;
create policy "Usuário atualiza os próprios dados"
on public.rh_user_data
for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "Usuário apaga os próprios dados" on public.rh_user_data;
create policy "Usuário apaga os próprios dados"
on public.rh_user_data
for delete
to authenticated
using ((select auth.uid()) = user_id);

-- Habilita atualizações em tempo real entre dispositivos.
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'rh_user_data'
  ) then
    alter publication supabase_realtime add table public.rh_user_data;
  end if;
end $$;

-- Bucket privado para anexos de projetos (25 MB por arquivo).
insert into storage.buckets (id, name, public, file_size_limit)
values ('project-files', 'project-files', false, 26214400)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit;

-- Cada usuário só acessa objetos cujo primeiro diretório é o próprio UUID.
drop policy if exists "Usuário lê os próprios arquivos" on storage.objects;
create policy "Usuário lê os próprios arquivos"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'project-files'
  and (storage.foldername(name))[1] = (select auth.jwt()->>'sub')
);

drop policy if exists "Usuário envia os próprios arquivos" on storage.objects;
create policy "Usuário envia os próprios arquivos"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'project-files'
  and (storage.foldername(name))[1] = (select auth.jwt()->>'sub')
);

drop policy if exists "Usuário atualiza os próprios arquivos" on storage.objects;
create policy "Usuário atualiza os próprios arquivos"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'project-files'
  and (storage.foldername(name))[1] = (select auth.jwt()->>'sub')
)
with check (
  bucket_id = 'project-files'
  and (storage.foldername(name))[1] = (select auth.jwt()->>'sub')
);

drop policy if exists "Usuário remove os próprios arquivos" on storage.objects;
create policy "Usuário remove os próprios arquivos"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'project-files'
  and (storage.foldername(name))[1] = (select auth.jwt()->>'sub')
);

commit;
