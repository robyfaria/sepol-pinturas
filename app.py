import streamlit as st

from utils.auth import require_login, logout_button
from utils.db import table_select

st.set_page_config(page_title="SEPOL - Pinturas", layout="wide")

LOGO_PATH = "assets/logo.png"

c1, c2 = st.columns([6, 1])
with c1:
    st.title("SEPOL - Pinturas")
with c2:
    try:
        st.image(LOGO_PATH, width=90)
    except Exception:
        pass

require_login(logo_path=LOGO_PATH)

perfil = st.session_state.get("perfil", "OPERACAO")

MENU_ADMIN = ["INICIO", "ORCAMENTOS", "OBRAS", "CLIENTES", "PESSOAS", "AGENDA", "FINANCEIRO", "CONFIGURACOES"]
MENU_OPER = ["ORCAMENTOS", "OBRAS", "CLIENTES", "PESSOAS", "AGENDA"]

MENU_LABELS = {
    "INICIO": "Início",
    "ORCAMENTOS": "📋 Orçamentos",
    "OBRAS": "🏠 Obras",
    "CLIENTES": "👥 Clientes",
    "PESSOAS": "👷 Pessoas",
    "AGENDA": "📅 Agenda",
    "FINANCEIRO": "💰 Financeiro",
    "CONFIGURACOES": "⚙️ Configurações",
}

allowed = MENU_ADMIN if perfil == "ADMIN" else MENU_OPER

if "menu" not in st.session_state or st.session_state["menu"] not in allowed:
    st.session_state["menu"] = allowed[0]

with st.sidebar:
    st.header("Menu")
    option_labels = [MENU_LABELS[item] for item in allowed]
    current_index = allowed.index(st.session_state["menu"])
    selected_label = st.selectbox("Tela", option_labels, index=current_index)
    selected_menu = next(key for key, value in MENU_LABELS.items() if value == selected_label)
    st.session_state["menu"] = selected_menu
    st.divider()
    logout_button()

menu = st.session_state["menu"]

if menu == "INICIO":
    st.subheader("🎨 Bem-vindo, admin!")
    st.markdown("## 📊 Painel Rápido")

    totalizadores = [
        ("📋 Orçamentos Pendentes", "5"),
        ("🏗️ Obras Ativas", "5"),
        ("👷 Profissionais Ativos", "10"),
        ("👥 Clientes Ativos", "4"),
        ("💰 Recebimentos do Mês", "R$ 0.00"),
        ("📤 Pagamentos do Mês", "R$ 0.00"),
        ("📈 Resultado do Mês", "R$ 0.00"),
        ("🧱 Fases Não Concluídas", "9"),
    ]

    cols = st.columns(4)
    for i, (titulo, valor) in enumerate(totalizadores):
        with cols[i % 4]:
            st.metric(titulo, valor)

    st.divider()
    st.markdown("## ⚡ Ações Rápidas")
    ac1, ac2, ac3 = st.columns(3)
    ac1.button("➕ Novo Orçamento", use_container_width=True)
    ac2.button("📅 Ver Agenda de Hoje", use_container_width=True)
    ac3.button("👥 Gerenciar Clientes", use_container_width=True)

if menu == "ORCAMENTOS":
    st.subheader("📋 Orçamentos")
    st.info("Stub mínimo. Aqui você pluga sua tela de Orçamentos.")

if menu == "OBRAS":
    st.subheader("🏗️ Obras")
    st.info("Stub mínimo. Aqui você pluga sua tela de Obras/Fases/Serviços.")

if menu == "CLIENTES":
    st.subheader("👥 Clientes")
    try:
        clientes = table_select(
            "clientes",
            columns="id,nome,telefone,ativo,criado_em",
            order=("id", True),
            limit=200,
        )
        st.dataframe(clientes, use_container_width=True, hide_index=True)
    except Exception as e:
        st.error("Falha ao listar clientes (RLS/DB).")
        st.exception(e)

if menu == "PESSOAS":
    st.subheader("👷 Pessoas")
    try:
        pessoas = table_select(
            "pessoas",
            columns="id,nome,tipo,telefone,ativo,criado_em",
            order=("id", True),
            limit=200,
        )
        st.dataframe(pessoas, use_container_width=True, hide_index=True)
    except Exception as e:
        st.error("Falha ao listar profissionais (RLS/DB).")
        st.exception(e)

if menu == "AGENDA":
    st.subheader("📅 Agenda")
    st.info("Stub mínimo. Aqui você pluga sua tela de Agenda.")

if menu == "FINANCEIRO":
    st.subheader("💰 Financeiro (ADMIN)")
    st.info("Stub mínimo. Aqui você pluga Pagamentos/Recebimentos.")

if menu == "CONFIGURACOES":
    st.subheader("⚙️ Configurações (ADMIN)")
    st.info("Stub mínimo. Aqui você pluga gestão de usuários + auditoria.")
