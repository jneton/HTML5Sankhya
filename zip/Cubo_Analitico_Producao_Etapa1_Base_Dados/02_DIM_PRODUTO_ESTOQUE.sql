-- ============================================================================
-- CUBO ANALITICO DE PRODUCAO - ETAPA 1
-- DIMENSAO DE PRODUTO E SNAPSHOT DE ESTOQUE
-- Origem: Dashboard_Producao_Cube_Sankhya.zip
-- Oracle Database 19c
--
-- GRAO: uma linha por produto; estoque atual independente dos apontamentos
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
)
SELECT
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
       b.estmin,
       b.estmax,
       b.estoq_01 AS estoque_demais_locais,
       b.estoq_04 AS estoque_local_2030000
  FROM base b
 ORDER BY b.grupo_nivel_1, b.grupo_nivel_2, b.grupo_nivel_3,
          b.grupo_nivel_4, b.codprod;
