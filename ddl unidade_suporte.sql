/* =====================================================================
   PROJETO INTEGRADOR A3 - BANCO DE DADOS (Trilha Oracle Academy)
   Cenário: SAMU - Central de Regulação Médica de Urgências
   Arquivo: 01_ddl.sql (Data Definition Language - Estrutura do Banco)
   SGBD alvo: MariaDB 10.5+ ou MySQL 8.0.16+
   Integrantes: Alana Clei Sena Souza, Dalila Soares da Silva,
                Jéssica Santos Silva, Natasha Souza da Silva
   ===================================================================== */

-- 1. Criação do banco de dados com suporte completo a acentuação (utf8mb4)
DROP DATABASE IF EXISTS samu_a3;
CREATE DATABASE samu_a3
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE samu_a3;
SET NAMES utf8mb4;

-- 2. Remoção prévia das tabelas (das tabelas filhas para as tabelas pais)
DROP TABLE IF EXISTS despacho_historico;
DROP TABLE IF EXISTS despacho;
DROP TABLE IF EXISTS prontuario;
DROP TABLE IF EXISTS ocorrencia;
DROP TABLE IF EXISTS viatura;
DROP TABLE IF EXISTS operador_central;
DROP TABLE IF EXISTS medico_regulador;
DROP TABLE IF EXISTS paciente;

-- =====================================================================
-- 3. CRIAÇÃO DAS TABELAS (das tabelas pais para as tabelas filhas)
-- =====================================================================

-- PACIENTE: vítima atendida (idade pode ser NULL se não identificada)
CREATE TABLE paciente (
  id_paciente INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome        VARCHAR(100) NOT NULL,
  sexo        CHAR(1)      NOT NULL,
  idade       TINYINT UNSIGNED NULL,
  CONSTRAINT pk_paciente       PRIMARY KEY (id_paciente),
  CONSTRAINT ck_paciente_sexo  CHECK (sexo IN ('M', 'F', 'O', 'N')),
  CONSTRAINT ck_paciente_idade CHECK (idade IS NULL OR idade BETWEEN 0 AND 130)
) ENGINE=InnoDB;

-- MEDICO_REGULADOR: profissional que faz o questionário clínico e classifica o risco
CREATE TABLE medico_regulador (
  id_medico INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome      VARCHAR(100) NOT NULL,
  crm       VARCHAR(20)  NOT NULL,
  status    VARCHAR(15)  NOT NULL DEFAULT 'ATIVO',
  CONSTRAINT pk_medico        PRIMARY KEY (id_medico),
  CONSTRAINT uq_medico_crm    UNIQUE (crm),
  CONSTRAINT ck_medico_status CHECK (status IN ('ATIVO', 'EM_PLANTAO', 'INATIVO'))
) ENGINE=InnoDB;

-- OPERADOR_CENTRAL: TARM (recebe chamado), Rádio Operador (despacha) ou Supervisor
CREATE TABLE operador_central (
  id_operador INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome        VARCHAR(100) NOT NULL,
  status      VARCHAR(10)  NOT NULL DEFAULT 'ATIVO',
  funcao      VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_operador        PRIMARY KEY (id_operador),
  CONSTRAINT ck_operador_status CHECK (status IN ('ATIVO', 'INATIVO')),
  CONSTRAINT ck_operador_funcao CHECK (funcao IN ('TARM', 'RADIO_OPERADOR', 'SUPERVISOR'))
) ENGINE=InnoDB;

-- VIATURA: recursos móveis disponíveis na central
-- UBS = Unidade de Suporte Básico | USA = Unidade de Suporte Avançado
CREATE TABLE viatura (
  id_viatura    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  identificacao VARCHAR(20)  NOT NULL,
  tipo          VARCHAR(15)  NOT NULL,
  status        VARCHAR(15)  NOT NULL DEFAULT 'DISPONIVEL',
  CONSTRAINT pk_viatura               PRIMARY KEY (id_viatura),
  CONSTRAINT uq_viatura_identificacao UNIQUE (identificacao),
  CONSTRAINT ck_viatura_tipo          CHECK (tipo IN ('UBS', 'USA', 'MOTOLANCIA', 'AEROMEDICO')),
  CONSTRAINT ck_viatura_status        CHECK (status IN ('DISPONIVEL', 'EM_ATENDIMENTO', 'MANUTENCAO'))
) ENGINE=InnoDB;

-- OCORRENCIA: chamado registrado pelo operador na Central de Regulação
CREATE TABLE ocorrencia (
  id_ocorrencia        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  data_hora_ocorrencia DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  solicitante          VARCHAR(100) NOT NULL,
  telefone             VARCHAR(20)  NOT NULL,
  logradouro           VARCHAR(150) NOT NULL,
  bairro               VARCHAR(80)  NOT NULL,
  cidade               VARCHAR(80)  NOT NULL,
  ponto_ref            VARCHAR(150) NULL,
  motivo_ocorrencia    VARCHAR(255) NOT NULL,
  estado_aparente      VARCHAR(150) NULL,
  status_ocorrencia    VARCHAR(15)  NOT NULL DEFAULT 'ABERTA',
  id_operador          INT UNSIGNED NOT NULL,
  CONSTRAINT pk_ocorrencia       PRIMARY KEY (id_ocorrencia),
  CONSTRAINT ck_ocorrencia_status
    CHECK (status_ocorrencia IN ('ABERTA', 'EM_ATENDIMENTO', 'FINALIZADA', 'CANCELADA')),
  CONSTRAINT fk_ocorrencia_operador FOREIGN KEY (id_operador)
    REFERENCES operador_central (id_operador)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- PRONTUARIO: avaliação clínica que liga Médico Regulador + Paciente + Ocorrência
-- Classificação de risco em 4 níveis: VERMELHO (1), AMARELO (2), VERDE (3), AZUL (4)
CREATE TABLE prontuario (
  id_prontuario       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_medico           INT UNSIGNED NOT NULL,
  id_paciente         INT UNSIGNED NOT NULL,
  id_ocorrencia       INT UNSIGNED NOT NULL,
  classificacao_risco VARCHAR(10)  NOT NULL,
  avaliacao_medica    TEXT         NULL,
  conduta             TEXT         NULL,
  avaliacao_clinica   TEXT         NULL,
  desfecho            VARCHAR(20)  NULL,
  unidade_destino     VARCHAR(100) NULL,
  CONSTRAINT pk_prontuario        PRIMARY KEY (id_prontuario),
  CONSTRAINT uq_prontuario_oc_pac UNIQUE (id_ocorrencia, id_paciente),
  CONSTRAINT ck_prontuario_risco
    CHECK (classificacao_risco IN ('VERMELHO', 'AMARELO', 'VERDE', 'AZUL')),
  CONSTRAINT ck_prontuario_desfecho
    CHECK (desfecho IS NULL OR desfecho IN ('REMOCAO', 'TRATADO_NO_LOCAL', 'OBITO', 'RECUSA_REMOCAO', 'ORIENTACAO')),
  CONSTRAINT fk_prontuario_medico FOREIGN KEY (id_medico)
    REFERENCES medico_regulador (id_medico) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_prontuario_paciente FOREIGN KEY (id_paciente)
    REFERENCES paciente (id_paciente) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_prontuario_ocorrencia FOREIGN KEY (id_ocorrencia)
    REFERENCES ocorrencia (id_ocorrencia) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- DESPACHO: acionamento de uma viatura pelo Rádio Operador para uma ocorrência
CREATE TABLE despacho (
  id_despacho   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_ocorrencia INT UNSIGNED NOT NULL,
  id_viatura    INT UNSIGNED NOT NULL,
  id_operador   INT UNSIGNED NOT NULL,
  status_atual  VARCHAR(25)  NOT NULL DEFAULT 'ACIONADA',
  CONSTRAINT pk_despacho            PRIMARY KEY (id_despacho),
  CONSTRAINT uq_despacho_oc_viatura UNIQUE (id_ocorrencia, id_viatura),
  CONSTRAINT ck_despacho_status     CHECK (status_atual IN (
    'ACIONADA',
    'SAIDA_BASE',
    'CHEGADA_LOCAL',
    'DESLOCAMENTO_HOSPITAL',
    'CHEGADA_HOSPITAL',
    'LIBERADA',
    'CANCELADA'
  )),
  CONSTRAINT fk_despacho_ocorrencia FOREIGN KEY (id_ocorrencia)
    REFERENCES ocorrencia (id_ocorrencia) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_despacho_viatura FOREIGN KEY (id_viatura)
    REFERENCES viatura (id_viatura) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_despacho_operador FOREIGN KEY (id_operador)
    REFERENCES operador_central (id_operador) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- DESPACHO_HISTORICO: linha do tempo de cada etapa do deslocamento da viatura
-- ON DELETE CASCADE garante que, ao excluir um despacho, seu histórico seja removido junto
CREATE TABLE despacho_historico (
  id_historico   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_despacho    INT UNSIGNED NOT NULL,
  etapa_despacho VARCHAR(25)  NOT NULL,
  data_hora      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_historico                PRIMARY KEY (id_historico),
  CONSTRAINT uq_historico_despacho_etapa UNIQUE (id_despacho, etapa_despacho),
  CONSTRAINT ck_historico_etapa          CHECK (etapa_despacho IN (
    'ACIONADA',
    'SAIDA_BASE',
    'CHEGADA_LOCAL',
    'DESLOCAMENTO_HOSPITAL',
    'CHEGADA_HOSPITAL',
    'LIBERADA',
    'CANCELADA'
  )),
  CONSTRAINT fk_historico_despacho FOREIGN KEY (id_despacho)
    REFERENCES despacho (id_despacho) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
-- 4. ALTER TABLE: ÍNDICES DE BUSCA E RESTRIÇÃO COMPLEMENTAR
-- =====================================================================

ALTER TABLE ocorrencia
  ADD INDEX idx_ocorrencia_data   (data_hora_ocorrencia),
  ADD INDEX idx_ocorrencia_local  (cidade, bairro),
  ADD INDEX idx_ocorrencia_status (status_ocorrencia);

ALTER TABLE prontuario
  ADD INDEX idx_prontuario_risco (classificacao_risco);

ALTER TABLE despacho_historico
  ADD INDEX idx_historico_data (data_hora);

ALTER TABLE paciente
  ADD INDEX idx_paciente_nome (nome);

-- Regra extra aplicada via ALTER TABLE para evitar nomes inválidos
ALTER TABLE operador_central
  ADD CONSTRAINT ck_operador_nome CHECK (CHAR_LENGTH(nome) >= 3);