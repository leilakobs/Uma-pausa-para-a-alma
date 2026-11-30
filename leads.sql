-- ============================================================
-- Tabela `leads` — captura de leads dos Adventos
-- Projeto Supabase: uma-pausa-para-a-alma (a criar)
-- Conta: leilakobs@gmail.com
-- Rodar em: Supabase Dashboard → SQL Editor → New query
-- ============================================================

create table if not exists public.leads (
  id bigint generated always as identity primary key,
  nome text not null,
  whatsapp text not null,          -- só dígitos, ex.: 46999880922
  pedido_oracao text,              -- opcional: nome de alguém para oração
  origem text not null default 'pagina-advento',
  created_at timestamptz not null default now()
);

-- Índices úteis para consulta/exportação
create index if not exists leads_created_at_idx
  on public.leads (created_at desc);

-- Segurança: só inserção pública; leitura só pelo painel do Supabase
-- (usuário autenticado = a Leila no Dashboard). Sem política de SELECT
-- para o papel `anon`, então ninguém consegue listar os leads pela web.
alter table public.leads enable row level security;

drop policy if exists "Insercao publica de leads" on public.leads;
create policy "Insercao publica de leads"
  on public.leads
  for insert
  to anon
  with check (true);

-- Comentários de documentação
comment on table public.leads is 'Leads da página de captura dos Adventos (A Caminho de Belém + Advento em Família). Origem pagina-advento.';
comment on column public.leads.whatsapp is 'Telefone/WhatsApp com DDD, só dígitos.';
comment on column public.leads.pedido_oracao is 'Nome de alguém para colocar em oração (opcional).';
