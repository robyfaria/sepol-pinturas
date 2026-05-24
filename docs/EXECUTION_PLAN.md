# Plano de Execução — Sistema SEPOL (Rebuild v2)

## Objetivo
Reconstruir o sistema com foco em simplicidade, usabilidade 60+ e fluxo principal:
1. gestão de orçamentos
2. gestão de obras a partir de orçamentos aprovados
3. financeiro (custos x receitas x alocação)

## Etapas de execução

### Etapa 1 — Base e arquitetura (em execução)
- Definir estrutura de pastas da v2.
- Definir modelo de dados mínimo (MVP) orientado a orçamento independente.
- Criar primeira migration SQL (`001_init_v2.sql`) sem aplicar destrutivo na base legado.

### Etapa 2 — Autenticação e navegação
- Padronizar autenticação (Supabase).
- Criar menu principal com páginas: Início, Orçamentos, Obras, Financeiro, Cadastros, Config.

### Etapa 3 — Módulo Orçamentos
- CRUD de orçamentos (sem dados de obra).
- Itens de orçamento e cálculo de total.
- Aprovar / Cancelar com auditoria.

### Etapa 4 — Módulo Obras
- Criar obra vinculando orçamento aprovado.
- Permitir consultar orçamento aprovado e vincular à obra.
- Atalho para criar novo orçamento.

### Etapa 5 — Módulo Financeiro
- Alocações de profissionais por obra.
- Custos extras e receitas.
- Resultado por obra (receita - custo).

### Etapa 6 — Ajustes 60+
- Fontes, botões, contraste, mensagens simplificadas.
- Revisão final de usabilidade e checklist de aceite.

## Critérios de sucesso do MVP
- Orçamento não possui vínculo com obra.
- Obra só pode vincular orçamento aprovado.
- Financeiro apresenta custo, receita e saldo por obra.
- Fluxos simples e guiados para usuário não técnico.
