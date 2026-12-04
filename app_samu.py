# -*- coding: utf-8 -*-
"""
=====================================================================
PROJETO INTEGRADOR A3 - BANCO DE DADOS (Trilha Oracle Academy)
Cenário: SAMU - Central de Regulação Médica de Urgências
Arquivo: app_samu.py  (Aplicação CRUD em Python + Streamlit)

Como executar:
    pip install -r requirements.txt
    streamlit run app_samu.py

Funcionalidades (conforme Edital A3, item 2.4):
    - READ   : consulta/filtro de ocorrências, prontuários, médicos e viaturas
    - CREATE : cadastro de pacientes e registro de ocorrências (chamados)
    - DELETE : cancelamento lógico (UPDATE) e exclusão física (DELETE)

Toda operação mostra o comando SQL executado (painel expansível),
demonstrando a interação direta entre a aplicação e o SGBD.
=====================================================================
"""

import os

import mysql.connector                 # driver oficial MySQL/MariaDB
from mysql.connector import Error      # classe base dos erros do driver
import pandas as pd
import streamlit as st

# ---------------------------------------------------------------------
# Configuração da página
# ---------------------------------------------------------------------
st.set_page_config(page_title="SAMU - Central de Regulação", page_icon="🚑", layout="wide")


# =====================================================================
# 1. CAMADA DE ACESSO AO BANCO (todas as funções que falam com o SGBD)
# =====================================================================

def obter_conexao():
    """Abre uma conexão usando os dados preenchidos na barra lateral."""
    cfg = st.session_state["cfg"]
    return mysql.connector.connect(
        host=cfg["host"],
        port=int(cfg["porta"]),
        user=cfg["usuario"],
        password=cfg["senha"],
        database=cfg["banco"],
        charset="utf8mb4",          # mesmo charset do DDL (acentuação correta)
        connection_timeout=5,       # evita travar a tela se a VM estiver desligada
    )


def mostrar_sql(sql, params=None):
    """Painel expansível exibindo o comando SQL e os parâmetros usados."""
    with st.expander("Ver comando SQL executado"):
        st.code(sql.strip(), language="sql")
        if params:
            st.caption(f"Parâmetros (%s, na ordem): {params}")


def consultar(sql, params=None):
    """Executa um SELECT e devolve um DataFrame (READ)."""
    conn = obter_conexao()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, params or ())
        linhas = cur.fetchall()
        return pd.DataFrame(linhas)
    finally:
        conn.close()


def executar(sql, params=None):
    """
    Executa INSERT / UPDATE / DELETE dentro de uma transação.
    Faz COMMIT se tudo der certo e ROLLBACK se ocorrer qualquer erro.
    Retorna (linhas_afetadas, ultimo_id_inserido).
    """
    conn = obter_conexao()
    try:
        cur = conn.cursor()
        cur.execute(sql, params or ())
        conn.commit()
        return cur.rowcount, cur.lastrowid
    except Error:
        conn.rollback()
        raise
    finally:
        conn.close()


def tratar_erro(e):
    """Traduz erros do MariaDB/MySQL em mensagens claras para o usuário."""
    if e.errno == 1451:   # FK com ON DELETE RESTRICT
        st.error("Não foi possível excluir: a ocorrência possui prontuários ou "
                 "despachos vinculados (regra RN-06 - ON DELETE RESTRICT). "
                 "Use o cancelamento lógico.")
    elif e.errno == 3819 or e.errno == 4025:   # violação de CHECK (MySQL / MariaDB)
        st.error(f"Valor recusado por uma restrição CHECK do banco: {e.msg}")
    elif e.errno == 1062:  # UNIQUE
        st.error(f"Registro duplicado (restrição UNIQUE): {e.msg}")
    else:
        st.error(f"Erro do banco de dados [{e.errno}]: {e.msg}")


# =====================================================================
# 2. BARRA LATERAL - dados de conexão com o MariaDB da VM
# =====================================================================

st.sidebar.header("Conexão com o banco")
st.sidebar.caption("Host/porta da VM (NAT: 127.0.0.1 e a porta encaminhada).")

host = st.sidebar.text_input("Host", os.getenv("DB_HOST", "127.0.0.1"))
porta = st.sidebar.text_input("Porta", os.getenv("DB_PORT", "3306"))
usuario = st.sidebar.text_input("Usuário", os.getenv("DB_USER", "samu_app"))
senha = st.sidebar.text_input("Senha", os.getenv("DB_PASS", ""), type="password")
banco = st.sidebar.text_input("Banco", os.getenv("DB_NAME", "samu_a3"))

st.session_state["cfg"] = {"host": host, "porta": porta, "usuario": usuario,
                           "senha": senha, "banco": banco}

if st.sidebar.button("Testar Conexão"):
    try:
        conn = obter_conexao()
        conn.close()
        st.sidebar.success("Conectado com sucesso!")
    except Error as e:
        st.sidebar.error(f"Falha na conexão: {e}")

# =====================================================================
# 3. INTERFACE PRINCIPAL
# =====================================================================

st.title("🚑 SAMU - Central de Regulação de Urgências")

aba_consulta, aba_paciente, aba_ocorrencia, aba_excluir = st.tabs(
    ["Consultas", "Novo Paciente", "Nova Ocorrência", "Cancelar / Excluir"]
)

# ---------------------------------------------------------------------
# ABA 1 - CONSULTAS (READ)
# ---------------------------------------------------------------------
with aba_consulta:
    st.subheader("Consultas")
    opcao = st.selectbox("O que deseja consultar?",
                         ["Ocorrências", "Prontuários", "Médicos reguladores", "Viaturas"])

    try:
        if opcao == "Ocorrências":
            status = st.selectbox("Filtrar por status",
                                  ["TODOS", "ABERTA", "EM_ATENDIMENTO", "FINALIZADA", "CANCELADA"])
            sql = """
                SELECT id_ocorrencia, data_hora_ocorrencia, solicitante, bairro, cidade,
                       motivo_ocorrencia, status_ocorrencia
                  FROM ocorrencia
            """
            params = []
            if status != "TODOS":
                sql += " WHERE status_ocorrencia = %s"
                params.append(status)
            sql += " ORDER BY data_hora_ocorrencia DESC"

        elif opcao == "Prontuários":
            risco = st.selectbox("Filtrar por classificação de risco",
                                 ["TODAS", "VERMELHO", "AMARELO", "VERDE", "AZUL"])
            # INNER JOIN em 4 tabelas: prontuario + paciente + medico_regulador + ocorrencia
            sql = """
                SELECT pr.id_prontuario, o.id_ocorrencia, o.data_hora_ocorrencia,
                       pa.nome AS paciente, pa.idade,
                       m.nome  AS medico_regulador,
                       pr.classificacao_risco, pr.desfecho, pr.unidade_destino
                  FROM prontuario pr
                 INNER JOIN paciente         pa ON pa.id_paciente  = pr.id_paciente
                 INNER JOIN medico_regulador m  ON m.id_medico     = pr.id_medico
                 INNER JOIN ocorrencia       o  ON o.id_ocorrencia = pr.id_ocorrencia
            """
            params = []
            if risco != "TODAS":
                sql += " WHERE pr.classificacao_risco = %s"
                params.append(risco)
            sql += " ORDER BY o.data_hora_ocorrencia DESC"

        elif opcao == "Médicos reguladores":
            sql = "SELECT id_medico, nome, crm, status FROM medico_regulador ORDER BY nome"
            params = []

        else:  # Viaturas
            sql = "SELECT id_viatura, identificacao, tipo, status FROM viatura ORDER BY identificacao"
            params = []

        df = consultar(sql, params)
        st.caption(f"{len(df)} registro(s) encontrado(s)")
        st.dataframe(df, width="stretch", hide_index=True)
        mostrar_sql(sql, params)

    except Error as e:
        tratar_erro(e)

# ---------------------------------------------------------------------
# ABA 2 - NOVO PACIENTE (CREATE)
# ---------------------------------------------------------------------
with aba_paciente:
    st.subheader("Cadastrar paciente")

    with st.form("form_paciente", clear_on_submit=True):
        nome_pac = st.text_input("Nome (use 'Não identificado' se necessário)")
        sexo = st.selectbox("Sexo", ["M", "F", "O", "N"],
                            help="M=Masculino, F=Feminino, O=Outro, N=Não informado")
        idade_desc = st.checkbox("Idade desconhecida (gravar como NULL)")
        idade = st.number_input("Idade aproximada", min_value=0, max_value=130, value=30)
        enviar_pac = st.form_submit_button("Cadastrar paciente")

    if enviar_pac:
        if not nome_pac.strip():
            st.warning("Informe o nome do paciente.")
        else:
            sql = "INSERT INTO paciente (nome, sexo, idade) VALUES (%s, %s, %s)"
            params = (nome_pac.strip(), sexo, None if idade_desc else int(idade))
            try:
                _, novo_id = executar(sql, params)
                st.success(f"Paciente cadastrado com id_paciente = {novo_id}.")
                mostrar_sql(sql, params)
            except Error as e:
                tratar_erro(e)

# ---------------------------------------------------------------------
# ABA 3 - NOVA OCORRÊNCIA (CREATE) - equivale ao "agendamento" do edital
# ---------------------------------------------------------------------
with aba_ocorrencia:
    st.subheader("Registrar ocorrência (chamado)")

    # Operadores ativos que podem registrar chamados (RN-01)
    sql_op = """
        SELECT id_operador, nome, funcao
          FROM operador_central
         WHERE status = 'ATIVO' AND funcao IN ('TARM', 'SUPERVISOR')
         ORDER BY nome
    """
    try:
        ops = consultar(sql_op)
    except Error as e:
        ops = pd.DataFrame()
        tratar_erro(e)

    if ops.empty:
        st.info("Nenhum operador ativo encontrado (ou sem conexão com o banco).")
    else:
        mapa_ops = {f"{r.nome} ({r.funcao})": int(r.id_operador) for r in ops.itertuples()}

        with st.form("form_ocorrencia", clear_on_submit=True):
            col1, col2 = st.columns(2)
            with col1:
                operador = st.selectbox("Operador responsável", list(mapa_ops.keys()))
                solicitante = st.text_input("Solicitante (quem ligou)")
                telefone = st.text_input("Telefone")
                motivo = st.text_input("Motivo da ocorrência")
                estado = st.text_input("Estado aparente (opcional)")
            with col2:
                logradouro = st.text_input("Logradouro")
                bairro_oc = st.text_input("Bairro")
                cidade = st.text_input("Cidade", "Salvador")
                ponto_ref = st.text_input("Ponto de referência (opcional)")
            enviar_oc = st.form_submit_button("Registrar ocorrência")

        if enviar_oc:
            obrigatorios = [solicitante, telefone, logradouro, bairro_oc, cidade, motivo]
            if not all(c.strip() for c in obrigatorios):
                st.warning("Preencha todos os campos obrigatórios.")
            else:
                # data_hora_ocorrencia usa o DEFAULT CURRENT_TIMESTAMP do banco
                sql = """
                    INSERT INTO ocorrencia
                        (solicitante, telefone, logradouro, bairro, cidade, ponto_ref,
                         motivo_ocorrencia, estado_aparente, status_ocorrencia, id_operador)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, 'ABERTA', %s)
                """
                params = (solicitante.strip(), telefone.strip(), logradouro.strip(),
                          bairro_oc.strip(), cidade.strip(), ponto_ref.strip() or None,
                          motivo.strip(), estado.strip() or None, mapa_ops[operador])
                try:
                    _, novo_id = executar(sql, params)
                    st.success(f"Ocorrência registrada com id_ocorrencia = {novo_id} (status ABERTA).")
                    mostrar_sql(sql, params)
                except Error as e:
                    tratar_erro(e)

# ---------------------------------------------------------------------
# ABA 4 - CANCELAR / EXCLUIR (DELETE lógico e físico)
# ---------------------------------------------------------------------
with aba_excluir:
    st.subheader("Cancelar ou excluir ocorrência")

    try:
        df_oc = consultar("""
            SELECT id_ocorrencia, data_hora_ocorrencia, motivo_ocorrencia, status_ocorrencia
              FROM ocorrencia ORDER BY id_ocorrencia DESC
        """)
    except Error as e:
        df_oc = pd.DataFrame()
        tratar_erro(e)

    if df_oc.empty:
        st.info("Nenhuma ocorrência cadastrada (ou sem conexão com o banco).")
    else:
        rotulos = {
            f"#{r.id_ocorrencia} | {r.data_hora_ocorrencia:%d/%m/%Y %H:%M} | "
            f"{r.motivo_ocorrencia} | {r.status_ocorrencia}": int(r.id_ocorrencia)
            for r in df_oc.itertuples()
        }
        escolhida = st.selectbox("Selecione a ocorrência", list(rotulos.keys()))
        id_sel = rotulos[escolhida]

        col_a, col_b = st.columns(2)

        # --- Exclusão LÓGICA: apenas muda o status (preserva o histórico) ---
        with col_a:
            st.markdown("**Cancelamento lógico** (recomendado)")
            if st.button("Cancelar ocorrência"):
                sql = """
                    UPDATE ocorrencia
                       SET status_ocorrencia = 'CANCELADA'
                     WHERE id_ocorrencia = %s
                       AND status_ocorrencia <> 'CANCELADA'
                """
                try:
                    afetadas, _ = executar(sql, (id_sel,))
                    if afetadas:
                        st.success(f"Ocorrência {id_sel} marcada como CANCELADA.")
                    else:
                        st.info("A ocorrência já estava cancelada.")
                    mostrar_sql(sql, (id_sel,))
                except Error as e:
                    tratar_erro(e)

        # --- Exclusão FÍSICA: remove a linha; bloqueada se houver vínculos ---
        with col_b:
            st.markdown("**Exclusão física** (irreversível)")
            confirma = st.checkbox("Confirmo a exclusão definitiva")
            if st.button("Excluir ocorrência", disabled=not confirma):
                sql = "DELETE FROM ocorrencia WHERE id_ocorrencia = %s"
                try:
                    executar(sql, (id_sel,))
                    st.success(f"Ocorrência {id_sel} excluída do banco.")
                    mostrar_sql(sql, (id_sel,))
                except Error as e:
                    tratar_erro(e)
                    mostrar_sql(sql, (id_sel,))
