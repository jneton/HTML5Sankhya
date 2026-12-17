<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<!DOCTYPE html><html lang="pt-BR"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Cubo Analítico de Produção</title><snk:load/><link rel="stylesheet" href="${BASE_FOLDER}/css/cubo-producao.css"></head><body>
<snk:query var="fato">
WITH
parametros AS (
    SELECT TRUNC(SYSDATE, 'YYYY') AS data_inicial,
           ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1) AS data_final_exclusiva,
           '00' AS grupo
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
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 3) = '401' THEN 'ACO'
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 3) = '402' THEN
               CASE WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 5) = '40209'
                    THEN 'SHW' ELSE 'APD' END
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 3) = '403' THEN 'ALU'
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
     WHERE SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 2) =
           CASE WHEN prm.grupo = '00' THEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 2)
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
               CASE WHEN SUBSTR(TO_CHAR(pb.codgrupoprod, 'FM999999999'), 1, 3) = '402'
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
</snk:query>
<snk:query var="dimensao">
WITH
parametros AS (
    SELECT TRUNC(SYSDATE, 'YYYY') AS data_inicial,
           ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1) AS data_final_exclusiva,
           '00' AS grupo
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
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 3) = '401' THEN 'ACO'
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 3) = '402' THEN
               CASE WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 5) = '40209'
                    THEN 'SHW' ELSE 'APD' END
             WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 3) = '403' THEN 'ALU'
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
     WHERE SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 2) =
           CASE WHEN prm.grupo = '00' THEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM999999999'), 1, 2)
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
               CASE WHEN SUBSTR(TO_CHAR(pb.codgrupoprod, 'FM999999999'), 1, 3) = '402'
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
</snk:query>
<div class="app">
<header class="header"><div><span class="eyebrow">INTELIGÊNCIA INDUSTRIAL · SANKHYA / ORACLE 19c</span><h1>Cubo Analítico de Produção</h1><p>Explore produção, produtos e estoque em uma análise multidimensional independente.</p></div><div class="period">Ano corrente · até o mês atual</div></header>
<section class="kpis"><article><small>Registros de produção</small><strong id="kpiFato">—</strong></article><article><small>Produtos na dimensão</small><strong id="kpiDim">—</strong></article><article><small>Produção total</small><strong id="kpiTotal">—</strong></article><article><small>Validação</small><strong id="kpiStatus">Carregando</strong></article></section>
<section class="panel controls"><div class="control"><label for="rowDim">Dimensão nas linhas</label><select id="rowDim"></select></div><div class="control"><label for="colDim">Dimensão nas colunas</label><select id="colDim"></select></div><div class="control"><label for="measure">Medida</label><select id="measure"></select></div><div class="control"><label for="search">Pesquisar produto/grupo</label><input id="search" type="search" placeholder="Código, referência ou descrição"></div><div class="actions"><button id="apply">Atualizar análise</button><button class="secondary" id="clear">Limpar</button><button class="secondary" id="csv">Exportar CSV</button></div></section>
<section class="panel"><div class="section-head"><div><h2 id="tableTitle">Análise consolidada</h2><p>Selecione as dimensões e a medida. Clique em uma linha para detalhar.</p></div><span id="resultCount" class="muted"></span></div><div class="table-wrap"><table class="pivot"><thead id="pivotHead"></thead><tbody id="pivotBody"><tr><td>Carregando dados...</td></tr></tbody><tfoot id="pivotFoot"></tfoot></table></div></section>
<section class="panel"><div class="section-head"><div><h2>Detalhamento por produto</h2><p>Lista de produtos associados à seleção atual.</p></div><span id="detailCount" class="muted"></span></div><div class="table-wrap"><table class="detail"><thead><tr><th>Código</th><th>Referência</th><th>Produto</th><th>Linha</th><th>Setor</th><th>Tipologia</th><th>Estoque demais locais</th><th>Estoque 2030000</th><th>Produção</th></tr></thead><tbody id="detailBody"></tbody></table></div></section>
<footer>Dados consultados no contexto de sessão do Sankhya. Estoque permanece separado da fato para evitar multiplicação por data/status.</footer></div>
<table id="fatoData" hidden><thead><tr><th>DATA_PRODUCAO</th><th>ANO</th><th>MES_NUMERO</th><th>MES</th><th>DIA</th><th>DIA_SEMANA</th><th>GRUPO_NIVEL_1</th><th>DESC_NIVEL_1</th><th>GRUPO_NIVEL_2</th><th>DESC_NIVEL_2</th><th>GRUPO_NIVEL_3</th><th>DESC_NIVEL_3</th><th>GRUPO_NIVEL_4</th><th>DESC_NIVEL_4</th><th>CODGRUPOPROD</th><th>DESCRGRUPOPROD</th><th>LINHA</th><th>COD_SETOR_PRODUCAO</th><th>DESC_SET_PRODUCAO</th><th>CODPROD</th><th>REFERENCIA</th><th>DESCPRODUTO</th><th>CODTIPOLOGIA</th><th>DESCTIPOLOGIA</th><th>ATIVO</th><th>STATUS_OP</th><th>QTD_PRODUZIDA</th></tr></thead><tbody>
<c:forEach items="${fato.rows}" var="r"><tr>
<td><c:out value="${r.DATA_PRODUCAO}"/></td>
<td><c:out value="${r.ANO}"/></td>
<td><c:out value="${r.MES_NUMERO}"/></td>
<td><c:out value="${r.MES}"/></td>
<td><c:out value="${r.DIA}"/></td>
<td><c:out value="${r.DIA_SEMANA}"/></td>
<td><c:out value="${r.GRUPO_NIVEL_1}"/></td>
<td><c:out value="${r.DESC_NIVEL_1}"/></td>
<td><c:out value="${r.GRUPO_NIVEL_2}"/></td>
<td><c:out value="${r.DESC_NIVEL_2}"/></td>
<td><c:out value="${r.GRUPO_NIVEL_3}"/></td>
<td><c:out value="${r.DESC_NIVEL_3}"/></td>
<td><c:out value="${r.GRUPO_NIVEL_4}"/></td>
<td><c:out value="${r.DESC_NIVEL_4}"/></td>
<td><c:out value="${r.CODGRUPOPROD}"/></td>
<td><c:out value="${r.DESCRGRUPOPROD}"/></td>
<td><c:out value="${r.LINHA}"/></td>
<td><c:out value="${r.COD_SETOR_PRODUCAO}"/></td>
<td><c:out value="${r.DESC_SET_PRODUCAO}"/></td>
<td><c:out value="${r.CODPROD}"/></td>
<td><c:out value="${r.REFERENCIA}"/></td>
<td><c:out value="${r.DESCPRODUTO}"/></td>
<td><c:out value="${r.CODTIPOLOGIA}"/></td>
<td><c:out value="${r.DESCTIPOLOGIA}"/></td>
<td><c:out value="${r.ATIVO}"/></td>
<td><c:out value="${r.STATUS_OP}"/></td>
<td><c:out value="${r.QTD_PRODUZIDA}"/></td>
</tr></c:forEach></tbody></table>
<table id="dimData" hidden><thead><tr><th>GRUPO_NIVEL_1</th><th>DESC_NIVEL_1</th><th>GRUPO_NIVEL_2</th><th>DESC_NIVEL_2</th><th>GRUPO_NIVEL_3</th><th>DESC_NIVEL_3</th><th>GRUPO_NIVEL_4</th><th>DESC_NIVEL_4</th><th>CODGRUPOPROD</th><th>DESCRGRUPOPROD</th><th>LINHA</th><th>COD_SETOR_PRODUCAO</th><th>DESC_SETOR_PRODUCAO</th><th>CODPROD</th><th>REFERENCIA</th><th>DESCPRODUTO</th><th>CODTIPOLOGIA</th><th>DESCTIPOLOGIA</th><th>ATIVO</th><th>ESTMIN</th><th>ESTMAX</th><th>ESTOQUE_DEMAIS_LOCAIS</th><th>ESTOQUE_LOCAL_2030000</th></tr></thead><tbody>
<c:forEach items="${dimensao.rows}" var="r"><tr>
<td><c:out value="${r.GRUPO_NIVEL_1}"/></td>
<td><c:out value="${r.DESC_NIVEL_1}"/></td>
<td><c:out value="${r.GRUPO_NIVEL_2}"/></td>
<td><c:out value="${r.DESC_NIVEL_2}"/></td>
<td><c:out value="${r.GRUPO_NIVEL_3}"/></td>
<td><c:out value="${r.DESC_NIVEL_3}"/></td>
<td><c:out value="${r.GRUPO_NIVEL_4}"/></td>
<td><c:out value="${r.DESC_NIVEL_4}"/></td>
<td><c:out value="${r.CODGRUPOPROD}"/></td>
<td><c:out value="${r.DESCRGRUPOPROD}"/></td>
<td><c:out value="${r.LINHA}"/></td>
<td><c:out value="${r.COD_SETOR_PRODUCAO}"/></td>
<td><c:out value="${r.DESC_SETOR_PRODUCAO}"/></td>
<td><c:out value="${r.CODPROD}"/></td>
<td><c:out value="${r.REFERENCIA}"/></td>
<td><c:out value="${r.DESCPRODUTO}"/></td>
<td><c:out value="${r.CODTIPOLOGIA}"/></td>
<td><c:out value="${r.DESCTIPOLOGIA}"/></td>
<td><c:out value="${r.ATIVO}"/></td>
<td><c:out value="${r.ESTMIN}"/></td>
<td><c:out value="${r.ESTMAX}"/></td>
<td><c:out value="${r.ESTOQUE_DEMAIS_LOCAIS}"/></td>
<td><c:out value="${r.ESTOQUE_LOCAL_2030000}"/></td>
</tr></c:forEach></tbody></table>
<script src="${BASE_FOLDER}/js/cubo-producao.js"></script><script src="${BASE_FOLDER}/js/tela-cubo.js"></script></body></html>