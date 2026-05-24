-- Rebuild v2 (MVP)
-- Não destrutivo em relação ao legado: cria schema/app isolado para nova versão.

begin;

create schema if not exists app_v2;

-- =========================
-- Cadastros básicos
-- =========================
create table if not exists app_v2.clientes (
  id bigserial primary key,
  nome text not null,
  telefone text,
  ativo boolean not null default true,
  criado_em timestamptz not null default now()
);

create table if not exists app_v2.profissionais (
  id bigserial primary key,
  nome text not null,
  tipo text not null check (tipo in ('PINTOR','AJUDANTE','TERCEIRO')),
  telefone text,
  diaria_base numeric(12,2) not null default 0,
  ativo boolean not null default true,
  criado_em timestamptz not null default now()
);

create table if not exists app_v2.servicos_catalogo (
  id bigserial primary key,
  nome text not null unique,
  unidade text not null default 'UN' check (unidade in ('UN','M2','ML','H','DIA')),
  ativo boolean not null default true,
  criado_em timestamptz not null default now()
);

-- =========================
-- Orçamentos (independente de obra)
-- =========================
create table if not exists app_v2.orcamentos (
  id bigserial primary key,
  codigo text not null unique,
  cliente_id bigint not null references app_v2.clientes(id) on update cascade on delete restrict,
  versao integer not null default 1,
  status text not null default 'RASCUNHO' check (status in ('RASCUNHO','EMITIDO','APROVADO','CANCELADO')),
  valor_total numeric(12,2) not null default 0,
  aprovado_em timestamptz,
  cancelado_em timestamptz,
  motivo_cancelamento text,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create table if not exists app_v2.orcamento_itens (
  id bigserial primary key,
  orcamento_id bigint not null references app_v2.orcamentos(id) on update cascade on delete cascade,
  servico_id bigint not null references app_v2.servicos_catalogo(id) on update cascade on delete restrict,
  descricao text,
  quantidade numeric(12,2) not null default 1 check (quantidade > 0),
  valor_unit numeric(12,2) not null default 0 check (valor_unit >= 0),
  valor_total numeric(12,2) generated always as (round(quantidade * valor_unit, 2)) stored
);

-- =========================
-- Obras (vinculadas a orçamento APROVADO)
-- =========================
create table if not exists app_v2.obras (
  id bigserial primary key,
  cliente_id bigint not null references app_v2.clientes(id) on update cascade on delete restrict,
  titulo text not null,
  orcamento_id bigint references app_v2.orcamentos(id) on update cascade on delete restrict,
  status text not null default 'AGUARDANDO' check (status in ('AGUARDANDO','INICIADA','PAUSADA','CONCLUIDA','CANCELADA')),
  ativo boolean not null default true,
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

-- =========================
-- Financeiro
-- =========================
create table if not exists app_v2.alocacoes (
  id bigserial primary key,
  obra_id bigint not null references app_v2.obras(id) on update cascade on delete cascade,
  profissional_id bigint not null references app_v2.profissionais(id) on update cascade on delete restrict,
  data date not null,
  qtd_dias numeric(6,2) not null default 1 check (qtd_dias > 0),
  valor_diaria numeric(12,2) not null default 0,
  valor_total numeric(12,2) generated always as (round(qtd_dias * valor_diaria, 2)) stored,
  criado_em timestamptz not null default now()
);

create table if not exists app_v2.custos_extras (
  id bigserial primary key,
  obra_id bigint not null references app_v2.obras(id) on update cascade on delete cascade,
  categoria text not null,
  descricao text,
  valor numeric(12,2) not null check (valor >= 0),
  data_lancamento date not null default current_date,
  criado_em timestamptz not null default now()
);

create table if not exists app_v2.receitas (
  id bigserial primary key,
  obra_id bigint not null references app_v2.obras(id) on update cascade on delete cascade,
  descricao text,
  valor numeric(12,2) not null check (valor >= 0),
  status text not null default 'PREVISTO' check (status in ('PREVISTO','RECEBIDO','CANCELADO')),
  data_prevista date,
  data_recebimento date,
  criado_em timestamptz not null default now()
);

-- =========================
-- Auditoria
-- =========================
create table if not exists app_v2.auditoria (
  id bigserial primary key,
  usuario text,
  entidade text not null,
  entidade_id text,
  acao text not null,
  antes_json jsonb,
  depois_json jsonb,
  criado_em timestamptz not null default now()
);

-- =========================
-- Funções MVP
-- =========================
create or replace function app_v2.fn_orcamento_recalcular_total(p_orcamento_id bigint)
returns void
language sql
as $$
  update app_v2.orcamentos o
  set valor_total = coalesce((
        select sum(i.valor_total) from app_v2.orcamento_itens i where i.orcamento_id = o.id
      ), 0),
      atualizado_em = now()
  where o.id = p_orcamento_id;
$$;

create or replace function app_v2.fn_orcamento_aprovar(p_orcamento_id bigint)
returns void
language plpgsql
as $$
begin
  update app_v2.orcamentos
  set status = 'APROVADO', aprovado_em = now(), atualizado_em = now()
  where id = p_orcamento_id and status in ('RASCUNHO','EMITIDO');

  if not found then
    raise exception 'Orçamento não pode ser aprovado no status atual.';
  end if;
end;
$$;

create or replace function app_v2.fn_obra_vincular_orcamento(p_obra_id bigint, p_orcamento_id bigint)
returns void
language plpgsql
as $$
declare
  v_status text;
begin
  select status into v_status from app_v2.orcamentos where id = p_orcamento_id;

  if v_status is distinct from 'APROVADO' then
    raise exception 'Somente orçamento APROVADO pode ser vinculado à obra.';
  end if;

  update app_v2.obras
     set orcamento_id = p_orcamento_id,
         atualizado_em = now()
   where id = p_obra_id;
end;
$$;

commit;
