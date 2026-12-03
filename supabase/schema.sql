-- Portal financeiro: estrutura do banco no Supabase.
-- Cole tudo no SQL Editor do seu projeto e clique em Run. Pode rodar de novo sem problema.
-- Cada linha pertence a um usuário (user_id). As regras (RLS) deixam cada pessoa ler e
-- alterar só o que é dela, e quem não entrou com login não vê nada.

-- 1. Documentos: as contas (col = 'contas') e os lançamentos das faturas (col = 'itens').
create table if not exists public.docs (
  user_id    uuid        not null default auth.uid() references auth.users (id) on delete cascade,
  col        text        not null check (col in ('contas', 'itens')),
  id         text        not null check (char_length(id) between 1 and 200),
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, col, id)
);

alter table public.docs enable row level security;

revoke all on public.docs from anon;
grant select, insert, update, delete on public.docs to authenticated;

drop policy if exists docs_select on public.docs;
drop policy if exists docs_insert on public.docs;
drop policy if exists docs_update on public.docs;
drop policy if exists docs_delete on public.docs;

create policy docs_select on public.docs for select to authenticated
  using (user_id = (select auth.uid()));
create policy docs_insert on public.docs for insert to authenticated
  with check (user_id = (select auth.uid()));
create policy docs_update on public.docs for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy docs_delete on public.docs for delete to authenticated
  using (user_id = (select auth.uid()));

-- Atualiza a data de alteração a cada mudança.
create or replace function public.docs_touch() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists docs_touch on public.docs;
create trigger docs_touch before update on public.docs
  for each row execute function public.docs_touch();

-- Junta campos novos num documento (ex.: marcar uma conta como paga) sem reescrever o resto.
create or replace function public.doc_merge(p_col text, p_id text, p_patch jsonb) returns jsonb
language sql security invoker set search_path = '' as $$
  update public.docs
     set data = data || p_patch
   where user_id = (select auth.uid()) and col = p_col and id = p_id
  returning data;
$$;

revoke execute on function public.doc_merge(text, text, jsonb) from public, anon;
grant execute on function public.doc_merge(text, text, jsonb) to authenticated;

-- 2. Arquivos (boletos e comprovantes): pasta privada, separada por usuário.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('anexos', 'anexos', false, 15728640,
        array['application/pdf', 'image/png', 'image/jpeg', 'image/webp', 'image/heic', 'image/heif'])
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists anexos_select on storage.objects;
drop policy if exists anexos_insert on storage.objects;
drop policy if exists anexos_update on storage.objects;
drop policy if exists anexos_delete on storage.objects;

create policy anexos_select on storage.objects for select to authenticated
  using (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy anexos_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy anexos_update on storage.objects for update to authenticated
  using (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy anexos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'anexos' and (storage.foldername(name))[1] = (select auth.uid())::text);
