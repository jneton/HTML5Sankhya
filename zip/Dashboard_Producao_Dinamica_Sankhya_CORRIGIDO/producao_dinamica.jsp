<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Produção diária</title>
<link rel="stylesheet" href="${BASE_FOLDER}/css/producao.css">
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
  int totalProdutos = 0;
  double totalMes = 0;
  List<Double> totaisDia = new ArrayList<Double>();
  for (int d = 1; d <= 31; d++) totaisDia.add(0.0);
  List rows = pageContext.getAttribute("dados") == null ? null :
              (List) ((Map)pageContext.getAttribute("dados")).get("rows");
  if (rows != null) {
    totalProdutos = rows.size();
    for (Object obj : rows) {
      Map r = (Map)obj;
      Object v = r.get("TOTAL_MES");
      if (v instanceof Number) totalMes += ((Number)v).doubleValue();
      else if (v != null) try { totalMes += Double.parseDouble(v.toString()); } catch(Exception ignored) {}
      for (int d = 1; d <= 31; d++) {
        String key = "Q" + (d < 10 ? "0" : "") + d;
        Object dayValue = r.get(key);
        double n = 0;
        if (dayValue instanceof Number) n = ((Number)dayValue).doubleValue();
        else if (dayValue != null) try { n = Double.parseDouble(dayValue.toString()); } catch(Exception ignored) {}
        totaisDia.set(d - 1, totaisDia.get(d - 1) + n);
      }
    }
  }
  pageContext.setAttribute("totalProdutos", totalProdutos);
  pageContext.setAttribute("totalMes", totalMes);
  pageContext.setAttribute("totaisDia", totaisDia);
%>
<div class="dashboard">
  <header class="topbar">
    <div>
      <div class="eyebrow">INDICADORES INDUSTRIAIS</div>
      <h1>Produção diária</h1>
      <p>Visão mensal por produto, com apontamentos e situação das OPs.</p>
    </div>
    <div class="period-chip">ANO ${ANO} · MÊS ${MES}</div>
  </header>

  <section class="kpis">
    <article class="kpi"><span>Produtos listados</span><strong>${totalProdutos}</strong><small>Com estrutura de produção</small></article>
    <article class="kpi"><span>Produção no mês</span><strong><c:out value="${totalMes}"/></strong><small>Soma dos apontamentos</small></article>
    <article class="kpi"><span>Dias exibidos</span><strong>31</strong><small>Colunas diárias</small></article>
  </section>

  <section class="legend">
    <span><i class="dot produced"></i> Dia com produção</span>
    <span><i class="dot empty"></i> Sem produção</span>
    <span class="hint">Passe o mouse sobre a quantidade para consultar a situação da OP.</span>
  </section>

  <section class="table-card">
    <div class="table-heading">
      <div><h2>Detalhamento por produto</h2><p>As colunas dos dias permanecem alinhadas durante a rolagem.</p></div>
      <span class="count"><c:out value="${totalProdutos}"/> produtos</span>
    </div>
    <div class="table-scroll">
      <table class="production-table">
        <thead>
          <tr>
            <th class="fixed c-code">Cód. produto</th>
            <th class="fixed c-ref">Referência</th>
            <th class="fixed c-product">Produto</th>
            <th class="c-line">Linha</th>
            <th class="c-stock">Estoque</th>
            <th class="c-stock">Est. local 2030000</th>
            <c:forEach begin="1" end="31" var="d"><th class="day-head">${d < 10 ? '0' : ''}${d}</th></c:forEach>
            <th class="total-head">Total mês</th>
          </tr>
        </thead>
        <tbody>
          <c:forEach items="${dados.rows}" var="r">
            <tr>
              <td class="fixed c-code numeric"><c:out value="${r.CODPROD}"/></td>
              <td class="fixed c-ref"><c:out value="${r.REFERENCIA}"/></td>
              <td class="fixed c-product product-name" title="${r.DESCPRODUTO}"><c:out value="${r.DESCPRODUTO}"/></td>
              <td><span class="line-tag"><c:out value="${r.LINHA}"/></span></td>
              <td class="numeric"><c:out value="${r.ESTOQ_01}"/></td>
              <td class="numeric"><c:out value="${r.ESTOQ_04}"/></td>
              <c:forEach begin="1" end="31" var="d">
                <c:set var="dayKey" value="${d < 10 ? 'Q0' : 'Q'}${d}"/>
                <c:set var="statusKey" value="${d < 10 ? 'S0' : 'S'}${d}"/>
                <td class="day-cell ${r[dayKey] gt 0 ? 'has-value' : 'no-value'}"
                    title="${r[statusKey] == null ? 'Sem apontamento' : r[statusKey]}">
                  <c:if test="${r[dayKey] gt 0}"><c:out value="${r[dayKey]}"/></c:if>
                  <c:if test="${r[dayKey] == 0}"><span>·</span></c:if>
                </td>
              </c:forEach>
              <td class="total-cell numeric"><c:out value="${r.TOTAL_MES}"/></td>
            </tr>
          </c:forEach>
          <c:if test="${empty dados.rows}">
            <tr><td colspan="38" class="empty-state">Nenhum produto encontrado para os filtros selecionados.</td></tr>
          </c:if>
        </tbody>
        <tfoot>
          <tr>
            <th colspan="6">TOTAL GERAL</th>
            <c:forEach items="${totaisDia}" var="td"><th class="day-total"><c:out value="${td}"/></th></c:forEach>
            <th class="total-head"><c:out value="${totalMes}"/></th>
          </tr>
        </tfoot>
      </table>
    </div>
  </section>
  <footer>Dashboard de produção · Dados conforme apontamentos registrados no Sankhya.</footer>
</div>
</body>
</html>
