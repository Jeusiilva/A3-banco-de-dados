/* =====================================================================
   PROJETO INTEGRADOR A3 - BANCO DE DADOS (Trilha Oracle Academy)
   Cenário: SAMU - Central de Regulação Médica de Urgências
   Arquivo: 03_dql.sql (Data Query Language - Consultas de Gestão)
   Pré-requisito: executar 01_ddl.sql e 02_dml.sql antes deste script.
   ===================================================================== */

USE samu_a3;
SET NAMES utf8mb4;

-- Q01. Volume de ocorrências por mês (filtro temporal + GROUP BY + COUNT)
SELECT DATE_FORMAT(data_hora_ocorrencia, '%Y-%m') AS mes,
       COUNT(*)                                   AS total_ocorrencias
  FROM ocorrencia
 WHERE data_hora_ocorrencia BETWEEN '2026-10-01 00:00:00' AND '2026-11-30 23:59:59'
 GROUP BY DATE_FORMAT(data_hora_ocorrencia, '%Y-%m')
 ORDER BY mes;

-- Q02. Concentração de demanda por cidade e bairro em outubro/2026
SELECT cidade, bairro, COUNT(*) AS total_ocorrencias
  FROM ocorrencia
 WHERE data_hora_ocorrencia >= '2026-10-01'
   AND data_hora_ocorrencia <  '2026-11-01'
 GROUP BY cidade, bairro
 ORDER BY total_ocorrencias DESC, cidade, bairro;

-- Q03. Distribuição de ocorrências por turno do dia (dimensionamento de plantão)
SELECT CASE
         WHEN HOUR(data_hora_ocorrencia) BETWEEN 6  AND 11 THEN '1-Manhã (06h-11h)'
         WHEN HOUR(data_hora_ocorrencia) BETWEEN 12 AND 17 THEN '2-Tarde (12h-17h)'
         WHEN HOUR(data_hora_ocorrencia) BETWEEN 18 AND 23 THEN '3-Noite (18h-23h)'
         ELSE '4-Madrugada (00h-05h)'
       END AS turno,
       COUNT(*) AS total_ocorrencias
  FROM ocorrencia
 GROUP BY turno
 ORDER BY turno;

-- Q04. Tempo médio de resposta (ligação até chegada ao local) por tipo de viatura
--      INNER JOIN em 4 tabelas + AVG + TIMESTAMPDIFF
SELECT v.tipo,
       COUNT(*) AS total_despachos,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, o.data_hora_ocorrencia, h.data_hora)), 1) AS tempo_medio_min
  FROM despacho d
 INNER JOIN ocorrencia         o ON o.id_ocorrencia  = d.id_ocorrencia
 INNER JOIN viatura            v ON v.id_viatura     = d.id_viatura
 INNER JOIN despacho_historico h ON h.id_despacho    = d.id_despacho
                                AND h.etapa_despacho = 'CHEGADA_LOCAL'
 GROUP BY v.tipo
 ORDER BY tempo_medio_min;

-- Q05. Ocorrências SEM envio de viatura (LEFT JOIN + IS NULL)
--      Identifica fila aberta, trotes cancelados e orientações por telefone (Nível 4)
SELECT o.id_ocorrencia,
       o.data_hora_ocorrencia,
       o.motivo_ocorrencia,
       o.status_ocorrencia
  FROM ocorrencia o
  LEFT JOIN despacho d ON d.id_ocorrencia = o.id_ocorrencia
 WHERE d.id_despacho IS NULL
 ORDER BY o.data_hora_ocorrencia;

-- Q06. Prontuários por classificação de risco e idade média dos pacientes
SELECT pr.classificacao_risco,
       COUNT(*)                AS total_prontuarios,
       ROUND(AVG(pa.idade), 1) AS idade_media
  FROM prontuario pr
 INNER JOIN paciente pa ON pa.id_paciente = pr.id_paciente
 GROUP BY pr.classificacao_risco
 ORDER BY total_prontuarios DESC;

-- Q07. Perfil etário dos pacientes atendidos
SELECT CASE
         WHEN pa.idade IS NULL THEN 'Não informada'
         WHEN pa.idade < 12    THEN 'Criança (0-11)'
         WHEN pa.idade < 18    THEN 'Adolescente (12-17)'
         WHEN pa.idade < 60    THEN 'Adulto (18-59)'
         ELSE 'Idoso (60+)'
       END AS faixa_etaria,
       COUNT(*) AS total_atendimentos
  FROM prontuario pr
 INNER JOIN paciente pa ON pa.id_paciente = pr.id_paciente
 GROUP BY faixa_etaria
 ORDER BY total_atendimentos DESC;

-- Q08. Produtividade dos médicos reguladores (LEFT JOIN mantém quem tem 0 prontuários)
SELECT m.nome,
       m.status,
       COUNT(pr.id_prontuario) AS total_prontuarios
  FROM medico_regulador m
  LEFT JOIN prontuario pr ON pr.id_medico = m.id_medico
 GROUP BY m.id_medico, m.nome, m.status
 ORDER BY total_prontuarios DESC, m.nome;

-- Q09. Carga de trabalho por operador (ocorrências abertas x despachos feitos)
SELECT op.nome,
       op.funcao,
       COUNT(DISTINCT o.id_ocorrencia) AS ocorrencias_registradas,
       COUNT(DISTINCT d.id_despacho)   AS despachos_realizados
  FROM operador_central op
  LEFT JOIN ocorrencia o ON o.id_operador = op.id_operador
  LEFT JOIN despacho   d ON d.id_operador = op.id_operador
 GROUP BY op.id_operador, op.nome, op.funcao
 ORDER BY despachos_realizados DESC, ocorrencias_registradas DESC;

-- Q10. Utilização da frota por viatura (inclui viaturas sem acionamento)
SELECT v.identificacao,
       v.tipo,
       v.status,
       COUNT(d.id_despacho) AS total_despachos
  FROM viatura v
  LEFT JOIN despacho d ON d.id_viatura = v.id_viatura
 GROUP BY v.id_viatura, v.identificacao, v.tipo, v.status
 ORDER BY total_despachos DESC, v.identificacao;

-- Q11. Unidades hospitalares de destino mais acionadas para remoção
SELECT pr.unidade_destino,
       COUNT(*) AS total_remocoes
  FROM prontuario pr
 WHERE pr.desfecho = 'REMOCAO'
   AND pr.unidade_destino IS NOT NULL
 GROUP BY pr.unidade_destino
 ORDER BY total_remocoes DESC;

-- Q12. Visão integrada de cada atendimento com viatura (INNER JOIN em 6 tabelas)
SELECT o.id_ocorrencia,
       o.data_hora_ocorrencia,
       o.bairro,
       pa.nome                AS paciente,
       pr.classificacao_risco,
       m.nome                 AS medico_regulador,
       v.identificacao        AS viatura,
       d.status_atual         AS status_despacho
  FROM prontuario pr
 INNER JOIN paciente         pa ON pa.id_paciente  = pr.id_paciente
 INNER JOIN medico_regulador m  ON m.id_medico     = pr.id_medico
 INNER JOIN ocorrencia       o  ON o.id_ocorrencia = pr.id_ocorrencia
 INNER JOIN despacho         d  ON d.id_ocorrencia = o.id_ocorrencia
 INNER JOIN viatura          v  ON v.id_viatura    = d.id_viatura
 ORDER BY o.data_hora_ocorrencia, v.identificacao;

-- Q13. Linha do tempo completa dos despachos da ocorrência 5
SELECT o.id_ocorrencia,
       v.identificacao AS viatura,
       h.etapa_despacho,
       h.data_hora
  FROM ocorrencia o
 INNER JOIN despacho           d ON d.id_ocorrencia = o.id_ocorrencia
 INNER JOIN viatura            v ON v.id_viatura    = d.id_viatura
 INNER JOIN despacho_historico h ON h.id_despacho   = d.id_despacho
 WHERE o.id_ocorrencia = 5
 ORDER BY v.identificacao, h.data_hora;

-- Q14. Casos de maior prioridade (VERMELHO e AMARELO) em novembro/2026
SELECT o.id_ocorrencia,
       o.data_hora_ocorrencia,
       o.motivo_ocorrencia,
       pr.classificacao_risco,
       o.status_ocorrencia
  FROM ocorrencia o
 INNER JOIN prontuario pr ON pr.id_ocorrencia = o.id_ocorrencia
 WHERE pr.classificacao_risco IN ('VERMELHO', 'AMARELO')
   AND o.data_hora_ocorrencia BETWEEN '2026-11-01 00:00:00' AND '2026-11-30 23:59:59'
 ORDER BY o.data_hora_ocorrencia DESC;