-- ============================================================================
-- CUBO ANALITICO DE PRODUCAO - ETAPA 1
-- FATO DE PRODUCAO NORMALIZADA
-- Origem: Dashboard_Producao_Cube_Sankhya.zip
-- Oracle Database 19c
--
-- GRAO: uma linha por produto + data de producao + status da OP
--
-- PARAMETROS:
--   :ANO   - ano de referencia (YYYY)
--   :MES   - mes de referencia (MM)
--   :GRUPO - prefixo de 2 digitos do grupo; '00' = todos
--
-- IMPORTANTE:
--   Este arquivo e uma consulta-base para validacao no Monitor de Consultas/
--   ambiente Oracle do Sankhya. Ainda nao e um JSP nem um gadget publicavel.
-- ============================================================================
WITH
parametros AS (
    SELECT TO_DATE(NVL(:ANO, TO_CHAR(SYSDATE, 'YYYY')) ||
                   NVL(:MES, TO_CHAR(SYSDATE, 'MM')) || '01', 'YYYYMMDD') AS data_inicial,
           ADD_MONTHS(TO_DATE(NVL(:ANO, TO_CHAR(SYSDATE, 'YYYY')) ||
                              NVL(:MES, TO_CHAR(SYSDATE, 'MM')) || '01', 'YYYYMMDD'), 1) AS data_final_exclusiva,
           NVL(:GRUPO, '00') AS grupo
      FROM dual
),
produtos_com_estrutura AS (
    SELECT pro.codprod
      FROM tgfpro pro
     WHERE EXISTS (SELECT 1 FROM tprlmp lmp WHERE lmp.codprodpa = pro.codprod)
),
estoque_produto AS (
    SELECT est.codprod,
           NVL(SUM(CASE WHEN est.codlocal <> 2030000 THEN est.estoque END), 0) AS estoq_01,
           NVL(SUM(CASE WHEN est.codlocal = 2030000 THEN est.estoque END), 0) AS estoq_04
      FROM tgfest est
      JOIN produtos_com_estrutura pce ON pce.codprod = est.codprod
     GROUP BY est.codprod
),
produtos_base AS (
    SELECT pro.codgrupoprod,
           gru.descrgrupoprod,
           CASE
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM000000000'), 1, 3) = '401' THEN 'ACO'
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM000000000'), 1, 3) = '402' THEN
               CASE WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM000000000'), 1, 5) = '40209'
                    THEN 'SHW' ELSE 'APD' END
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM000000000'), 1, 3) = '403' THEN 'ALU'
             ELSE 'OUT'
           END AS linha,
           pro.codprod,
           pro.referencia,
           pro.descrprod || pro.compldesc AS descproduto,
           pro.ad_tipologia AS codtipologia,
           COALESCE(SANKHYA.OPTION_LABEL('TGFPRO', 'AD_TIPOLOGIA', pro.ad_tipologia), 'SEM DEFINICAO') AS desctipologia,
           pro.ativo, pro.estmin, pro.estmax, pro.ad_set_producao,
           NVL(est.estoq_01, 0) AS estoq_01,
           NVL(est.estoq_04, 0) AS estoq_04
      FROM tgfpro pro
      JOIN tgfgru gru ON gru.codgrupoprod = pro.codgrupoprod
      JOIN produtos_com_estrutura pce ON pce.codprod = pro.codprod
      LEFT JOIN estoque_produto est ON est.codprod = pro.codprod
      CROSS JOIN parametros prm
     WHERE SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM000000000'), 1, 2) =
           CASE WHEN prm.grupo = '00' THEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM000000000'), 1, 2)
                ELSE prm.grupo END
),
apontamentos_producao AS (
    SELECT DISTINCT
           ipa.codprodpa AS codprod,
           TRUNC(apo.ad_dhinicio) AS data_producao,
           NVL(UPPER(SANKHYA.OPTION_LABEL('TPRIPROC', 'STATUSPROC', orp.statusproc)), 'SEM PROGRAMACAO') AS status_op,
           CASE
             WHEN orp.idiproc IN (96912, 96913, 96914, 96915, 96916, 96917, 97036, 97037)
             THEN NVL(apf.qtd, 0) / 5
             ELSE NVL(apf.qtd, 0)
           END AS qtd
      FROM tpriproc orp
      JOIN tpripa ipa ON ipa.idiproc = orp.idiproc
      JOIN tpriatv atv ON atv.idiproc = orp.idiproc
      JOIN tprapo apo ON apo.idiatv = atv.idiatv
      LEFT JOIN tprapf apf ON apf.nuapo = apo.nuapo
      CROSS JOIN parametros prm
     WHERE apo.ad_dhinicio >= prm.data_inicial
       AND apo.ad_dhinicio < prm.data_final_exclusiva
),
producao_agregada AS (
    SELECT ap.codprod, ap.data_producao, ap.status_op, SUM(ap.qtd) AS qtd
      FROM apontamentos_producao ap
     GROUP BY ap.codprod, ap.data_producao, ap.status_op
),
producao_dia AS (
    SELECT codprod, data_producao,
           SUM(qtd) AS qtd,
           LISTAGG(DISTINCT status_op, ', ') WITHIN GROUP (ORDER BY status_op) AS status_op
      FROM producao_agregada
     GROUP BY codprod, data_producao
),
hierarquia_grupos AS (
    SELECT NVL(g4.codgrupoprod, NVL(g3.codgrupoprod, g2.codgrupoprod)) AS codgrupoprod,
           SUBSTR(TO_CHAR(g1.codgrupoprod, 'FM00G00G00G000'), 1, 2) AS grupo_nivel_1,
           g1.descrgrupoprod AS desc_nivel_1,
           SUBSTR(TO_CHAR(g2.codgrupoprod, 'FM00G00G00G000'), 1, 5) AS grupo_nivel_2,
           g2.descrgrupoprod AS desc_nivel_2,
           SUBSTR(TO_CHAR(g3.codgrupoprod, 'FM00G00G00G000'), 1, 8) AS grupo_nivel_3,
           g3.descrgrupoprod AS desc_nivel_3,
           TO_CHAR(g4.codgrupoprod, 'FM00G00G00G000') AS grupo_nivel_4,
           g4.descrgrupoprod AS desc_nivel_4
      FROM tgfgru g1
      LEFT JOIN tgfgru g2 ON g2.codgrupai = g1.codgrupoprod
      LEFT JOIN tgfgru g3 ON g3.codgrupai = g2.codgrupoprod
      LEFT JOIN tgfgru g4 ON g4.codgrupai = g3.codgrupoprod
     WHERE g1.grau = 1
),
base AS (
    SELECT pb.*,
           CASE
             WHEN pb.ad_set_producao IN (12, 16) THEN
               CASE WHEN pb.ad_set_producao = 12 THEN 'MONTAGEM 08 ' ELSE 'PINTURA ' END ||
               CASE WHEN SUBSTR(TO_CHAR(pb.codgrupoprod, 'FM000000000'), 1, 3) = '402'
                    THEN 'APD' ELSE 'PRIME' END
             ELSE SANKHYA.OPTION_LABEL('TGFPRO', 'AD_SET_PRODUCAO', pb.ad_set_producao)
           END AS desc_set_producao,
           hg.grupo_nivel_1, hg.desc_nivel_1,
           hg.grupo_nivel_2, hg.desc_nivel_2,
           hg.grupo_nivel_3, hg.desc_nivel_3,
           hg.grupo_nivel_4, hg.desc_nivel_4
      FROM produtos_base pb
      JOIN hierarquia_grupos hg ON hg.codgrupoprod = pb.codgrupoprod
),
fato_producao AS (
    SELECT ap.codprod,
           ap.data_producao,
           ap.status_op,
           SUM(ap.qtd) AS qtd_produzida
      FROM apontamentos_producao ap
     GROUP BY ap.codprod, ap.data_producao, ap.status_op
)
SELECT
       fp.data_producao,
       EXTRACT(YEAR FROM fp.data_producao) AS ano,
       EXTRACT(MONTH FROM fp.data_producao) AS mes_numero,
       TO_CHAR(fp.data_producao, 'MM') AS mes,
       EXTRACT(DAY FROM fp.data_producao) AS dia,
       TO_CHAR(fp.data_producao, 'DY', 'NLS_DATE_LANGUAGE=PORTUGUESE') AS dia_semana,
       b.grupo_nivel_1,
       b.desc_nivel_1,
       b.grupo_nivel_2,
       b.desc_nivel_2,
       b.grupo_nivel_3,
       b.desc_nivel_3,
       b.grupo_nivel_4,
       b.desc_nivel_4,
       b.codgrupoprod,
       b.descrgrupoprod,
       b.linha,
       b.ad_set_producao AS cod_setor_producao,
       b.desc_set_producao,
       b.codprod,
       b.referencia,
       b.descproduto,
       b.codtipologia,
       b.desctipologia,
       b.ativo,
       fp.status_op,
       fp.qtd_produzida
  FROM fato_producao fp
  JOIN base b
    ON b.codprod = fp.codprod
 ORDER BY fp.data_producao, b.linha, b.codprod, fp.status_op;
