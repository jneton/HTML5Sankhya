<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Cubo de Produção</title>
<link rel="stylesheet" href="${BASE_FOLDER}/css/producao_cube.css">
<snk:load/>
</head>
<body>
<snk:query var="dados">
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
com_producao AS (
    SELECT b.*,
           pd.data_producao,
           NVL(pd.qtd, 0) AS qtd,
           NVL(pd.status_op, 'SEM PROGRAMACAO') AS status_op
      FROM base b
      CROSS JOIN parametros prm
      LEFT JOIN producao_dia pd
        ON pd.codprod = b.codprod
       AND pd.data_producao >= prm.data_inicial
       AND pd.data_producao < prm.data_final_exclusiva
)
SELECT grupo_nivel_1, desc_nivel_1, grupo_nivel_2, desc_nivel_2,
       grupo_nivel_3, desc_nivel_3, grupo_nivel_4, desc_nivel_4,
       codgrupoprod, descrgrupoprod, linha, codprod, referencia,
       descproduto, codtipologia, desctipologia, ativo, estmin, estmax,
       ad_set_producao, desc_set_producao, estoq_01, estoq_04,
       SUM(qtd) AS total_mes,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='01' THEN qtd ELSE 0 END) AS q01,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='01' THEN status_op END) AS s01,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='02' THEN qtd ELSE 0 END) AS q02,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='02' THEN status_op END) AS s02,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='03' THEN qtd ELSE 0 END) AS q03,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='03' THEN status_op END) AS s03,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='04' THEN qtd ELSE 0 END) AS q04,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='04' THEN status_op END) AS s04,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='05' THEN qtd ELSE 0 END) AS q05,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='05' THEN status_op END) AS s05,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='06' THEN qtd ELSE 0 END) AS q06,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='06' THEN status_op END) AS s06,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='07' THEN qtd ELSE 0 END) AS q07,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='07' THEN status_op END) AS s07,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='08' THEN qtd ELSE 0 END) AS q08,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='08' THEN status_op END) AS s08,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='09' THEN qtd ELSE 0 END) AS q09,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='09' THEN status_op END) AS s09,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='10' THEN qtd ELSE 0 END) AS q10,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='10' THEN status_op END) AS s10,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='11' THEN qtd ELSE 0 END) AS q11,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='11' THEN status_op END) AS s11,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='12' THEN qtd ELSE 0 END) AS q12,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='12' THEN status_op END) AS s12,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='13' THEN qtd ELSE 0 END) AS q13,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='13' THEN status_op END) AS s13,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='14' THEN qtd ELSE 0 END) AS q14,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='14' THEN status_op END) AS s14,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='15' THEN qtd ELSE 0 END) AS q15,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='15' THEN status_op END) AS s15,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='16' THEN qtd ELSE 0 END) AS q16,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='16' THEN status_op END) AS s16,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='17' THEN qtd ELSE 0 END) AS q17,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='17' THEN status_op END) AS s17,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='18' THEN qtd ELSE 0 END) AS q18,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='18' THEN status_op END) AS s18,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='19' THEN qtd ELSE 0 END) AS q19,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='19' THEN status_op END) AS s19,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='20' THEN qtd ELSE 0 END) AS q20,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='20' THEN status_op END) AS s20,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='21' THEN qtd ELSE 0 END) AS q21,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='21' THEN status_op END) AS s21,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='22' THEN qtd ELSE 0 END) AS q22,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='22' THEN status_op END) AS s22,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='23' THEN qtd ELSE 0 END) AS q23,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='23' THEN status_op END) AS s23,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='24' THEN qtd ELSE 0 END) AS q24,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='24' THEN status_op END) AS s24,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='25' THEN qtd ELSE 0 END) AS q25,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='25' THEN status_op END) AS s25,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='26' THEN qtd ELSE 0 END) AS q26,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='26' THEN status_op END) AS s26,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='27' THEN qtd ELSE 0 END) AS q27,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='27' THEN status_op END) AS s27,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='28' THEN qtd ELSE 0 END) AS q28,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='28' THEN status_op END) AS s28,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='29' THEN qtd ELSE 0 END) AS q29,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='29' THEN status_op END) AS s29,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='30' THEN qtd ELSE 0 END) AS q30,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='30' THEN status_op END) AS s30,
       SUM(CASE WHEN TO_CHAR(data_producao,'DD')='31' THEN qtd ELSE 0 END) AS q31,
       MAX(CASE WHEN TO_CHAR(data_producao,'DD')='31' THEN status_op END) AS s31
  FROM com_producao
 GROUP BY grupo_nivel_1, desc_nivel_1, grupo_nivel_2, desc_nivel_2,
          grupo_nivel_3, desc_nivel_3, grupo_nivel_4, desc_nivel_4,
          codgrupoprod, descrgrupoprod, linha, codprod, referencia,
          descproduto, codtipologia, desctipologia, ativo, estmin, estmax,
          ad_set_producao, desc_set_producao, estoq_01, estoq_04
 ORDER BY grupo_nivel_1, grupo_nivel_2, grupo_nivel_3, grupo_nivel_4,
          codgrupoprod, codprod
</snk:query> 
<%
  List rows = pageContext.getAttribute("dados") == null ? null :
              (List) ((Map)pageContext.getAttribute("dados")).get("rows");
  int totalProdutos = rows == null ? 0 : rows.size();
  pageContext.setAttribute("totalProdutos", totalProdutos);
%>
<div class="dashboard cube-dashboard">
  <header class="topbar">
    <div>
      <div class="eyebrow">INTELIGÊNCIA INDUSTRIAL · ANÁLISE MULTIDIMENSIONAL</div>
      <h1>Cubo de Produção</h1>
      <p>Explore a produção por grupo, linha, setor, tipologia e produto.</p>
    </div>
    <div class="period-chip">ANO ${ANO} · MÊS ${MES}</div>
  </header>

  <section class="kpis">
    <article class="kpi"><span>Produtos na base</span><strong id="kpiProdutos">0</strong><small>Produtos com estrutura</small></article>
    <article class="kpi"><span>Total da medida</span><strong id="kpiProducao">0</strong><small>Conforme indicador selecionado</small></article>
    <article class="kpi"><span>Grupos exibidos</span><strong id="kpiGrupos">0</strong><small>Após aplicação dos filtros</small></article>
  </section>

  <section class="cube-controls">
    <div class="control">
      <label for="dimRow">Dimensão das linhas</label>
      <select id="dimRow">
        <option value="GRUPO_NIVEL_1">Grupo nível 1</option>
        <option value="GRUPO_NIVEL_2">Grupo nível 2</option>
        <option value="GRUPO_NIVEL_3">Grupo nível 3</option>
        <option value="GRUPO_NIVEL_4">Grupo nível 4</option>
        <option value="LINHA">Linha</option>
        <option value="DESC_SET_PRODUCAO">Setor de produção</option>
        <option value="DESCTIPOLOGIA">Tipologia</option>
        <option value="DESCPRODUTO">Produto</option>
      </select>
    </div>
    <div class="control">
      <label for="dimCol">Quebrar colunas por</label>
      <select id="dimCol">
        <option value="">Sem quebra (total)</option>
        <option value="LINHA">Linha</option>
        <option value="DESC_SET_PRODUCAO">Setor de produção</option>
        <option value="DESCTIPOLOGIA">Tipologia</option>
        <option value="ATIVO">Situação do produto</option>
      </select>
    </div>
    <div class="control">
      <label for="measure">Indicador / medida</label>
      <select id="measure">
        <option value="TOTAL_MES">Produção no mês</option>
        <option value="ESTOQ_01">Estoque (demais locais)</option>
        <option value="ESTOQ_04">Estoque local 2030000</option>
        <option value="Q01">Produção dia 01</option>\n        <option value="Q02">Produção dia 02</option>\n        <option value="Q03">Produção dia 03</option>\n        <option value="Q04">Produção dia 04</option>\n        <option value="Q05">Produção dia 05</option>\n        <option value="Q06">Produção dia 06</option>\n        <option value="Q07">Produção dia 07</option>\n        <option value="Q08">Produção dia 08</option>\n        <option value="Q09">Produção dia 09</option>\n        <option value="Q10">Produção dia 10</option>\n        <option value="Q11">Produção dia 11</option>\n        <option value="Q12">Produção dia 12</option>\n        <option value="Q13">Produção dia 13</option>\n        <option value="Q14">Produção dia 14</option>\n        <option value="Q15">Produção dia 15</option>\n        <option value="Q16">Produção dia 16</option>\n        <option value="Q17">Produção dia 17</option>\n        <option value="Q18">Produção dia 18</option>\n        <option value="Q19">Produção dia 19</option>\n        <option value="Q20">Produção dia 20</option>\n        <option value="Q21">Produção dia 21</option>\n        <option value="Q22">Produção dia 22</option>\n        <option value="Q23">Produção dia 23</option>\n        <option value="Q24">Produção dia 24</option>\n        <option value="Q25">Produção dia 25</option>\n        <option value="Q26">Produção dia 26</option>\n        <option value="Q27">Produção dia 27</option>\n        <option value="Q28">Produção dia 28</option>\n        <option value="Q29">Produção dia 29</option>\n        <option value="Q30">Produção dia 30</option>\n        <option value="Q31">Produção dia 31</option>\n      </select>
    </div>
    <div class="control search-control">
      <label for="search">Localizar produto / grupo</label>
      <input id="search" type="search" placeholder="Digite código, descrição ou referência">
    </div>
    <div class="control action-control">
      <label>&nbsp;</label>
      <button id="resetCube" type="button">Limpar análise</button>
    </div>
  </section>

  <section class="cube-summary">
    <div><span>Dimensão</span><strong id="summaryRow">Grupo nível 1</strong></div>
    <div><span>Medida</span><strong id="summaryMeasure">Produção no mês</strong></div>
    <div><span>Registros-base</span><strong id="summaryRows">0</strong></div>
  </section>

  <section class="table-card">
    <div class="table-heading">
      <div><h2 id="cubeTitle">Visão consolidada</h2><p>Clique em um grupo para filtrar os produtos correspondentes. Clique novamente em “Limpar análise” para remover o filtro.</p></div>
      <span class="count" id="cubeCount">0 linhas</span>
    </div>
    <div class="table-scroll cube-scroll">
      <table class="cube-table" id="cubeTable">
        <thead id="cubeHead"></thead>
        <tbody id="cubeBody"><tr><td class="empty-state">Carregando cubo...</td></tr></tbody>
        <tfoot id="cubeFoot"></tfoot>
      </table>
    </div>
  </section>

  <section class="table-card detail-card">
    <div class="table-heading">
      <div><h2>Detalhamento dos produtos</h2><p>Base analítica do agrupamento selecionado, incluindo estoques e produção diária.</p></div>
      <span class="count" id="detailCount">0 produtos</span>
    </div>
    <div class="table-scroll detail-scroll">
      <table class="detail-table">
        <thead><tr><th>Código</th><th>Referência</th><th>Produto</th><th>Linha</th><th>Setor</th><th>Tipologia</th><th>Estoque</th><th>Local 2030000</th><th>Produção mês</th></tr></thead>
        <tbody id="detailBody"></tbody>
      </table>
    </div>
  </section>
  <footer>Cubo de produção · Valores conforme apontamentos registrados no Sankhya.</footer>
</div>

<!-- Fonte única do cubo: resultado da consulta original, sem alteração das regras de negócio. -->
<table id="cubeSource" hidden>
<tbody>
<c:forEach items="${dados.rows}" var="r">
<tr
 data-grupo_nivel_1="<c:out value='${r.GRUPO_NIVEL_1}'/>" data-desc_nivel_1="<c:out value='${r.DESC_NIVEL_1}'/>"
 data-grupo_nivel_2="<c:out value='${r.GRUPO_NIVEL_2}'/>" data-desc_nivel_2="<c:out value='${r.DESC_NIVEL_2}'/>"
 data-grupo_nivel_3="<c:out value='${r.GRUPO_NIVEL_3}'/>" data-desc_nivel_3="<c:out value='${r.DESC_NIVEL_3}'/>"
 data-grupo_nivel_4="<c:out value='${r.GRUPO_NIVEL_4}'/>" data-desc_nivel_4="<c:out value='${r.DESC_NIVEL_4}'/>"
 data-linha="<c:out value='${r.LINHA}'/>" data-desc_set_producao="<c:out value='${r.DESC_SET_PRODUCAO}'/>"
 data-desctipologia="<c:out value='${r.DESCTIPOLOGIA}'/>" data-ativo="<c:out value='${r.ATIVO}'/>"
 data-codprod="<c:out value='${r.CODPROD}'/>" data-referencia="<c:out value='${r.REFERENCIA}'/>"
 data-descproduto="<c:out value='${r.DESCPRODUTO}'/>"
 data-estoq_01="<c:out value='${r.ESTOQ_01}'/>" data-estoq_04="<c:out value='${r.ESTOQ_04}'/>"
 data-total_mes="<c:out value='${r.TOTAL_MES}'/>"
 data-q01="<c:out value="${r.Q01}"/>" data-q02="<c:out value="${r.Q02}"/>" data-q03="<c:out value="${r.Q03}"/>" data-q04="<c:out value="${r.Q04}"/>" data-q05="<c:out value="${r.Q05}"/>" data-q06="<c:out value="${r.Q06}"/>" data-q07="<c:out value="${r.Q07}"/>" data-q08="<c:out value="${r.Q08}"/>" data-q09="<c:out value="${r.Q09}"/>" data-q10="<c:out value="${r.Q10}"/>" data-q11="<c:out value="${r.Q11}"/>" data-q12="<c:out value="${r.Q12}"/>" data-q13="<c:out value="${r.Q13}"/>" data-q14="<c:out value="${r.Q14}"/>" data-q15="<c:out value="${r.Q15}"/>" data-q16="<c:out value="${r.Q16}"/>" data-q17="<c:out value="${r.Q17}"/>" data-q18="<c:out value="${r.Q18}"/>" data-q19="<c:out value="${r.Q19}"/>" data-q20="<c:out value="${r.Q20}"/>" data-q21="<c:out value="${r.Q21}"/>" data-q22="<c:out value="${r.Q22}"/>" data-q23="<c:out value="${r.Q23}"/>" data-q24="<c:out value="${r.Q24}"/>" data-q25="<c:out value="${r.Q25}"/>" data-q26="<c:out value="${r.Q26}"/>" data-q27="<c:out value="${r.Q27}"/>" data-q28="<c:out value="${r.Q28}"/>" data-q29="<c:out value="${r.Q29}"/>" data-q30="<c:out value="${r.Q30}"/>" data-q31="<c:out value="${r.Q31}"/>"></tr>
</c:forEach>
</tbody></table>

<script>
(function(){
  "use strict";
  var source = document.querySelectorAll("#cubeSource tbody tr");
  var records = Array.prototype.map.call(source, function(tr){
    var d = tr.dataset, o = {};
    Object.keys(d).forEach(function(k){ o[k.toUpperCase()] = d[k]; });
    return o;
  });
  var labels = {
    GRUPO_NIVEL_1:"Grupo nível 1", GRUPO_NIVEL_2:"Grupo nível 2",
    GRUPO_NIVEL_3:"Grupo nível 3", GRUPO_NIVEL_4:"Grupo nível 4",
    LINHA:"Linha", DESC_SET_PRODUCAO:"Setor de produção",
    DESCTIPOLOGIA:"Tipologia", DESCPRODUTO:"Produto",
    ATIVO:"Situação do produto", TOTAL_MES:"Produção no mês",
    ESTOQ_01:"Estoque (demais locais)", ESTOQ_04:"Estoque local 2030000"
  };
  var state = { selected:null };
  var rowSelect=document.getElementById("dimRow"), colSelect=document.getElementById("dimCol");
  var measureSelect=document.getElementById("measure"), search=document.getElementById("search");
  function num(v){ var n=Number(String(v==null?"":v).replace(",", ".")); return isFinite(n)?n:0; }
  function val(r,k){ return (r[k] == null || r[k] === "") ? "Não informado" : String(r[k]); }
  function fmt(n){ return Number(n||0).toLocaleString("pt-BR",{maximumFractionDigits:2}); }
  function esc(s){ return String(s==null?"":s).replace(/[&<>"']/g,function(c){return {"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c];}); }
  function filtered(){
    var q=search.value.toLocaleLowerCase("pt-BR").trim();
    return records.filter(function(r){
      if(state.selected && val(r,rowSelect.value)!==state.selected) return false;
      if(!q) return true;
      return [r.CODPROD,r.REFERENCIA,r.DESCPRODUTO,r.GRUPO_NIVEL_1,r.GRUPO_NIVEL_2,r.GRUPO_NIVEL_3,r.GRUPO_NIVEL_4,r.LINHA,r.DESC_SET_PRODUCAO,r.DESCTIPOLOGIA].join(" ").toLocaleLowerCase("pt-BR").indexOf(q)>=0;
    });
  }
  function render(){
    var data=filtered(), rk=rowSelect.value, ck=colSelect.value, mk=measureSelect.value;
    var groups={}, columns={};
    data.forEach(function(r){
      var row=val(r,rk), col=ck?val(r,ck):"Total";
      columns[col]=true;
      if(!groups[row]) groups[row]={total:0,cols:{},count:0};
      if(!groups[row].cols[col]) groups[row].cols[col]=0;
      var n=num(r[mk.toUpperCase()]);
      groups[row].total+=n; groups[row].cols[col]+=n; groups[row].count++;
    });
    var colNames=Object.keys(columns).sort(function(a,b){return a.localeCompare(b,"pt-BR",{numeric:true});});
    if(!ck) colNames=["Total"];
    var rowNames=Object.keys(groups).sort(function(a,b){return a.localeCompare(b,"pt-BR",{numeric:true});});
    var grand=0, colTotals={}; colNames.forEach(function(c){colTotals[c]=0;});
    rowNames.forEach(function(r){grand+=groups[r].total; colNames.forEach(function(c){colTotals[c]+=groups[r].cols[c]||0;});});
    document.getElementById("cubeHead").innerHTML="<tr><th>"+esc(labels[rk]||rk)+"</th>"+colNames.map(function(c){return "<th>"+esc(c)+"</th>";}).join("")+"<th>Total</th><th>Itens</th></tr>";
    document.getElementById("cubeBody").innerHTML=rowNames.length?rowNames.map(function(r){
      return "<tr class='"+(state.selected===r?"selected":"")+"' data-group='"+esc(r)+"'><td><button class='group-link' type='button' title='Filtrar este grupo'>"+esc(r)+"</button></td>"+colNames.map(function(c){return "<td class='num'>"+fmt(groups[r].cols[c]||0)+"</td>";}).join("")+"<td class='num total'>"+fmt(groups[r].total)+"</td><td class='num'>"+groups[r].count+"</td></tr>";
    }).join(""):"<tr><td class='empty-state' colspan='"+(colNames.length+3)+"'>Nenhum registro para os filtros selecionados.</td></tr>";
    document.getElementById("cubeFoot").innerHTML="<tr><th>TOTAL GERAL</th>"+colNames.map(function(c){return "<th class='num'>"+fmt(colTotals[c])+"</th>";}).join("")+"<th class='num'>"+fmt(grand)+"</th><th class='num'>"+data.length+"</th></tr>";
    document.getElementById("cubeBody").querySelectorAll("tr[data-group]").forEach(function(tr){
      tr.addEventListener("click",function(){state.selected=state.selected===tr.dataset.group?null:tr.dataset.group;render();});
    });
    document.getElementById("kpiProdutos").textContent=fmt(data.length);
    document.getElementById("kpiProducao").textContent=fmt(grand);
    document.getElementById("kpiGrupos").textContent=fmt(rowNames.length);
    document.getElementById("summaryRow").textContent=labels[rk]||rk;
    document.getElementById("summaryMeasure").textContent=labels[mk]||("Produção dia "+mk.slice(1));
    document.getElementById("summaryRows").textContent=fmt(data.length);
    document.getElementById("cubeTitle").textContent=(labels[mk]||mk)+" por "+(labels[rk]||rk);
    document.getElementById("cubeCount").textContent=rowNames.length+" grupos";
    document.getElementById("detailCount").textContent=data.length+" produtos";
    document.getElementById("detailBody").innerHTML=data.slice().sort(function(a,b){return num(a.CODPROD)-num(b.CODPROD);}).map(function(r){
      return "<tr><td>"+esc(r.CODPROD)+"</td><td>"+esc(r.REFERENCIA)+"</td><td>"+esc(r.DESCPRODUTO)+"</td><td>"+esc(r.LINHA)+"</td><td>"+esc(r.DESC_SET_PRODUCAO)+"</td><td>"+esc(r.DESCTIPOLOGIA)+"</td><td class='num'>"+fmt(num(r.ESTOQ_01))+"</td><td class='num'>"+fmt(num(r.ESTOQ_04))+"</td><td class='num'>"+fmt(num(r.TOTAL_MES))+"</td></tr>";
    }).join("");
  }
  [rowSelect,colSelect,measureSelect].forEach(function(el){el.addEventListener("change",function(){state.selected=null;render();});});
  search.addEventListener("input",function(){state.selected=null;render();});
  document.getElementById("resetCube").addEventListener("click",function(){state.selected=null;search.value="";rowSelect.value="GRUPO_NIVEL_1";colSelect.value="";measureSelect.value="TOTAL_MES";render();});
  render();
})();
</script>
</body>
</html>
