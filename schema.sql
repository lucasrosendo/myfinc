-- Rode uma vez no Supabase: SQL Editor → New query → cole e execute.
-- Uma linha por usuário com todos os dados da página em JSON.
create table public.financas (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  dados jsonb not null,
  atualizado_em timestamptz not null default now()
);

alter table public.financas enable row level security;
revoke all on public.financas from anon;

create policy "ler os próprios dados" on public.financas
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "criar os próprios dados" on public.financas
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "atualizar os próprios dados" on public.financas
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
-- Sem policy de delete: a linha nunca é apagada pela página.
