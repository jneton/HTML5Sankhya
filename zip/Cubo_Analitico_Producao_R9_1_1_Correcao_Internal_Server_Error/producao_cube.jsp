<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html><html lang="pt-BR"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Cubo Analítico de Produção</title><snk:load/><style>
:root{font-family:Arial,Helvetica,sans-serif;color:#172235;background:#f3f6fa;font-size:14px}*{box-sizing:border-box}body{margin:0;background:#f3f6fa}.app{padding:18px;max-width:1800px;margin:auto}.header{display:flex;justify-content:space-between;align-items:center;gap:18px;margin-bottom:18px}.eyebrow{font-size:10px;font-weight:700;letter-spacing:1.5px;color:#54708f}.header h1{font-size:25px;margin:7px 0;color:#14243a}.header p,.section-head p{margin:0;color:#68788d}.period{background:#e6edf5;border:1px solid #d5dfeb;border-radius:20px;padding:9px 14px;color:#36516f;font-weight:700;white-space:nowrap}.kpis{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px;margin-bottom:14px}.kpis article,.panel{background:#fff;border:1px solid #e0e7ef;border-radius:10px;box-shadow:0 2px 8px rgba(20,40,70,.04)}.kpis article{padding:15px 17px}.kpis small{display:block;color:#718096;font-size:12px}.kpis strong{display:block;font-size:24px;margin-top:7px;color:#1d3554}.kpis strong.ok{color:#14804a}.kpis strong.error,.error-message{color:#b42318}.panel{padding:16px;margin-bottom:14px}.controls{display:grid;grid-template-columns:1fr 1fr 1fr 1.5fr auto;gap:12px;align-items:end}.control label{display:block;font-size:12px;font-weight:700;color:#52647a;margin-bottom:6px}.control select,.control input{width:100%;height:37px;border:1px solid #cdd7e3;border-radius:6px;background:#fff;padding:0 9px;color:#24364b}.actions{display:flex;gap:7px}button{height:37px;border:0;border-radius:6px;padding:0 13px;background:#1d5f9f;color:white;font-weight:700;cursor:pointer;white-space:nowrap}button:hover{filter:brightness(.95)}button.secondary{background:#e9eff5;color:#29445f}.section-head{display:flex;justify-content:space-between;align-items:center;margin-bottom:12px}.section-head h2{font-size:17px;margin:0 0 5px;color:#1d3554}.muted{font-size:12px;color:#74849a}.table-wrap{overflow:auto;max-width:100%;border:1px solid #e3e9f0;border-radius:7px}.pivot,.detail{border-collapse:collapse;width:100%;font-size:12px;white-space:nowrap}.pivot th,.pivot td,.detail th,.detail td{padding:9px 11px;border-bottom:1px solid #e8edf3;text-align:left}.pivot thead th,.detail thead th{background:#edf2f7;color:#344b65;font-weight:700;position:sticky;top:0}.pivot tfoot th{background:#e7eef6;color:#1b3858}.pivot tbody tr:hover,.detail tbody tr:hover{background:#f5f9fd}.pivot tbody tr.selected{background:#e5f1fc}.num{text-align:right!important;font-variant-numeric:tabular-nums}.total{font-weight:700;color:#1b426c}.row-link{height:auto;padding:0;background:none;color:#1d5f9f;text-align:left;font-weight:700}.row-link:hover{text-decoration:underline}.detail{min-width:1050px}.detail td:nth-child(3){max-width:300px;overflow:hidden;text-overflow:ellipsis}.detail-pagination{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;margin-top:10px}.detail-pagination .pager-actions{display:flex;align-items:center;gap:7px}.detail-pagination select{height:34px;border:1px solid #cdd7e3;border-radius:6px;background:#fff;padding:0 8px;color:#24364b}.detail-pagination button:disabled{opacity:.45;cursor:not-allowed}.detail-actions{display:flex;gap:7px;flex-wrap:wrap;margin-top:10px}footer{font-size:11px;color:#7b899b;padding:4px 2px 12px}@media(max-width:1100px){.controls{grid-template-columns:repeat(2,minmax(0,1fr))}.actions{grid-column:1/-1}.kpis{grid-template-columns:repeat(2,minmax(0,1fr))}}@media(max-width:650px){.app{padding:10px}.header{display:block}.period{display:inline-block;margin-top:10px}.controls{grid-template-columns:1fr}.kpis{gap:8px}.kpis article{padding:12px}.kpis strong{font-size:20px}}


.status-panel .section-head{align-items:flex-start}.status-actions{display:flex;gap:7px;flex-wrap:wrap}.status-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:10px}.status-card{border:1px solid #dce5ef;border-radius:8px;padding:11px 13px;background:#fbfdff}.status-card label{display:flex;align-items:center;gap:8px;font-weight:700;color:#29445f;cursor:pointer}.status-card input{width:16px;height:16px;accent-color:#1d5f9f}.status-card small{display:block;color:#74849a;margin:7px 0 3px}.status-card strong{font-size:19px;color:#1d3554;font-variant-numeric:tabular-nums}.status-card .status-sub{font-size:11px;color:#74849a;margin-top:3px}.status-notice{margin-top:9px;color:#64748b;font-size:12px}@media(max-width:650px){.status-grid{grid-template-columns:1fr}}
</style></head><body>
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
           pro.ativo, pro.ad_set_producao
      FROM tgfpro pro
      JOIN tgfgru gru ON gru.codgrupoprod = pro.codgrupoprod
      JOIN produtos_com_estrutura pce ON pce.codprod = pro.codprod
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
       fp.qtd_produzida,
       COUNT(*) OVER () AS total_registros,
       SUM(fp.qtd_produzida) OVER () AS total_produzido
  FROM fato_producao fp
  JOIN base b
    ON b.codprod = fp.codprod
 ORDER BY fp.data_producao, b.linha, b.codprod, fp.status_op
</snk:query>
<snk:query var="dimensao">
WITH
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

             WHEN substr(pro.codgrupoprod, 1, 3) = 401 THEN 'ACO'

             WHEN substr(pro.codgrupoprod, 1, 3) = 402 THEN

               CASE WHEN SUBSTR(TO_CHAR(pro.codgrupoprod, 'FM000000000'), 1, 5) = 40209

                    THEN 'SHW' ELSE 'APD' END

             WHEN substr(pro.codgrupoprod, 1, 3) = 403 THEN 'ALU'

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


     WHERE 1 = 1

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

               CASE WHEN SUBSTR(TO_CHAR(pb.codgrupoprod, 'FM000000000'), 1, 3) = 402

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

       b.estoq_04 AS estoque_local_2030000,

       COUNT(*) OVER () AS total_produtos,

       SUM(b.estoq_01) OVER () AS total_estoque_demais_locais,

       SUM(b.estoq_04) OVER () AS total_estoque_local_2030000

  FROM base b

 ORDER BY b.grupo_nivel_1, b.grupo_nivel_2, b.grupo_nivel_3,

          b.grupo_nivel_4, b.codprod
</snk:query>

<section style="margin:14px;padding:14px;background:#fff;border:2px solid #315f91;border-radius:8px;font:13px Arial,sans-serif;color:#172235">
  <h2 style="margin:0 0 8px">R5 · Diagnóstico direto das consultas Sankhya</h2>
  <p style="margin:4px 0 12px;color:#52647a">
    Esta área é renderizada pelo JSP/JSTL, sem depender do JavaScript do Cubo.
    Use os totais e as amostras para confirmar se as consultas FATO e DIM retornaram dados.
  </p>
  <div style="display:flex;gap:24px;flex-wrap:wrap;margin-bottom:12px">
    <div><b>Linhas FATO retornadas:</b> <span style="font-size:20px;color:#174f83">${fn:length(fato.rows)}</span></div>
    <div><b>Linhas DIM retornadas:</b> <span style="font-size:20px;color:#174f83">${fn:length(dimensao.rows)}</span></div>
  </div>
  <h3 style="margin:12px 0 6px">Amostra FATO (até 10 registros)</h3>
  <div style="overflow:auto;max-height:230px">
    <table border="1" cellpadding="5" cellspacing="0" style="border-collapse:collapse;width:100%;font-size:12px">
      <thead><tr><th>Data produção</th><th>Ano</th><th>Mês</th><th>Status OP</th><th>CODPROD</th><th>Qtd produzida</th></tr></thead>
      <tbody>
        <c:forEach items="${fato.rows}" var="r" varStatus="st">
          <c:if test="${st.index lt 10}">
            <tr><td><c:out value="${r.DATA_PRODUCAO}"/></td><td><c:out value="${r.ANO}"/></td><td><c:out value="${r.MES}"/></td><td><c:out value="${r.STATUS_OP}"/></td><td><c:out value="${r.CODPROD}"/></td><td><c:out value="${r.QTD_PRODUZIDA}"/></td></tr>
          </c:if>
        </c:forEach>
        <c:if test="${fn:length(fato.rows) eq 0}"><tr><td colspan="6" style="color:#b42318">A consulta FATO não retornou registros.</td></tr></c:if>
      </tbody>
    </table>
  </div>
  <h3 style="margin:12px 0 6px">Amostra DIM (até 10 produtos)</h3>
  <div style="overflow:auto;max-height:230px">
    <table border="1" cellpadding="5" cellspacing="0" style="border-collapse:collapse;width:100%;font-size:12px">
      <thead><tr><th>CODPROD</th><th>Descrição</th><th>Linha</th><th>Estoque demais locais</th><th>Estoque 2030000</th></tr></thead>
      <tbody>
        <c:forEach items="${dimensao.rows}" var="r" varStatus="st">
          <c:if test="${st.index lt 10}">
            <tr><td><c:out value="${r.CODPROD}"/></td><td><c:out value="${r.DESCPRODUTO}"/></td><td><c:out value="${r.LINHA}"/></td><td><c:out value="${r.ESTOQUE_DEMAIS_LOCAIS}"/></td><td><c:out value="${r.ESTOQUE_LOCAL_2030000}"/></td></tr>
          </c:if>
        </c:forEach>
        <c:if test="${fn:length(dimensao.rows) eq 0}"><tr><td colspan="5" style="color:#b42318">A consulta DIM não retornou registros.</td></tr></c:if>
      </tbody>
    </table>
  </div>
</section>

<div class="app">
<header class="header"><div><span class="eyebrow">INTELIGÊNCIA INDUSTRIAL · SANKHYA / ORACLE 19c</span><h1>Cubo Analítico de Produção – R9.1.1</h1><p>Integração de todos os grupos de produção (FATO) e produto/estoque (DIM), sem somar estoque por data ou status da OP.</p></div><div class="period">FATO: ano corrente · DIM: todos os grupos</div></header>
<section class="kpis"><article><small>Registros de produção</small><strong id="kpiFato">—</strong></article><article><small>Produtos na dimensão</small><strong id="kpiDim">—</strong></article><article><small>Total da análise</small><strong id="kpiTotal">—</strong></article><article><small>Validação</small><strong id="kpiStatus">Carregando</strong></article></section>
<div id="validationMessage" class="validation-message">Validando relacionamento entre FATO e DIM...</div>
<div id="queryDiagnostics" class="muted" style="margin:6px 0 10px">Aguardando leitura dos resultados das consultas...</div>
<section class="panel controls"><div class="control"><label for="rowDim">Dimensão nas linhas</label><select id="rowDim"></select></div><div class="control"><label for="colDim">Dimensão nas colunas</label><select id="colDim"></select></div><div class="control"><label for="measure">Medida</label><select id="measure"></select></div><div class="control"><label for="groupFilter">Grupo de produtos</label><select id="groupFilter"><option value="">Todos os grupos</option></select></div><div class="control"><label for="search">Pesquisar produto/grupo</label><input id="search" type="search" placeholder="Código, referência ou descrição"></div><div class="actions"><button id="apply">Atualizar análise</button><button class="secondary" id="clear">Limpar</button><button class="secondary" id="csv">Exportar CSV</button></div></section>
<section class="panel status-panel"><div class="section-head"><div><h2>Status das ordens de produção</h2><p>O filtro atua sobre as medidas da FATO. O estoque permanece como posição atual da DIM, independente do status da OP.</p></div><div class="status-actions"><button class="secondary" id="statusAll" type="button">Todos</button><button class="secondary" id="statusNone" type="button">Nenhum</button></div></div><div id="statusSummary" class="status-grid"><span class="muted">Carregando status da FATO...</span></div><div id="statusNotice" class="status-notice" aria-live="polite">Todos os status incluídos.</div></section>
<section class="panel"><div class="section-head"><div><h2 id="tableTitle">Análise consolidada</h2><p>Produção é apurada pela FATO. Medidas de estoque são apuradas diretamente pela DIM.</p></div><span id="resultCount" class="muted"></span></div><div class="table-wrap"><table class="pivot"><thead id="pivotHead"></thead><tbody id="pivotBody"><tr><td>Carregando dados...</td></tr></tbody><tfoot id="pivotFoot"></tfoot></table></div></section>
<section class="panel"><div class="section-head"><div><h2>Detalhamento por produto</h2><p>Estoque atual por produto e produção acumulada no período consultado.</p></div><span id="detailCount" class="muted"></span></div><div class="table-wrap"><table class="detail"><thead><tr><th>Código</th><th>Referência</th><th>Produto</th><th>Linha</th><th>Setor</th><th>Tipologia</th><th>Estoque demais locais</th><th>Estoque 2030000</th><th>Produção</th></tr></thead><tbody id="detailBody"></tbody></table></div><div class="detail-pagination"><span id="detailPageInfo" class="muted">Aguardando dados...</span><div class="pager-actions"><label class="muted" for="detailPageSize">Linhas por página</label><select id="detailPageSize"><option value="50">50</option><option value="100" selected>100</option><option value="250">250</option><option value="500">500</option></select><button class="secondary" id="detailPrev" type="button">Anterior</button><button class="secondary" id="detailNext" type="button">Próxima</button></div></div><div class="detail-actions"><button class="secondary" id="detailCsv" type="button">Exportar detalhamento completo (CSV)</button></div></section>
<footer>FATO e DIM são consultadas separadamente. Relacionamento pelo CODPROD. Estoque é uma posição atual e não é multiplicado pelas datas/status de produção.</footer></div>
<table id="fatoData" hidden><tbody>
<c:forEach items="${fato.rows}" var="r"><tr><td><c:out value="${r.DATA_PRODUCAO}"/></td><td><c:out value="${r.ANO}"/></td><td><c:out value="${r.MES_NUMERO}"/></td><td><c:out value="${r.MES}"/></td><td><c:out value="${r.DIA_SEMANA}"/></td><td><c:out value="${r.STATUS_OP}"/></td><td><c:out value="${r.CODPROD}"/></td><td><c:out value="${r.QTD_PRODUZIDA}"/></td></tr></c:forEach>
</tbody></table>
<table id="dimData" hidden><tbody>
<c:forEach items="${dimensao.rows}" var="r"><tr>
<td><c:out value="${r.GRUPO_NIVEL_1}"/></td><td><c:out value="${r.DESC_NIVEL_1}"/></td><td><c:out value="${r.GRUPO_NIVEL_2}"/></td><td><c:out value="${r.DESC_NIVEL_2}"/></td><td><c:out value="${r.GRUPO_NIVEL_3}"/></td><td><c:out value="${r.DESC_NIVEL_3}"/></td><td><c:out value="${r.GRUPO_NIVEL_4}"/></td><td><c:out value="${r.DESC_NIVEL_4}"/></td><td><c:out value="${r.CODGRUPOPROD}"/></td><td><c:out value="${r.DESCRGRUPOPROD}"/></td><td><c:out value="${r.LINHA}"/></td><td><c:out value="${r.COD_SETOR_PRODUCAO}"/></td><td><c:out value="${r.DESC_SET_PRODUCAO}"/></td><td><c:out value="${r.CODPROD}"/></td><td><c:out value="${r.REFERENCIA}"/></td><td><c:out value="${r.DESCPRODUTO}"/></td><td><c:out value="${r.CODTIPOLOGIA}"/></td><td><c:out value="${r.DESCTIPOLOGIA}"/></td><td><c:out value="${r.ATIVO}"/></td><td><c:out value="${r.ESTMIN}"/></td><td><c:out value="${r.ESTMAX}"/></td><td><c:out value="${r.ESTOQUE_DEMAIS_LOCAIS}"/></td><td><c:out value="${r.ESTOQUE_LOCAL_2030000}"/></td></tr></c:forEach>
</tbody></table>

<!-- R9.1.1: status filtrado no navegador; JSP e SQL baseados na R8.2 funcional -->
<script>
/* ===== Motor do Cubo ===== */
/* Cubo Analitico de Producao - motor independente
 * FATO: producao por CODPROD + DATA_PRODUCAO + STATUS_OP.
 * DIM: uma linha por CODPROD; estoque agregado exclusivamente a partir da DIM.
 */
(function (root) {
  'use strict';
  const DIMENSIONS = {
    ano:{label:'Ano',source:'fato',field:'ANO'}, mes:{label:'Mês',source:'fato',field:'MES'},
    mesNumero:{label:'Mês (número)',source:'fato',field:'MES_NUMERO'}, data:{label:'Data',source:'fato',field:'DATA_PRODUCAO'},
    diaSemana:{label:'Dia da semana',source:'fato',field:'DIA_SEMANA'}, status:{label:'Status da OP',source:'fato',field:'STATUS_OP'},
    linha:{label:'Linha',source:'dim',field:'LINHA'}, grupo1:{label:'Grupo nível 1',source:'dim',field:'GRUPO_NIVEL_1'},
    descGrupo1:{label:'Descrição grupo nível 1',source:'dim',field:'DESC_NIVEL_1'}, grupo2:{label:'Grupo nível 2',source:'dim',field:'GRUPO_NIVEL_2'},
    descGrupo2:{label:'Descrição grupo nível 2',source:'dim',field:'DESC_NIVEL_2'}, grupo3:{label:'Grupo nível 3',source:'dim',field:'GRUPO_NIVEL_3'},
    descGrupo3:{label:'Descrição grupo nível 3',source:'dim',field:'DESC_NIVEL_3'}, grupo4:{label:'Grupo nível 4',source:'dim',field:'GRUPO_NIVEL_4'},
    descGrupo4:{label:'Descrição grupo nível 4',source:'dim',field:'DESC_NIVEL_4'}, codGrupo:{label:'Código do grupo',source:'dim',field:'CODGRUPOPROD'},
    descGrupo:{label:'Descrição do grupo',source:'dim',field:'DESCRGRUPOPROD'}, setor:{label:'Setor de produção',source:'dim',field:'DESC_SET_PRODUCAO'},
    codSetor:{label:'Código do setor',source:'dim',field:'COD_SETOR_PRODUCAO'}, tipologia:{label:'Tipologia',source:'dim',field:'DESCTIPOLOGIA'},
    codTipologia:{label:'Código tipologia',source:'dim',field:'CODTIPOLOGIA'}, produto:{label:'Produto',source:'dim',field:'CODPROD'},
    referencia:{label:'Referência',source:'dim',field:'REFERENCIA'}, descricao:{label:'Descrição do produto',source:'dim',field:'DESCPRODUTO'},
    ativo:{label:'Produto ativo',source:'dim',field:'ATIVO'}
  };
  const MEASURES = {
    producao:{label:'Produção',source:'fato',field:'QTD_PRODUZIDA',aggregation:'sum'},
    produtosProduzidos:{label:'Produtos produzidos (distintos)',source:'fato',field:'CODPROD',aggregation:'countDistinct'},
    estoqueDemais:{label:'Estoque - demais locais',source:'dim',field:'ESTOQUE_DEMAIS_LOCAIS',aggregation:'sumByProduct'},
    estoque2030000:{label:'Estoque - local 2030000',source:'dim',field:'ESTOQUE_LOCAL_2030000',aggregation:'sumByProduct'},
    estoqueTotal:{label:'Estoque total',source:'dim',field:null,aggregation:'stockTotal'},
    estoqueMinimo:{label:'Estoque mínimo',source:'dim',field:'ESTMIN',aggregation:'sumByProduct'},
    estoqueMaximo:{label:'Estoque máximo',source:'dim',field:'ESTMAX',aggregation:'sumByProduct'}
  };
  const norm=v=>v===null||v===undefined||String(v).trim()===''?'(Não informado)':String(v).trim();
  const num=v=>{const n=Number(String(v??'0').replace(',','.'));return Number.isFinite(n)?n:0;};
  const dateKey=v=>{const s=String(v??'').trim();if(/^\d{2}\/\d{2}\/\d{4}$/.test(s)){const [d,m,y]=s.split('/');return `\${y}-\${m}-\${d}`;}return s.slice(0,10);};
  function validate(fato,dimensao){
    const errors=[],dimMap=new Map();
    if(!Array.isArray(fato)||!Array.isArray(dimensao))return {valid:false,errors:['FATO e DIM devem ser arrays.']};
    dimensao.forEach((d,i)=>{const k=norm(d.CODPROD);if(dimMap.has(k))errors.push(`CODPROD duplicado na DIM: \${k} (linhas \${dimMap.get(k)+1} e \${i+1}).`);else dimMap.set(k,i);});
    const keys=new Set(),missing=new Set();
    fato.forEach((f,i)=>{const p=norm(f.CODPROD);if(!dimMap.has(p))missing.add(p);const k=[p,dateKey(f.DATA_PRODUCAO),norm(f.STATUS_OP)].join('|');if(keys.has(k))errors.push(`Chave de grão repetida na FATO: \${k}.`);keys.add(k);if(!Number.isFinite(Number(String(f.QTD_PRODUZIDA??'').replace(',','.'))))errors.push(`FATO linha \${i+1}: QTD_PRODUZIDA não numérica.`);});
    if(missing.size)errors.push(`\${missing.size} produto(s) da FATO não encontrado(s) na DIM: \${[...missing].slice(0,15).join(', ')}\${missing.size>15?'...':''}`);
    return {valid:errors.length===0,errors,factRows:fato.length,dimensionRows:dimensao.length,distinctProducts:dimMap.size,factProducts:new Set(fato.map(f=>norm(f.CODPROD))).size,missingProducts:[...missing]};
  }
  function run(cfg){
    const fato=cfg.fato||[],dimensao=cfg.dimensao||[],rows=cfg.rows||['linha'],columns=cfg.columns||[],measures=cfg.measures||['producao'],filters=cfg.filters||{};
    const validation=validate(fato,dimensao);if(!validation.valid)throw new Error('Dados inconsistentes:\n'+validation.errors.slice(0,20).join('\n'));
    if(!rows.length&&!columns.length)throw new Error('Selecione ao menos uma dimensão.');if(!measures.length)throw new Error('Selecione ao menos uma medida.');
    [...rows,...columns].forEach(k=>{if(!DIMENSIONS[k])throw new Error(`Dimensão não reconhecida: \${k}`);});
    measures.forEach(m=>{if(!MEASURES[m])throw new Error(`Medida não reconhecida: \${m}`);});
    const stock=measures.some(m=>['sumByProduct','stockTotal'].includes(MEASURES[m].aggregation));
    if(stock&&[...rows,...columns].some(k=>DIMENSIONS[k].source==='fato'))throw new Error('Estoque é posição atual por produto. Remova dimensões temporais/status da FATO.');
    // Estoque percorre todas as linhas da DIM; produção percorre apenas a FATO.
    const sourceRows=stock?dimensao:fato, dimMap=new Map(dimensao.map(d=>[norm(d.CODPROD),d]));
    const groups=new Map(),colLabels=new Map();let accepted=0;
    sourceRows.forEach(rec=>{
      const d=stock?rec:dimMap.get(norm(rec.CODPROD));if(!d)return;
      const vals={};[...new Set([...rows,...columns])].forEach(k=>{const def=DIMENSIONS[k];vals[k]=norm((def.source==='fato'?rec:d)[def.field]);});
      const ok=Object.entries(filters).every(([k,sel])=>{if(sel==null||sel===''||(Array.isArray(sel)&&!sel.length))return true;const actual=vals[k]??norm((DIMENSIONS[k].source==='fato'?rec:d)[DIMENSIONS[k].field]);return Array.isArray(sel)?sel.map(String).includes(actual):actual===String(sel);});if(!ok)return;
      accepted++;const rk=rows.map(k=>vals[k]).join('¦')||'Geral',ck=columns.map(k=>vals[k]).join('¦')||'Total';
      if(!groups.has(rk))groups.set(rk,{key:rk,label:rows.map(k=>vals[k]).join(' / ')||'Geral',cells:new Map()});
      const g=groups.get(rk);if(!g.cells.has(ck))g.cells.set(ck,{key:ck,label:columns.map(k=>vals[k]).join(' / ')||'Total',values:{},products:new Set()});
      const c=g.cells.get(ck),product=norm(stock?rec.CODPROD:rec.CODPROD);c.products.add(product);
      measures.forEach(m=>{const def=MEASURES[m];if(def.aggregation==='sum')c.values[m]=(c.values[m]||0)+num(rec[def.field]);else if(def.aggregation==='countDistinct'){if(!c.values[m+'_set'])c.values[m+'_set']=new Set();c.values[m+'_set'].add(norm(rec[def.field]));}else{const amount=def.aggregation==='stockTotal'?num(d.ESTOQUE_DEMAIS_LOCAIS)+num(d.ESTOQUE_LOCAL_2030000):num(d[def.field]);c.values[m]=(c.values[m]||0)+amount;}});
    });
    const resultRows=[...groups.values()].sort((a,b)=>a.label.localeCompare(b.label,'pt-BR',{numeric:true}));
    resultRows.forEach(g=>g.cells.forEach(c=>{measures.forEach(m=>{if(MEASURES[m].aggregation==='countDistinct'){c.values[m]=c.values[m+'_set']?c.values[m+'_set'].size:0;delete c.values[m+'_set'];}if(c.values[m]===undefined)c.values[m]=0;});colLabels.set(c.key,c.label);}));
    const totals=Object.fromEntries(measures.map(m=>[m,0]));resultRows.forEach(g=>g.cells.forEach(c=>measures.forEach(m=>{totals[m]+=c.values[m]||0;})));
    return {rows:resultRows.map(g=>({key:g.key,label:g.label,cells:[...g.cells.values()].map(c=>({key:c.key,label:c.label,values:c.values}))})),columns:[...colLabels].map(([key,label])=>({key,label})),totals,measures,rowDimensions:rows,columnDimensions:columns,metadata:{acceptedRows:accepted,totalFactRows:fato.length,totalDimensionRows:dimensao.length,validation,source:stock?'DIM':'FATO'}};
  }
  root.CuboProducao={DIMENSIONS,MEASURES,validate,run};if(typeof module!=='undefined'&&module.exports)module.exports=root.CuboProducao;
})(typeof window!=='undefined'?window:globalThis);

</script>
<script>
/* ===== Interface do Cubo ===== */
(function(){
'use strict';
window.addEventListener('error',function(ev){
  var d=document.getElementById('queryDiagnostics');
  var s=document.getElementById('kpiStatus');
  var v=document.getElementById('validationMessage');
  var msg='Falha JavaScript: '+(ev.message||'erro não identificado')+
    (ev.filename?' ('+ev.filename.split('/').pop()+':'+ev.lineno+')':'');
  if(d)d.textContent=msg;
  if(s){s.textContent='Erro JavaScript';s.className='error';}
  if(v)v.textContent=msg;
});
var $=function(id){return document.getElementById(id);},engine=window.CuboProducao;
var factHeaders=['DATA_PRODUCAO','ANO','MES_NUMERO','MES','DIA_SEMANA','STATUS_OP','CODPROD','QTD_PRODUZIDA'];
var dimHeaders=['GRUPO_NIVEL_1','DESC_NIVEL_1','GRUPO_NIVEL_2','DESC_NIVEL_2','GRUPO_NIVEL_3','DESC_NIVEL_3','GRUPO_NIVEL_4','DESC_NIVEL_4','CODGRUPOPROD','DESCRGRUPOPROD','LINHA','COD_SETOR_PRODUCAO','DESC_SET_PRODUCAO','CODPROD','REFERENCIA','DESCPRODUTO','CODTIPOLOGIA','DESCTIPOLOGIA','ATIVO','ESTMIN','ESTMAX','ESTOQUE_DEMAIS_LOCAIS','ESTOQUE_LOCAL_2030000'];
function read(id,headers){
var table=$(id);
if(!table||!table.tBodies||!table.tBodies[0])throw new Error('Tabela de dados '+id+' não encontrada no HTML.');
return Array.prototype.map.call(table.tBodies[0].rows,function(tr){var o={};Array.prototype.forEach.call(tr.cells,function(td,i){o[headers[i]]=td.textContent.trim();});return o;});}
var fato=read('fatoData',factHeaders),dim=read('dimData',dimHeaders),dimDefs=engine.DIMENSIONS,measureDefs=engine.MEASURES,selected=null,lastRows=[];
var rowSel=$('rowDim'),colSel=$('colDim'),measureSel=$('measure'),groupSel=$('groupFilter');
var detailPage=0,detailRows=[],detailPageSize=100;
var statusSummary=$('statusSummary'),statusNotice=$('statusNotice'),selectedStatuses=new Set();
var statusValues=Array.from(new Set(fato.map(function(f){return String(f.STATUS_OP||'SEM STATUS').trim()||'SEM STATUS';}))).sort(function(a,b){return a.localeCompare(b,'pt-BR');});
statusValues.forEach(function(st){selectedStatuses.add(st);});
$('queryDiagnostics').textContent='JavaScript iniciado. Dados lidos do HTML — FATO: '+fato.length+' registros; DIM: '+dim.length+' produtos.';
function esc(v){return String(v==null?'':v).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function num(v){
var s=String(v==null?'0':v).trim();
if(s.indexOf(',')>=0)s=s.replace(/\./g,'').replace(',','.');
var n=Number(s);return Number.isFinite(n)?n:0;
}
function fmt(v){return num(v).toLocaleString('pt-BR',{maximumFractionDigits:2});}
function options(el,obj,first){el.innerHTML='';if(first){var o=document.createElement('option');o.value='';o.textContent=first;el.appendChild(o);}Object.keys(obj).forEach(function(k){var o=document.createElement('option');o.value=k;o.textContent=obj[k];el.appendChild(o);});}
var dimOptions={},measureOptions={};Object.keys(dimDefs).forEach(k=>dimOptions[k]=dimDefs[k].label);Object.keys(measureDefs).forEach(k=>measureOptions[k]=measureDefs[k].label);
options(rowSel,dimOptions);options(colSel,dimOptions,'Sem dimensão');options(measureSel,measureOptions);rowSel.value='linha';measureSel.value='producao';
// Lista os grupos existentes na DIM; o filtro atua simultaneamente sobre FATO e DIM.
var groupOptions={};dim.forEach(function(d){var code=String(d.GRUPO_NIVEL_1||'').trim();if(code&&!groupOptions[code])groupOptions[code]=code+' - '+String(d.DESC_NIVEL_1||'').trim();});
Object.keys(groupOptions).sort(function(a,b){return a.localeCompare(b,'pt-BR',{numeric:true});}).forEach(function(code){var o=document.createElement('option');o.value=code;o.textContent=groupOptions[code];groupSel.appendChild(o);});
function filtered(){
 var q=$('search').value.trim().toLocaleLowerCase('pt-BR'),g=groupSel.value;
 var eligible=dim.filter(function(d){var groupOk=!g||String(d.GRUPO_NIVEL_1||'').trim()===g;var textOk=!q||[d.CODPROD,d.REFERENCIA,d.DESCPRODUTO,d.LINHA,d.DESCRGRUPOPROD,d.DESC_NIVEL_1,d.DESC_NIVEL_2,d.DESC_NIVEL_3,d.DESC_NIVEL_4].join(' ').toLocaleLowerCase('pt-BR').includes(q);return groupOk&&textOk;});
 var ids=new Set(eligible.map(d=>String(d.CODPROD)));
 return {fato:fato.filter(f=>ids.has(String(f.CODPROD))),dim:eligible};
}
function selectedFactRows(rows){return rows.filter(function(f){return selectedStatuses.has(String(f.STATUS_OP||'SEM STATUS').trim()||'SEM STATUS');});}
function updateStatusSummary(rows){
 if(!statusSummary)return;var byStatus={};
 rows.forEach(function(f){var st=String(f.STATUS_OP||'SEM STATUS').trim()||'SEM STATUS';if(!byStatus[st])byStatus[st]={rows:0,qty:0,products:new Set()};byStatus[st].rows++;byStatus[st].qty+=num(f.QTD_PRODUZIDA);byStatus[st].products.add(String(f.CODPROD));});
 statusSummary.innerHTML=statusValues.map(function(st){var v=byStatus[st]||{rows:0,qty:0,products:new Set()},checked=selectedStatuses.has(st);return '<div class="status-card"><label><input type="checkbox" data-status="'+esc(st)+'" '+(checked?'checked':'')+'><span>'+esc(st)+'</span></label><small>'+fmt(v.rows)+' registros · '+fmt(v.products.size)+' produtos</small><strong>'+fmt(v.qty)+'</strong><div class="status-sub">Quantidade produzida</div></div>';}).join('')||'<span class="muted">A FATO não retornou status.</span>';
 Array.prototype.forEach.call(statusSummary.querySelectorAll('input[data-status]'),function(input){input.addEventListener('change',function(){var st=input.getAttribute('data-status');if(input.checked)selectedStatuses.add(st);else selectedStatuses.delete(st);selected=null;render();});});
 if(statusNotice)statusNotice.textContent=selectedStatuses.size===statusValues.length?'Todos os status incluídos.':selectedStatuses.size===0?'Nenhum status selecionado: produção zerada; estoque continua independente.':selectedStatuses.size+' de '+statusValues.length+' status selecionados.';
}
function render(){var data=filtered(),factSelected=selectedFactRows(data.fato),row=rowSel.value,cols=colSel.value?[colSel.value]:[],measure=measureSel.value,filters={};if(selected)filters[row]=selected;
try{updateStatusSummary(data.fato);var isStock=['sumByProduct','stockTotal'].includes(measureDefs[measure].aggregation);var factForMeasure=isStock?data.fato:factSelected;var result=engine.run({fato:factForMeasure,dimensao:data.dim,rows:[row],columns:cols,measures:[measure],filters:filters});lastRows=result.rows;var colNames=result.columns.length?result.columns:[{key:'Total',label:'Total'}];$('pivotHead').innerHTML='<tr><th>'+esc(dimDefs[row].label)+'</th>'+colNames.map(c=>'<th>'+esc(c.label)+'</th>').join('')+'<th>Total</th></tr>';
var colTotals={},grand=0;colNames.forEach(c=>colTotals[c.key]=0);$('pivotBody').innerHTML=result.rows.length?result.rows.map(r=>{var cells={};r.cells.forEach(c=>cells[c.key]=c.values[measure]||0);var total=0;colNames.forEach(c=>{total+=cells[c.key]||0;colTotals[c.key]+=cells[c.key]||0;});grand+=total;return '<tr data-label="'+esc(r.label)+'" class="'+(selected===r.label?'selected':'')+'"><td><button class="row-link" type="button">'+esc(r.label)+'</button></td>'+colNames.map(c=>'<td class="num">'+fmt(cells[c.key]||0)+'</td>').join('')+'<td class="num total">'+fmt(total)+'</td></tr>';}).join(''):'<tr><td colspan="'+(colNames.length+2)+'">Nenhum registro encontrado.</td></tr>';
$('pivotFoot').innerHTML='<tr><th>TOTAL GERAL</th>'+colNames.map(c=>'<th class="num">'+fmt(colTotals[c.key]||0)+'</th>').join('')+'<th class="num">'+fmt(grand)+'</th></tr>';
Array.prototype.forEach.call($('pivotBody').querySelectorAll('tr[data-label]'),tr=>tr.addEventListener('click',function(){selected=selected===tr.dataset.label?null:tr.dataset.label;render();}));
$('kpiFato').textContent=fmt(factSelected.length);$('kpiDim').textContent=fmt(data.dim.length);$('kpiTotal').textContent=fmt(grand);$('kpiStatus').textContent='Consistente';$('kpiStatus').className='ok';$('tableTitle').textContent=measureDefs[measure].label+' por '+dimDefs[row].label;$('resultCount').textContent=result.rows.length+' agrupamentos · fonte '+result.metadata.source;
var stock=['sumByProduct','stockTotal'].includes(measureDefs[measure].aggregation),products=stock?null:new Set(factSelected.map(f=>String(f.CODPROD)));var details=data.dim.filter(d=>!products||products.has(String(d.CODPROD)));if(selected)details=details.filter(d=>String(d[dimDefs[row].source==='dim'?dimDefs[row].field:'CODPROD'])===selected);
var prodTotals={};factSelected.forEach(f=>prodTotals[f.CODPROD]=(prodTotals[f.CODPROD]||0)+num(f.QTD_PRODUZIDA));detailRows=details.map(d=>({CODPROD:d.CODPROD,REFERENCIA:d.REFERENCIA,DESCPRODUTO:d.DESCPRODUTO,LINHA:d.LINHA,DESC_SET_PRODUCAO:d.DESC_SET_PRODUCAO,DESCTIPOLOGIA:d.DESCTIPOLOGIA,ESTOQUE_DEMAIS_LOCAIS:d.ESTOQUE_DEMAIS_LOCAIS,ESTOQUE_LOCAL_2030000:d.ESTOQUE_LOCAL_2030000,PRODUCAO:prodTotals[d.CODPROD]||0}));detailPageSize=Number($('detailPageSize').value)||100;var pages=Math.max(1,Math.ceil(detailRows.length/detailPageSize));detailPage=Math.min(detailPage,pages-1);var start=detailPage*detailPageSize,end=Math.min(start+detailPageSize,detailRows.length);$('detailBody').innerHTML=detailRows.slice(start,end).map(d=>'<tr><td>'+esc(d.CODPROD)+'</td><td>'+esc(d.REFERENCIA)+'</td><td>'+esc(d.DESCPRODUTO)+'</td><td>'+esc(d.LINHA)+'</td><td>'+esc(d.DESC_SET_PRODUCAO)+'</td><td>'+esc(d.DESCTIPOLOGIA)+'</td><td class="num">'+fmt(d.ESTOQUE_DEMAIS_LOCAIS)+'</td><td class="num">'+fmt(d.ESTOQUE_LOCAL_2030000)+'</td><td class="num">'+fmt(d.PRODUCAO)+'</td></tr>').join('');$('detailCount').textContent=detailRows.length+' produtos';$('detailPageInfo').textContent=detailRows.length?'Exibindo '+(start+1)+' a '+end+' de '+detailRows.length+' produtos · página '+(detailPage+1)+' de '+pages:'Nenhum produto encontrado.';$('detailPrev').disabled=detailPage<=0;$('detailNext').disabled=detailPage>=pages-1;
}catch(e){$('kpiStatus').textContent='Erro';$('kpiStatus').className='error';$('pivotBody').innerHTML='<tr><td class="error-message">'+esc(e.message)+'</td></tr>';$('kpiTotal').textContent='—';}}
$('statusAll').addEventListener('click',function(){statusValues.forEach(function(st){selectedStatuses.add(st);});selected=null;render();});
$('statusNone').addEventListener('click',function(){selectedStatuses.clear();selected=null;render();});
$('apply').addEventListener('click',function(){selected=null;render();});$('clear').addEventListener('click',function(){$('search').value='';groupSel.value='';rowSel.value='linha';colSel.value='';measureSel.value='producao';selected=null;render();});$('search').addEventListener('input',function(){selected=null;render();});[rowSel,colSel,measureSel,groupSel].forEach(el=>el.addEventListener('change',function(){selected=null;render();}));
$('csv').addEventListener('click',function(){var lines=[],head=[dimDefs[rowSel.value].label].concat(lastRows.length&&lastRows[0].cells.length?lastRows[0].cells.map(c=>c.label):['Total']);lines.push(head.map(csv).join(';'));lastRows.forEach(r=>{var m={};r.cells.forEach(c=>m[c.label]=c.values[measureSel.value]||0);lines.push([r.label].concat(head.slice(1).map(h=>m[h]||0)).map(csv).join(';'));});var blob=new Blob(['\ufeff'+lines.join('\r\n')],{type:'text/csv;charset=utf-8;'}),a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='cubo_producao.csv';a.click();URL.revokeObjectURL(a.href);});function csv(v){return '"'+String(v==null?'':v).replace(/"/g,'""')+'"';}
function downloadCsv(lines,name){var blob=new Blob(['\ufeff'+lines.join('\r\n')],{type:'text/csv;charset=utf-8;'}),url=URL.createObjectURL(blob),a=document.createElement('a');a.href=url;a.download=name;a.click();setTimeout(function(){URL.revokeObjectURL(url);},1000);}
$('detailPrev').addEventListener('click',function(){if(detailPage>0){detailPage--;render();}});$('detailNext').addEventListener('click',function(){var pages=Math.max(1,Math.ceil(detailRows.length/(Number($('detailPageSize').value)||100)));if(detailPage<pages-1){detailPage++;render();}});$('detailPageSize').addEventListener('change',function(){detailPage=0;render();});$('detailCsv').addEventListener('click',function(){var headers=['CODPROD','REFERENCIA','DESCPRODUTO','LINHA','DESC_SET_PRODUCAO','DESCTIPOLOGIA','ESTOQUE_DEMAIS_LOCAIS','ESTOQUE_LOCAL_2030000','PRODUCAO'];var lines=[headers.map(csv).join(';')];detailRows.forEach(function(r){lines.push(headers.map(function(h){return csv(r[h]);}).join(';'));});downloadCsv(lines,'cubo_producao_detalhamento_completo.csv');});
$('kpiFato').textContent=fmt(fato.length);$('kpiDim').textContent=fmt(dim.length);var check=engine.validate(fato,dim);if(!check.valid){$('kpiStatus').textContent='Inconsistente';$('kpiStatus').className='error';$('validationMessage').textContent=check.errors.slice(0,10).join(' | ');$('pivotBody').innerHTML='<tr><td class="error-message">'+esc(check.errors.slice(0,10).join(' | '))+'</td></tr>';return;}$('validationMessage').textContent='Relacionamento CODPROD validado: '+check.factProducts+' produtos da FATO encontrados na DIM. DIM com '+check.distinctProducts+' produtos distintos.';render();
})();

</script>
</body></html>