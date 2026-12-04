/* =====================================================================
   PROJETO INTEGRADOR A3 - BANCO DE DADOS (Trilha Oracle Academy)
   Cenário: SAMU - Central de Regulação Médica de Urgências
   Arquivo: 02_dml.sql (Data Manipulation Language - INSERT, UPDATE, DELETE)
   Pré-requisito: executar 01_ddl.sql antes deste script.
   ===================================================================== */

USE samu_a3;
SET NAMES utf8mb4;

-- =====================================================================
-- 1. INSERT: MASSA DE DADOS FICTÍCIA E CONSISTENTE
-- =====================================================================

INSERT INTO paciente (id_paciente, nome, sexo, idade) VALUES
  (1,  'Maria das Graças Oliveira', 'F', 67),
  (2,  'João Pedro Santos',         'M', 34),
  (3,  'Ana Clara Souza',           'F', 8),
  (4,  'Carlos Eduardo Lima',       'M', 45),
  (5,  'Francisca Almeida',         'F', 72),
  (6,  'Rafael Costa',              'M', 29),
  (7,  'Luiza Fernandes',           'F', 53),
  (8,  'Paciente não identificado', 'N', NULL),
  (9,  'Pedro Henrique Rocha',      'M', 17),
  (10, 'Juliana Martins',           'F', 38),
  (11, 'Antônio Barbosa',           'M', 81),
  (12, 'Beatriz Carvalho',          'F', 25),
  (13, 'Marcos Vinícius Dias',      'M', 41);

INSERT INTO medico_regulador (id_medico, nome, crm, status) VALUES
  (1, 'Dr. Henrique Matos',     'CRM-10234', 'EM_PLANTAO'),
  (2, 'Dra. Patrícia Nogueira', 'CRM-20871', 'EM_PLANTAO'),
  (3, 'Dr. Marcelo Teixeira',   'CRM-31560', 'ATIVO'),
  (4, 'Dra. Renata Figueiredo', 'CRM-42913', 'INATIVO');

INSERT INTO operador_central (id_operador, nome, status, funcao) VALUES
  (1, 'Sandra Pereira', 'ATIVO',   'TARM'),
  (2, 'Bruno Azevedo',  'ATIVO',   'RADIO_OPERADOR'),
  (3, 'Camila Duarte',  'ATIVO',   'TARM'),
  (4, 'Edson Ribeiro',  'ATIVO',   'SUPERVISOR'),
  (5, 'Tatiane Moura',  'INATIVO', 'RADIO_OPERADOR');

INSERT INTO viatura (id_viatura, identificacao, tipo, status) VALUES
  (1, 'UBS-01',  'UBS',        'DISPONIVEL'),
  (2, 'UBS-02',  'UBS',        'EM_ATENDIMENTO'),
  (3, 'USA-01',  'USA',        'EM_ATENDIMENTO'),
  (4, 'USA-02',  'USA',        'MANUTENCAO'),
  (5, 'MOTO-01', 'MOTOLANCIA', 'DISPONIVEL'),
  (6, 'UBS-03',  'UBS',        'DISPONIVEL');

INSERT INTO ocorrencia
  (id_ocorrencia, data_hora_ocorrencia, solicitante, telefone, logradouro, bairro, cidade,
   ponto_ref, motivo_ocorrencia, estado_aparente, status_ocorrencia, id_operador) VALUES
  (1,  '2026-10-05 08:15:00', 'Joana Oliveira', '(71) 99111-2233', 'Rua das Acácias, 120',   'Centro',            'Porto Verde', 'Em frente à padaria Pão Quente',  'Dor torácica intensa',                'Consciente, sudorese fria',        'FINALIZADA',     1),
  (2,  '2026-10-05 14:40:00', 'Marcos Santos',  '(71) 99222-3344', 'Av. Brasil, 450',        'Jardim das Flores', 'Porto Verde', 'Próximo ao ponto de ônibus',      'Acidente de trânsito (moto x carro)', 'Consciente, ferimento na perna',   'FINALIZADA',     2),
  (3,  '2026-10-12 22:05:00', 'Lúcia Almeida',  '(71) 99333-4455', 'Rua do Sol, 33',         'Vila Esperança',    'Vila Serena', 'Casa azul ao lado da escola',     'Crise convulsiva em criança',         'Inconsciente, pós-ictal',          'FINALIZADA',     1),
  (4,  '2026-10-18 03:20:00', 'Carlos Lima',    '(71) 99444-5566', 'Rua dos Ipês, 78',       'Centro',            'Vila Serena', NULL,                              'Dor abdominal forte',                 'Consciente, pálido',               'FINALIZADA',     3),
  (5,  '2026-10-25 11:10:00', 'Fernanda Alves', '(71) 99555-6677', 'Rodovia Estadual, km 12','Zona Rural',        'Monte Alto',  'Posto de combustível Boa Viagem', 'Atropelamento',                       'Inconsciente',                     'FINALIZADA',     2),
  (6,  '2026-11-02 17:30:00', 'Roberto Silva',  '(71) 99666-7788', 'Rua Principal, 900',     'Jardim das Flores', 'Porto Verde', 'Condomínio Solar',                'Queda de idoso',                      'Consciente, dor no quadril',       'FINALIZADA',     3),
  (7,  '2026-11-08 06:45:00', 'Paula Rocha',    '(71) 99777-8899', 'Av. das Palmeiras, 15',  'Centro',            'Porto Verde', 'Prédio amarelo',                  'Parada cardiorrespiratória',          'Inconsciente, sem pulso',          'FINALIZADA',     1),
  (8,  '2026-11-14 19:50:00', 'Tiago Moreira',  '(71) 99888-9900', 'Rua da Paz, 210',        'Vila Esperança',    'Vila Serena', NULL,                              'Crise hipertensiva',                  'Consciente, cefaleia',             'FINALIZADA',     2),
  (9,  '2026-11-20 13:25:00', 'Helena Duarte',  '(71) 99000-1122', 'Rua Azul, 45',           'Bela Vista',        'Monte Alto',  'Perto da igreja matriz',          'Queimadura doméstica',                'Consciente, queimadura 2º grau',   'FINALIZADA',     3),
  (10, '2026-11-25 09:00:00', 'Sérgio Nunes',   '(71) 99123-4567', 'Av. Brasil, 1200',       'Centro',            'Porto Verde', 'Em frente ao banco',              'Mal súbito',                          'Consciente, tontura',              'EM_ATENDIMENTO', 1),
  (11, '2026-11-28 21:15:00', 'Vera Lúcia',     '(71) 99234-5678', 'Rua das Acácias, 300',   'Jardim das Flores', 'Porto Verde', NULL,                              'Trabalho de parto',                   'Consciente, contrações',           'EM_ATENDIMENTO', 2),
  (12, '2026-11-29 23:40:00', 'Anônimo',        '(71) 99000-0000', 'Rua Sem Nome, s/n',      'Bela Vista',        'Monte Alto',  'Próximo ao rio',                  'Agressão física',                     'Consciente, sangramento na cabeça','ABERTA',         3),
  (13, '2026-11-16 10:05:00', 'Desconhecido',   '(71) 99999-0000', 'Não informado',          'Centro',            'Porto Verde', NULL,                              'Trote telefônico',                    'Não se aplica',                    'CANCELADA',      2),
  (14, '2026-11-22 16:10:00', 'Marcos Dias',    '(71) 99345-6789', 'Rua das Flores, 55',     'Centro',            'Vila Serena', 'Ao lado da farmácia central',     'Febre baixa e dor de garganta',       'Consciente, respirando bem',       'FINALIZADA',     1);

INSERT INTO prontuario
  (id_prontuario, id_medico, id_paciente, id_ocorrencia, classificacao_risco,
   avaliacao_medica, conduta, avaliacao_clinica, desfecho, unidade_destino) VALUES
  (1,  1, 1,  1,  'VERMELHO', 'Suspeita de síndrome coronariana aguda',    'Envio de USA, monitorização e AAS',           'PA 170/100, FC 110, sudorese fria',      'REMOCAO',          'Hospital Central'),
  (2,  2, 2,  2,  'AMARELO',  'Trauma em membro inferior',                 'Envio de UBS e imobilização',                 'Suspeita de fratura fechada de tíbia',   'REMOCAO',          'Hospital Regional'),
  (3,  1, 3,  3,  'VERMELHO', 'Convulsão febril em criança',               'Envio de USA, proteção de via aérea',         'Glasgow 14 após a crise',                'REMOCAO',          'Hospital Infantil'),
  (4,  3, 4,  4,  'AMARELO',  'Abdome agudo a esclarecer',                 'Envio de UBS',                                'Dor em fossa ilíaca direita, febril',    'REMOCAO',          'Hospital Central'),
  (5,  2, 8,  5,  'VERMELHO', 'Politrauma grave',                          'Envio de USA e motolância',                   'Glasgow 6, sangramento ativo',           'REMOCAO',          'Hospital Regional'),
  (6,  3, 5,  6,  'AMARELO',  'Suspeita de fratura de fêmur',              'Envio de UBS e analgesia',                    'Dor intensa, encurtamento do membro',    'REMOCAO',          'Hospital Central'),
  (7,  1, 11, 7,  'VERMELHO', 'Parada cardiorrespiratória',                'Envio imediato de USA e orientação de RCP',   'Sem pulso e sem respiração',             'OBITO',            NULL),
  (8,  2, 7,  8,  'VERDE',    'Crise hipertensiva sem sinais de gravidade','Orientação e envio de UBS',                   'PA 180/110, melhora após medicação',     'TRATADO_NO_LOCAL', NULL),
  (9,  3, 9,  9,  'AMARELO',  'Queimadura de 2º grau (cerca de 12%)',      'Envio de UBS e resfriamento da área',         'Dor intensa, bolhas em antebraço',       'REMOCAO',          'Hospital Regional'),
  (10, 1, 6,  10, 'VERDE',    'Síncope em investigação',                   'Envio de UBS para avaliação',                 'Consciente, PA 100/60',                  NULL,               NULL),
  (11, 2, 10, 11, 'AMARELO',  'Trabalho de parto ativo',                   'Envio de USA e remoção à maternidade',        'Contrações a cada 4 minutos',            'REMOCAO',          'Maternidade Municipal'),
  (12, 3, 12, 12, 'AMARELO',  'Traumatismo cranioencefálico leve',         'Aguardando disponibilidade de viatura',       'Ferimento em couro cabeludo',            NULL,               NULL),
  (13, 1, 13, 14, 'AZUL',     'Quadro gripal leve sem sinais de alarme',   'Orientação médica por telefone, sem viatura', 'Paciente estável, orientado buscar UBS', 'ORIENTACAO',       NULL);

INSERT INTO despacho (id_despacho, id_ocorrencia, id_viatura, id_operador, status_atual) VALUES
  (1,  1,  3, 2, 'LIBERADA'),
  (2,  2,  1, 2, 'LIBERADA'),
  (3,  3,  1, 5, 'LIBERADA'),
  (4,  4,  6, 5, 'LIBERADA'),
  (5,  5,  3, 2, 'LIBERADA'),
  (6,  5,  5, 2, 'LIBERADA'),      -- Ocorrência 5 recebeu duas viaturas (USA + Motolância)
  (7,  6,  6, 4, 'LIBERADA'),
  (8,  7,  3, 2, 'LIBERADA'),
  (9,  8,  6, 4, 'LIBERADA'),
  (10, 9,  1, 4, 'LIBERADA'),
  (11, 10, 2, 2, 'CHEGADA_LOCAL'),
  (12, 11, 3, 3, 'SAIDA_BASE');

INSERT INTO despacho_historico (id_historico, id_despacho, etapa_despacho, data_hora) VALUES
  (1,  1,  'ACIONADA',              '2026-10-05 08:18:00'),
  (2,  1,  'SAIDA_BASE',            '2026-10-05 08:19:00'),
  (3,  1,  'CHEGADA_LOCAL',         '2026-10-05 08:28:00'),
  (4,  1,  'DESLOCAMENTO_HOSPITAL', '2026-10-05 08:42:00'),
  (5,  1,  'CHEGADA_HOSPITAL',      '2026-10-05 08:55:00'),
  (6,  1,  'LIBERADA',              '2026-10-05 09:04:00'),
  (7,  2,  'ACIONADA',              '2026-10-05 14:44:00'),
  (8,  2,  'SAIDA_BASE',            '2026-10-05 14:45:00'),
  (9,  2,  'CHEGADA_LOCAL',         '2026-10-05 14:56:00'),
  (10, 2,  'DESLOCAMENTO_HOSPITAL', '2026-10-05 15:10:00'),
  (11, 2,  'CHEGADA_HOSPITAL',      '2026-10-05 15:23:00'),
  (12, 2,  'LIBERADA',              '2026-10-05 15:32:00'),
  (13, 3,  'ACIONADA',              '2026-10-12 22:08:00'),
  (14, 3,  'SAIDA_BASE',            '2026-10-12 22:09:00'),
  (15, 3,  'CHEGADA_LOCAL',         '2026-10-12 22:17:00'),
  (16, 3,  'DESLOCAMENTO_HOSPITAL', '2026-10-12 22:31:00'),
  (17, 3,  'CHEGADA_HOSPITAL',      '2026-10-12 22:44:00'),
  (18, 3,  'LIBERADA',              '2026-10-12 22:53:00'),
  (19, 4,  'ACIONADA',              '2026-10-18 03:26:00'),
  (20, 4,  'SAIDA_BASE',            '2026-10-18 03:27:00'),
  (21, 4,  'CHEGADA_LOCAL',         '2026-10-18 03:41:00'),
  (22, 4,  'DESLOCAMENTO_HOSPITAL', '2026-10-18 03:55:00'),
  (23, 4,  'CHEGADA_HOSPITAL',      '2026-10-18 04:08:00'),
  (24, 4,  'LIBERADA',              '2026-10-18 04:17:00'),
  (25, 5,  'ACIONADA',              '2026-10-25 11:14:00'),
  (26, 5,  'SAIDA_BASE',            '2026-10-25 11:15:00'),
  (27, 5,  'CHEGADA_LOCAL',         '2026-10-25 11:31:00'),
  (28, 5,  'DESLOCAMENTO_HOSPITAL', '2026-10-25 11:45:00'),
  (29, 5,  'CHEGADA_HOSPITAL',      '2026-10-25 11:58:00'),
  (30, 5,  'LIBERADA',              '2026-10-25 12:07:00'),
  (31, 6,  'ACIONADA',              '2026-10-25 11:15:00'),
  (32, 6,  'SAIDA_BASE',            '2026-10-25 11:16:00'),
  (33, 6,  'CHEGADA_LOCAL',         '2026-10-25 11:23:00'),
  (34, 6,  'LIBERADA',              '2026-10-25 11:33:00'),
  (35, 7,  'ACIONADA',              '2026-11-02 17:34:00'),
  (36, 7,  'SAIDA_BASE',            '2026-11-02 17:35:00'),
  (37, 7,  'CHEGADA_LOCAL',         '2026-11-02 17:47:00'),
  (38, 7,  'DESLOCAMENTO_HOSPITAL', '2026-11-02 18:01:00'),
  (39, 7,  'CHEGADA_HOSPITAL',      '2026-11-02 18:14:00'),
  (40, 7,  'LIBERADA',              '2026-11-02 18:23:00'),
  (41, 8,  'ACIONADA',              '2026-11-08 06:48:00'),
  (42, 8,  'SAIDA_BASE',            '2026-11-08 06:49:00'),
  (43, 8,  'CHEGADA_LOCAL',         '2026-11-08 06:56:00'),
  (44, 8,  'LIBERADA',              '2026-11-08 07:06:00'),
  (45, 9,  'ACIONADA',              '2026-11-14 19:55:00'),
  (46, 9,  'SAIDA_BASE',            '2026-11-14 19:56:00'),
  (47, 9,  'CHEGADA_LOCAL',         '2026-11-14 20:09:00'),
  (48, 9,  'LIBERADA',              '2026-11-14 20:19:00'),
  (49, 10, 'ACIONADA',              '2026-11-20 13:29:00'),
  (50, 10, 'SAIDA_BASE',            '2026-11-20 13:30:00'),
  (51, 10, 'CHEGADA_LOCAL',         '2026-11-20 13:40:00'),
  (52, 10, 'DESLOCAMENTO_HOSPITAL', '2026-11-20 13:54:00'),
  (53, 10, 'CHEGADA_HOSPITAL',      '2026-11-20 14:07:00'),
  (54, 10, 'LIBERADA',              '2026-11-20 14:16:00'),
  (55, 11, 'ACIONADA',              '2026-11-25 09:03:00'),
  (56, 11, 'SAIDA_BASE',            '2026-11-25 09:04:00'),
  (57, 11, 'CHEGADA_LOCAL',         '2026-11-25 09:14:00'),
  (58, 12, 'ACIONADA',              '2026-11-28 21:19:00'),
  (59, 12, 'SAIDA_BASE',            '2026-11-28 21:20:00');

-- =====================================================================
-- 2. UPDATE: MODIFICAÇÕES SIMPLES E TRANSAÇÃO ATÔMICA
-- =====================================================================

-- (a) Reativação de médica reguladora
UPDATE medico_regulador
   SET status = 'ATIVO'
 WHERE crm = 'CRM-42913';

-- (b) Retorno de viatura após manutenção
UPDATE viatura
   SET status = 'DISPONIVEL'
 WHERE identificacao = 'USA-02';

-- (c) Transação: conclusão completa do atendimento da ocorrência 10
-- Garante que histórico, despacho, viatura, ocorrência e prontuário
-- sejam atualizados juntos com consistência.
START TRANSACTION;
  INSERT INTO despacho_historico (id_despacho, etapa_despacho, data_hora) VALUES
    (11, 'DESLOCAMENTO_HOSPITAL', '2026-11-25 09:27:00'),
    (11, 'CHEGADA_HOSPITAL',      '2026-11-25 09:41:00'),
    (11, 'LIBERADA',              '2026-11-25 09:50:00');

  UPDATE despacho   SET status_atual = 'LIBERADA'        WHERE id_despacho   = 11;
  UPDATE viatura    SET status = 'DISPONIVEL'            WHERE id_viatura    = 2;
  UPDATE ocorrencia SET status_ocorrencia = 'FINALIZADA' WHERE id_ocorrencia = 10;
  UPDATE prontuario
     SET desfecho = 'REMOCAO',
         unidade_destino = 'Hospital Central'
   WHERE id_prontuario = 10;
COMMIT;

-- =====================================================================
-- 3. DELETE: EXPURGO CONTROLADO DE REGISTRO DUPLICADO
-- =====================================================================

-- Simulação de registro duplicado (id 15) com despacho vinculado (id 13)
INSERT INTO ocorrencia
  (id_ocorrencia, data_hora_ocorrencia, solicitante, telefone, logradouro, bairro, cidade,
   motivo_ocorrencia, status_ocorrencia, id_operador)
VALUES
  (15, '2026-11-29 23:42:00', 'Anônimo', '(71) 99000-0000', 'Rua Sem Nome, s/n',
   'Bela Vista', 'Monte Alto', 'Agressão física (DUPLICADA)', 'ABERTA', 3);

INSERT INTO despacho (id_despacho, id_ocorrencia, id_viatura, id_operador, status_atual)
VALUES (13, 15, 5, 3, 'ACIONADA');

INSERT INTO despacho_historico (id_despacho, etapa_despacho, data_hora)
VALUES (13, 'ACIONADA', '2026-11-29 23:45:00');

-- Ordem obrigatória pela integridade referencial:
-- 1º remove o despacho (ON DELETE CASCADE remove automaticamente o despacho_historico)
-- 2º remove a ocorrência pai (antes bloqueada por ON DELETE RESTRICT)
DELETE FROM despacho   WHERE id_despacho   = 13;
DELETE FROM ocorrencia WHERE id_ocorrencia = 15;