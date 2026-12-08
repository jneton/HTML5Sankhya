<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<%@ page import="java.util.*" %>
<%@ taglib uri="http://java.sun.com/jstl/core_rt" prefix="c" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<%
    /*
     * Os filtros são enviados em dois campos CSV via POST.
     * Isso evita parâmetros repetidos na URL do Gadget Sankhya.
     */
    boolean filtrosAplicados = "1".equals(request.getParameter("aplicar"));
    String ocCsvRecebido = request.getParameter("ocCsv");
    String sitCsvRecebido = request.getParameter("sitCsv");

    LinkedHashSet<String> ordensSelecionadas = new LinkedHashSet<String>();
    if (filtrosAplicados && ocCsvRecebido != null) {
        String[] valoresOc = ocCsvRecebido.split(",");
        for (String valor : valoresOc) {
            String item = valor == null ? "" : valor.trim();
            if (item.matches("[0-9]{1,10}")) ordensSelecionadas.add(item);
        }
    }

    String ocSql;
    if (!filtrosAplicados) {
        ocSql = "SELECT ordemcarga FROM tgford WHERE situacao = 'A' AND ordemcarga > 0";
    } else {
        StringBuilder listaOc = new StringBuilder();
        for (String valor : ordensSelecionadas) {
            if (listaOc.length() > 0) listaOc.append(',');
            listaOc.append(valor);
        }
        ocSql = listaOc.length() == 0 ? "NULL" : listaOc.toString();
    }

    LinkedHashSet<String> situacoesSelecionadas = new LinkedHashSet<String>();
    if (!filtrosAplicados) {
        situacoesSelecionadas.add("N");
        situacoesSelecionadas.add("S");
    } else if (sitCsvRecebido != null) {
        String[] valoresSit = sitCsvRecebido.split(",");
        for (String valor : valoresSit) {
            if ("N".equals(valor) || "S".equals(valor)) situacoesSelecionadas.add(valor);
        }
    }

    StringBuilder listaSit = new StringBuilder();
    for (String valor : situacoesSelecionadas) {
        if (listaSit.length() > 0) listaSit.append(',');
        listaSit.append("'").append(valor).append("'");
    }
    String sitSql = listaSit.length() == 0 ? "'__NENHUMA__'" : listaSit.toString();

    HashMap<String, Boolean> ocSelecionadas = new HashMap<String, Boolean>();
    for (String valor : ordensSelecionadas) ocSelecionadas.put(valor, Boolean.TRUE);

    request.setAttribute("ocSql", ocSql);
    request.setAttribute("sitSql", sitSql);
    request.setAttribute("ocSelecionadas", ocSelecionadas);
    request.setAttribute("ordensSelecionadas", ordensSelecionadas);
    request.setAttribute("situacoesSelecionadas", situacoesSelecionadas);
    request.setAttribute("filtrosAplicados", Boolean.valueOf(filtrosAplicados));
    request.setAttribute("selecionarTodasOc", Boolean.valueOf(!filtrosAplicados));
    request.setAttribute("situacaoNSelecionada", Boolean.valueOf(situacoesSelecionadas.contains("N")));
    request.setAttribute("situacaoSSelecionada", Boolean.valueOf(situacoesSelecionadas.contains("S")));
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Dashboard - Ordens de Carga</title>
  <link rel="stylesheet" type="text/css" href="${BASE_FOLDER}/css/dashboard.css">
  <snk:load/>
  <script>
    function marcarGrupo(nome, marcado) {
      var campos=document.querySelectorAll('input[name="'+nome+'"]');
      for(var i=0;i<campos.length;i++){if(nome!=='ocCheck'||campos[i].closest('.check-option').style.display!=='none')campos[i].checked=marcado;}
      atualizarContadores();
    }
    function atualizarContadores(){
      var oc=document.querySelectorAll('input[name="ocCheck"]:checked').length,sit=document.querySelectorAll('input[name="sitCheck"]:checked').length;
      var a=document.getElementById('contadorOc'),b=document.getElementById('contadorSit'),r=document.getElementById('resumoSelecao');
      if(a)a.textContent=oc+(oc===1?' selecionada':' selecionadas');if(b)b.textContent=sit+(sit===1?' selecionada':' selecionadas');
      if(r)r.textContent=oc+' ordem(ns) · '+sit+' situação(ões)';var topo=document.getElementById('resumoTopo');if(topo)topo.textContent=oc+' OC(s) selecionada(s) · '+sit+' situação(ões)';
    }
    function filtrarOrdens(){var termo=document.getElementById('buscarOc').value.toLocaleLowerCase(),itens=document.querySelectorAll('.oc-grid .check-option'),n=0;
      for(var i=0;i<itens.length;i++){var ok=itens[i].textContent.toLocaleLowerCase().indexOf(termo)>=0;itens[i].style.display=ok?'flex':'none';if(ok)n++;}
      document.getElementById('semOrdemEncontrada').style.display=n?'none':'block';}
    function abrirFiltros(){var m=document.getElementById('filtrosModal');if(!m)return;m.classList.add('is-open');m.setAttribute('aria-hidden','false');document.body.classList.add('modal-open');setTimeout(function(){var b=document.getElementById('buscarOc');if(b)b.focus();},40);}
    function fecharFiltros(){var m=document.getElementById('filtrosModal');if(!m)return;m.classList.remove('is-open');m.setAttribute('aria-hidden','true');document.body.classList.remove('modal-open');}
    function fecharFiltrosFora(e){if(e.target===document.getElementById('filtrosModal'))fecharFiltros();}
    window.addEventListener('keydown',function(e){if(e.key==='Escape')fecharFiltros();});
    window.addEventListener('DOMContentLoaded',function(){var c=document.querySelectorAll('input[name="ocCheck"],input[name="sitCheck"]');for(var i=0;i<c.length;i++)c[i].addEventListener('change',atualizarContadores);var b=document.getElementById('buscarOc');if(b)b.addEventListener('input',filtrarOrdens);atualizarContadores();});
    function validarFiltros(){var oc=document.querySelectorAll('input[name="ocCheck"]:checked'),sit=document.querySelectorAll('input[name="sitCheck"]:checked');
      if(!oc.length){alert('Selecione pelo menos uma Ordem de Carga.');return false;}if(!sit.length){alert('Selecione pelo menos uma Situação da Conferência.');return false;}
      var listaOc=[],listaSit=[];for(var i=0;i<oc.length;i++)listaOc.push(oc[i].value);for(var j=0;j<sit.length;j++)listaSit.push(sit[j].value);
      document.getElementById('ocCsv').value=listaOc.join(',');document.getElementById('sitCsv').value=listaSit.join(',');document.getElementById('aplicar').value='1';return true;}
    function formatarNumerosPtBR(){
      var tabela=document.querySelector('.result-table');
      if(!tabela || !tabela.tHead || !tabela.tBodies.length) return;
      var cabecalhos=tabela.tHead.rows[0].cells;
      var formatoMoeda=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2});
      var formatoQtd=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:0,maximumFractionDigits:4});
      function ehMoeda(nome){nome=nome.toUpperCase();return nome==='VLR.ITEM'||nome==='FRETE'||/^FRT_\d{2}$/.test(nome);}
      function ehQuantidade(nome){nome=nome.toUpperCase();return nome==='QTD PED OBS'||nome==='PENDENTE'||nome==='ESTOQUE'||nome==='EST.DEFEITO'||nome==='DIF +'||nome==='DIF -'||nome==='EST MINIMO'||nome==='ESTOQUE SA'||nome==='EST PINT'||/^QTD_\d{2}$/.test(nome)||/^MT3_\d{2}$/.test(nome);}
      for(var r=0;r<tabela.tBodies[0].rows.length;r++){
        var celulas=tabela.tBodies[0].rows[r].cells;
        for(var c=0;c<celulas.length&&c<cabecalhos.length;c++){
          var nome=(cabecalhos[c].textContent||'').trim();
          if(!ehMoeda(nome)&&!ehQuantidade(nome)) continue;
          var texto=(celulas[c].textContent||'').trim();
          if(!texto) continue;
          var numero=Number(texto.replace(/\s/g,'').replace(/\.(?=\d{3}(?:\D|$))/g,'').replace(',','.'));
          if(!Number.isFinite(numero)) continue;
          celulas[c].textContent=(ehMoeda(nome)?formatoMoeda:formatoQtd).format(numero);
          celulas[c].classList.add('numeric-ptbr');
        }
      }
    }
    window.addEventListener('DOMContentLoaded',formatarNumerosPtBR);
  </script>
</head>
<body>
<main class="dashboard">
  <header class="header">
    <div><h2>Ordens de Carga</h2><p>Posição dos produtos pendentes por ordem de carga</p></div>
    <div class="header-actions">
      <button type="button" class="open-filters-button" onclick="abrirFiltros()"><span aria-hidden="true">&#9776;</span> Filtros da consulta</button>
      <span id="resumoTopo" class="top-selection-summary">Nenhuma OC selecionada</span>
    </div>
  </header>

  <snk:query var="listaOrdens">
    SELECT TO_CHAR(ordemcarga) AS ordemcarga, roteiro,
           LPAD(TO_CHAR(ordemcarga, 'FM999999'), 6, ' ') || ' - ' || roteiro AS descricao
      FROM tgford
     WHERE situacao = 'A'
       AND ordemcarga > 0
     ORDER BY ordemcarga DESC
  </snk:query>

  <form method="post" accept-charset="UTF-8" class="filters-form" onsubmit="return validarFiltros();">
    <div id="filtrosModal" class="modal-backdrop" aria-hidden="true" onclick="fecharFiltrosFora(event)">
      <section class="filters-panel filters-dialog" role="dialog" aria-modal="true" aria-labelledby="tituloFiltros">
        <div class="filters-topline">
          <div class="filters-title"><span class="filters-title-icon">&#9776;</span><div><strong id="tituloFiltros">Filtros da consulta</strong><small>Selecione as ordens de carga e a situação da conferência</small></div></div>
          <button type="button" class="modal-close" aria-label="Fechar" onclick="fecharFiltros()">&times;</button>
        </div>
        <div class="filters-content">
          <section class="filter-card oc-card">
            <div class="filter-heading"><div class="filter-heading-main"><span class="filter-icon">&#128666;</span><strong>Ordens de Carga</strong></div><span id="contadorOc" class="counter">0 selecionadas</span></div>
            <div class="search-wrap"><span class="search-icon">&#128269;</span><input type="search" id="buscarOc" class="search-input" placeholder="Buscar por número da OC ou roteiro..." autocomplete="off"></div>
            <div class="filter-tools"><button type="button" class="link-button" onclick="marcarGrupo('ocCheck', true)">Selecionar todas</button><span class="tools-separator"></span><button type="button" class="link-button clear-button" onclick="marcarGrupo('ocCheck', false)">Limpar seleção</button></div>
            <div class="check-grid oc-grid"><c:forEach items="${listaOrdens.rows}" var="ocRow"><label class="check-option"><input type="checkbox" name="ocCheck" value="${ocRow.ORDEMCARGA}" <c:if test="${selecionarTodasOc or ocSelecionadas[ocRow.ORDEMCARGA]}">checked="checked"</c:if>><span><c:out value="${ocRow.DESCRICAO}"/></span></label></c:forEach><div id="semOrdemEncontrada" class="no-results" style="display:none">Nenhuma Ordem de Carga encontrada.</div></div>
          </section>
          <section class="filter-card status-card">
            <div class="filter-heading"><div class="filter-heading-main"><span class="filter-icon">&#10003;</span><strong>Situação da Conferência</strong></div><span id="contadorSit" class="counter">2 selecionadas</span></div>
            <div class="status-options">
              <label class="status-option"><input type="checkbox" name="sitCheck" value="N" <c:if test="${situacaoNSelecionada}">checked="checked"</c:if>><span class="status-check"></span><span class="status-copy"><strong>Aberto</strong><small>Conferência pendente</small></span></label>
              <label class="status-option"><input type="checkbox" name="sitCheck" value="S" <c:if test="${situacaoSSelecionada}">checked="checked"</c:if>><span class="status-check"></span><span class="status-copy"><strong>Concluída</strong><small>Conferência finalizada</small></span></label>
            </div>
          </section>
        </div>
        <div class="filter-actions">
          <button type="submit" class="primary-button"><span class="refresh-icon">&#8635;</span> Aplicar filtros</button>
          <button type="button" class="secondary-button" onclick="fecharFiltros()">Cancelar</button>
          <span class="summary-divider"></span><span id="resumoSelecao" class="selection-summary">0 ordens · 2 situações</span>
        </div>
      </section>
    </div>
    <input type="hidden" id="aplicar" name="aplicar" value="">
    <input type="hidden" id="ocCsv" name="ocCsv" value="">
    <input type="hidden" id="sitCsv" name="sitCsv" value="">
  </form>

  <c:choose>
    <c:when test="${filtrosAplicados and (empty ordensSelecionadas or empty situacoesSelecionadas)}">
      <section class="empty-state"><strong>Filtros incompletos.</strong><p>Selecione ao menos uma Ordem de Carga e uma Situação da Conferência.</p></section>
    </c:when>
    <c:otherwise>
      <c:catch var="erroConsulta">
      <snk:query var="dados">
WITH ordens_carga AS
(
    SELECT ordemcarga,
           ROW_NUMBER() OVER (ORDER BY ordemcarga) AS sequencia
      FROM
      (
          SELECT DISTINCT cab.ordemcarga
            FROM tgfcab cab
            JOIN tgfite ite
              ON ite.nunota = cab.nunota
            LEFT JOIN tgford ord
              ON ord.ordemcarga = cab.ordemcarga
           WHERE cab.tipmov = 'P'
             AND cab.pendente = 'S'
             AND ite.pendente = 'S'
             AND cab.ordemcarga IN (${ocSql})
             AND COALESCE(ord.ad_formconc, 'N') IN (${sitSql})
             AND cab.ordemcarga IS NOT NULL
      )
),
estoque_disponivel AS
(
    SELECT est.codprod,
           SUM(COALESCE(est.estoque, 0)) AS estoque
      FROM tgfest est
     WHERE est.codparc = 0
       AND est.codlocal <> 2030000
     GROUP BY est.codprod
),
estoque_definido AS
(
    SELECT est.codprod,
           SUM(COALESCE(est.estoque, 0)) AS estoque_def
      FROM tgfest est
     WHERE est.codparc = 0
       AND est.codlocal = 2030000
     GROUP BY est.codprod
),
estoque_produtos_sa AS
(
    SELECT est.codprod,
           SUM(est.estoque) AS estoque_sa
      FROM tgfest est
     WHERE est.codlocal = 2010000
     GROUP BY est.codprod
),
produtos_sa_base AS
(
    SELECT pro.codprod,
           pro.ad_cod_prod_sa AS cod_sa_1,
           sa1.descrprod || sa1.compldesc AS descricao_sa_1,
           SUBSTR(sa1.codgrupoprod, 1, 3) AS grupo_sa_1,
           pro_sa.ad_cod_prod_sa AS cod_sa_2,
           sa2.descrprod || sa2.compldesc AS descricao_sa_2,
           SUBSTR(sa2.codgrupoprod, 1, 3) AS grupo_sa_2
      FROM tgfpro pro
      LEFT JOIN tgfpro pro_sa
        ON pro_sa.codprod = pro.ad_cod_prod_sa
      LEFT JOIN tgfpro sa1
        ON sa1.codprod = pro.ad_cod_prod_sa
      LEFT JOIN tgfpro sa2
        ON sa2.codprod = pro_sa.ad_cod_prod_sa
     WHERE SUBSTR(pro.codgrupoprod, 1, 1) = '4'
),
produtos_sa_normalizados AS
(
    SELECT codprod,
           CASE WHEN grupo_sa_1 = '301' THEN NULL ELSE cod_sa_1 END AS codpro_pint,
           CASE WHEN grupo_sa_1 = '301' THEN NULL ELSE descricao_sa_1 END AS descricao_pint,
           CASE WHEN grupo_sa_1 = '301' THEN descricao_sa_1 ELSE descricao_sa_2 END AS descricao_sa,
           CASE WHEN grupo_sa_1 = '301' THEN cod_sa_1 ELSE cod_sa_2 END AS codpro_sa
      FROM produtos_sa_base
),
produtos_sa AS
(
    SELECT ps.codprod,
           ps.codpro_sa,
           COALESCE(es_sa.estoque_sa, 0) AS estsa,
           ps.codpro_pint,
           es_pint.estoque_sa AS estpint
      FROM produtos_sa_normalizados ps
      LEFT JOIN estoque_produtos_sa es_sa
        ON es_sa.codprod = ps.codpro_sa
      LEFT JOIN estoque_produtos_sa es_pint
        ON es_pint.codprod = ps.codpro_pint
     WHERE (ps.codpro_sa + ps.codpro_sa) IS NOT NULL
),
itens_ordem_carga AS
(
    SELECT ite.codprod,
           prod_sa.codpro_sa,
           prod_sa.estsa,
           prod_sa.codpro_pint,
           prod_sa.estpint,
           (ite.qtdneg - ite.qtdentregue - ite.qtdconferida) AS qtd_pendente,
           ordem.sequencia,
           cab.ordemcarga,
           ite.ad_vlrunitfrete * (ite.qtdneg - ite.qtdentregue - ite.qtdconferida) AS valor_frete,
           pro.m3 * (ite.qtdneg - ite.qtdentregue - ite.qtdconferida) AS volume_m3
      FROM tgfcab cab
      JOIN tgfite ite
        ON ite.nunota = cab.nunota
      JOIN tgfpro pro
        ON pro.codprod = ite.codprod
      JOIN ordens_carga ordem
        ON ordem.ordemcarga = cab.ordemcarga
      LEFT JOIN produtos_sa prod_sa
        ON prod_sa.codprod = ite.codprod
     WHERE cab.tipmov = 'P'
       AND ite.pendente = 'S'
       AND cab.pendente = 'S'
),
ordens_por_produto AS
(
    SELECT codprod,
           codpro_sa,
           estsa,
           codpro_pint,
           estpint,
         "A01_OCA" AS oca_01,
         "A01_QTD" AS qtd_01,
         "A01_FRT" AS frt_01,
         "A01_MT3" AS mt3_01,
         "A02_OCA" AS oca_02,
         "A02_QTD" AS qtd_02,
         "A02_FRT" AS frt_02,
         "A02_MT3" AS mt3_02,
         "A03_OCA" AS oca_03,
         "A03_QTD" AS qtd_03,
         "A03_FRT" AS frt_03,
         "A03_MT3" AS mt3_03,
         "A04_OCA" AS oca_04,
         "A04_QTD" AS qtd_04,
         "A04_FRT" AS frt_04,
         "A04_MT3" AS mt3_04,
         "A05_OCA" AS oca_05,
         "A05_QTD" AS qtd_05,
         "A05_FRT" AS frt_05,
         "A05_MT3" AS mt3_05,
         "A06_OCA" AS oca_06,
         "A06_QTD" AS qtd_06,
         "A06_FRT" AS frt_06,
         "A06_MT3" AS mt3_06,
         "A07_OCA" AS oca_07,
         "A07_QTD" AS qtd_07,
         "A07_FRT" AS frt_07,
         "A07_MT3" AS mt3_07,
         "A08_OCA" AS oca_08,
         "A08_QTD" AS qtd_08,
         "A08_FRT" AS frt_08,
         "A08_MT3" AS mt3_08,
         "A09_OCA" AS oca_09,
         "A09_QTD" AS qtd_09,
         "A09_FRT" AS frt_09,
         "A09_MT3" AS mt3_09,
         "A10_OCA" AS oca_10,
         "A10_QTD" AS qtd_10,
         "A10_FRT" AS frt_10,
         "A10_MT3" AS mt3_10,
         "A11_OCA" AS oca_11,
         "A11_QTD" AS qtd_11,
         "A11_FRT" AS frt_11,
         "A11_MT3" AS mt3_11,
         "A12_OCA" AS oca_12,
         "A12_QTD" AS qtd_12,
         "A12_FRT" AS frt_12,
         "A12_MT3" AS mt3_12,
         "A13_OCA" AS oca_13,
         "A13_QTD" AS qtd_13,
         "A13_FRT" AS frt_13,
         "A13_MT3" AS mt3_13,
         "A14_OCA" AS oca_14,
         "A14_QTD" AS qtd_14,
         "A14_FRT" AS frt_14,
         "A14_MT3" AS mt3_14,
         "A15_OCA" AS oca_15,
         "A15_QTD" AS qtd_15,
         "A15_FRT" AS frt_15,
         "A15_MT3" AS mt3_15,
         "A16_OCA" AS oca_16,
         "A16_QTD" AS qtd_16,
         "A16_FRT" AS frt_16,
         "A16_MT3" AS mt3_16,
         "A17_OCA" AS oca_17,
         "A17_QTD" AS qtd_17,
         "A17_FRT" AS frt_17,
         "A17_MT3" AS mt3_17,
         "A18_OCA" AS oca_18,
         "A18_QTD" AS qtd_18,
         "A18_FRT" AS frt_18,
         "A18_MT3" AS mt3_18,
         "A19_OCA" AS oca_19,
         "A19_QTD" AS qtd_19,
         "A19_FRT" AS frt_19,
         "A19_MT3" AS mt3_19,
         "A20_OCA" AS oca_20,
         "A20_QTD" AS qtd_20,
         "A20_FRT" AS frt_20,
         "A20_MT3" AS mt3_20,
         "A21_OCA" AS oca_21,
         "A21_QTD" AS qtd_21,
         "A21_FRT" AS frt_21,
         "A21_MT3" AS mt3_21,
         "A22_OCA" AS oca_22,
         "A22_QTD" AS qtd_22,
         "A22_FRT" AS frt_22,
         "A22_MT3" AS mt3_22,
         "A23_OCA" AS oca_23,
         "A23_QTD" AS qtd_23,
         "A23_FRT" AS frt_23,
         "A23_MT3" AS mt3_23,
         "A24_OCA" AS oca_24,
         "A24_QTD" AS qtd_24,
         "A24_FRT" AS frt_24,
         "A24_MT3" AS mt3_24,
         "A25_OCA" AS oca_25,
         "A25_QTD" AS qtd_25,
         "A25_FRT" AS frt_25,
         "A25_MT3" AS mt3_25,
         "A26_OCA" AS oca_26,
         "A26_QTD" AS qtd_26,
         "A26_FRT" AS frt_26,
         "A26_MT3" AS mt3_26,
         "A27_OCA" AS oca_27,
         "A27_QTD" AS qtd_27,
         "A27_FRT" AS frt_27,
         "A27_MT3" AS mt3_27,
         "A28_OCA" AS oca_28,
         "A28_QTD" AS qtd_28,
         "A28_FRT" AS frt_28,
         "A28_MT3" AS mt3_28,
         "A29_OCA" AS oca_29,
         "A29_QTD" AS qtd_29,
         "A29_FRT" AS frt_29,
         "A29_MT3" AS mt3_29,
         "A30_OCA" AS oca_30,
         "A30_QTD" AS qtd_30,
         "A30_FRT" AS frt_30,
         "A30_MT3" AS mt3_30
      FROM
      (
          SELECT codprod,
                 codpro_sa,
                 estsa,
                 codpro_pint,
                 estpint,
                 sequencia,
                 ordemcarga,
                 qtd_pendente,
                 valor_frete,
                 volume_m3
            FROM itens_ordem_carga
      )
      PIVOT
      (
          MAX(ordemcarga) AS oca,
           SUM(qtd_pendente) AS qtd,
           SUM(valor_frete) AS frt,
           SUM(volume_m3) AS mt3
          FOR sequencia IN (01 AS a01, 02 AS a02, 03 AS a03, 04 AS a04, 05 AS a05, 06 AS a06, 07 AS a07, 08 AS a08, 09 AS a09, 10 AS a10, 11 AS a11, 12 AS a12, 13 AS a13, 14 AS a14, 15 AS a15, 16 AS a16, 17 AS a17, 18 AS a18, 19 AS a19, 20 AS a20, 21 AS a21, 22 AS a22, 23 AS a23, 24 AS a24, 25 AS a25, 26 AS a26, 27 AS a27, 28 AS a28, 29 AS a29, 30 AS a30)
      )
),
pedidos_com_observacao_qtd AS
(
    SELECT ite.codprod,
           COUNT(DISTINCT ite.nunota) AS qtdpedobs
      FROM tgfite ite
      JOIN tgfcab cab
        ON cab.nunota = ite.nunota
     WHERE ite.observacao IS NOT NULL
       AND cab.ordemcarga IN (${ocSql})
     GROUP BY ite.codprod
),
pedidos_com_observacao_num AS
(
    SELECT dados.codprod,
           dados.ordemcarga,
           dados.nunota,
           ROW_NUMBER() OVER
           (
               PARTITION BY dados.codprod
               ORDER BY dados.nunota, dados.ordemcarga
           ) AS sequencia
      FROM
      (
          SELECT DISTINCT ite.codprod,
                          cab.ordemcarga,
                          ite.nunota
            FROM tgfite ite
            JOIN tgfcab cab
              ON cab.nunota = ite.nunota
           WHERE ite.observacao IS NOT NULL
             AND cab.ordemcarga > 0
             AND cab.ordemcarga IN (${ocSql})
      ) dados
),
pedidos_com_observacao_pivot AS
(
    SELECT codprod,
           p01_nunota, p01_ordemcarga,
           p02_nunota, p02_ordemcarga,
           p03_nunota, p03_ordemcarga,
           p04_nunota, p04_ordemcarga,
           p05_nunota, p05_ordemcarga,
           p06_nunota, p06_ordemcarga,
           p07_nunota, p07_ordemcarga,
           p08_nunota, p08_ordemcarga,
           p09_nunota, p09_ordemcarga,
           p10_nunota, p10_ordemcarga,
           p11_nunota, p11_ordemcarga,
           p12_nunota, p12_ordemcarga,
           p13_nunota, p13_ordemcarga,
           p14_nunota, p14_ordemcarga,
           p15_nunota, p15_ordemcarga,
           p16_nunota, p16_ordemcarga,
           p17_nunota, p17_ordemcarga,
           p18_nunota, p18_ordemcarga,
           p19_nunota, p19_ordemcarga,
           p20_nunota, p20_ordemcarga
      FROM pedidos_com_observacao_num
      PIVOT
      (
          MAX(nunota) AS nunota,
          MAX(ordemcarga) AS ordemcarga
          FOR sequencia IN (1 AS p01, 2 AS p02, 3 AS p03, 4 AS p04, 5 AS p05, 6 AS p06, 7 AS p07, 8 AS p08, 9 AS p09, 10 AS p10, 11 AS p11, 12 AS p12, 13 AS p13, 14 AS p14, 15 AS p15, 16 AS p16, 17 AS p17, 18 AS p18, 19 AS p19, 20 AS p20)
      )
),
pedidos_com_observacao_texto AS
(
    SELECT codprod,
           p01_nunota,
           p02_nunota,
           p03_nunota,
           p04_nunota,
           p05_nunota,
           p06_nunota,
           p07_nunota,
           p08_nunota,
           p09_nunota,
           p10_nunota,
           p11_nunota,
           p12_nunota,
           p13_nunota,
           p14_nunota,
           p15_nunota,
           p16_nunota,
           p17_nunota,
           p18_nunota,
           p19_nunota,
           p20_nunota,
           RTRIM(
               CASE WHEN p01_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p01_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p01_nunota) || ', ' END ||
               CASE WHEN p02_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p02_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p02_nunota) || ', ' END ||
               CASE WHEN p03_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p03_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p03_nunota) || ', ' END ||
               CASE WHEN p04_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p04_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p04_nunota) || ', ' END ||
               CASE WHEN p05_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p05_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p05_nunota) || ', ' END ||
               CASE WHEN p06_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p06_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p06_nunota) || ', ' END ||
               CASE WHEN p07_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p07_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p07_nunota) || ', ' END ||
               CASE WHEN p08_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p08_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p08_nunota) || ', ' END ||
               CASE WHEN p09_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p09_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p09_nunota) || ', ' END ||
               CASE WHEN p10_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p10_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p10_nunota) || ', ' END ||
               CASE WHEN p11_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p11_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p11_nunota) || ', ' END ||
               CASE WHEN p12_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p12_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p12_nunota) || ', ' END ||
               CASE WHEN p13_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p13_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p13_nunota) || ', ' END ||
               CASE WHEN p14_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p14_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p14_nunota) || ', ' END ||
               CASE WHEN p15_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p15_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p15_nunota) || ', ' END ||
               CASE WHEN p16_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p16_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p16_nunota) || ', ' END ||
               CASE WHEN p17_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p17_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p17_nunota) || ', ' END ||
               CASE WHEN p18_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p18_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p18_nunota) || ', ' END ||
               CASE WHEN p19_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p19_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p19_nunota) || ', ' END ||
               CASE WHEN p20_nunota IS NOT NULL THEN 'OC: ' || TO_CHAR(p20_ordemcarga, 'FM999999') || ' Ped: ' || TO_CHAR(p20_nunota) || ', ' END,
               ', '
           ) AS pedcomobs
      FROM pedidos_com_observacao_pivot
),
resumo_produto AS
(
    SELECT TO_CHAR(LPAD(gru.codgrupoprod, 10, 0), 'FM00G00G00G000') AS codgrupoprod,
           gru.descrgrupoprod,
           ite.codprod,
           pro.descrprod,
           obs_qtd.qtdpedobs,
           obs_txt.pedcomobs,
           obs_txt.p01_nunota,
         obs_txt.p02_nunota,
         obs_txt.p03_nunota,
         obs_txt.p04_nunota,
         obs_txt.p05_nunota,
         obs_txt.p06_nunota,
         obs_txt.p07_nunota,
         obs_txt.p08_nunota,
         obs_txt.p09_nunota,
         obs_txt.p10_nunota,
         obs_txt.p11_nunota,
         obs_txt.p12_nunota,
         obs_txt.p13_nunota,
         obs_txt.p14_nunota,
         obs_txt.p15_nunota,
         obs_txt.p16_nunota,
         obs_txt.p17_nunota,
         obs_txt.p18_nunota,
         obs_txt.p19_nunota,
         obs_txt.p20_nunota,
           pro.marca,
           oc.codpro_sa,
           oc.estsa,
           oc.codpro_pint,
           oc.estpint,
           SUM(ite.qtdneg - ite.qtdentregue - ite.qtdconferida) AS pendente,
           COALESCE(est.estoque, 0) AS estoque,
           COALESCE(est_def.estoque_def, 0) AS estoque_def,
           COALESCE(est.estoque, 0) -
               COALESCE(SUM(ite.qtdneg - ite.qtdentregue - ite.qtdconferida), 0) AS dif,
           CASE
               WHEN COALESCE(est.estoque, 0) -
                    COALESCE(SUM(ite.qtdneg - ite.qtdentregue - ite.qtdconferida), 0) > 0
               THEN 'Sobrando'
               ELSE 'Faltando'
           END AS situacao,
           SUM((ite.qtdneg - ite.qtdentregue - ite.qtdconferida) *
               (ite.ad_vlrliq / ite.qtdneg)) AS vlttot,
           SUM((ite.qtdneg - ite.qtdentregue - ite.qtdconferida) *
               ite.ad_vlrunitfrete) AS frete,
           COALESCE(pro.estmin, 0) AS estmin,
           CASE
               WHEN COALESCE(est.estoque, 0) -
                    COALESCE(SUM(ite.qtdneg - ite.qtdentregue - ite.qtdconferida), 0) <= 0
               THEN 'RED'
               WHEN COALESCE(est.estoque, 0) -
                    COALESCE(SUM(ite.qtdneg - ite.qtdentregue - ite.qtdconferida), 0) <= pro.estmin
               THEN 'YELLOW'
               ELSE 'BLUE'
           END AS farol,
           oc.oca_01 AS oca_01,
         oc.qtd_01 AS qtd_01,
         oc.frt_01 AS frt_01,
         oc.mt3_01 AS mt3_01,
         oc.oca_02 AS oca_02,
         oc.qtd_02 AS qtd_02,
         oc.frt_02 AS frt_02,
         oc.mt3_02 AS mt3_02,
         oc.oca_03 AS oca_03,
         oc.qtd_03 AS qtd_03,
         oc.frt_03 AS frt_03,
         oc.mt3_03 AS mt3_03,
         oc.oca_04 AS oca_04,
         oc.qtd_04 AS qtd_04,
         oc.frt_04 AS frt_04,
         oc.mt3_04 AS mt3_04,
         oc.oca_05 AS oca_05,
         oc.qtd_05 AS qtd_05,
         oc.frt_05 AS frt_05,
         oc.mt3_05 AS mt3_05,
         oc.oca_06 AS oca_06,
         oc.qtd_06 AS qtd_06,
         oc.frt_06 AS frt_06,
         oc.mt3_06 AS mt3_06,
         oc.oca_07 AS oca_07,
         oc.qtd_07 AS qtd_07,
         oc.frt_07 AS frt_07,
         oc.mt3_07 AS mt3_07,
         oc.oca_08 AS oca_08,
         oc.qtd_08 AS qtd_08,
         oc.frt_08 AS frt_08,
         oc.mt3_08 AS mt3_08,
         oc.oca_09 AS oca_09,
         oc.qtd_09 AS qtd_09,
         oc.frt_09 AS frt_09,
         oc.mt3_09 AS mt3_09,
         oc.oca_10 AS oca_10,
         oc.qtd_10 AS qtd_10,
         oc.frt_10 AS frt_10,
         oc.mt3_10 AS mt3_10,
         oc.oca_11 AS oca_11,
         oc.qtd_11 AS qtd_11,
         oc.frt_11 AS frt_11,
         oc.mt3_11 AS mt3_11,
         oc.oca_12 AS oca_12,
         oc.qtd_12 AS qtd_12,
         oc.frt_12 AS frt_12,
         oc.mt3_12 AS mt3_12,
         oc.oca_13 AS oca_13,
         oc.qtd_13 AS qtd_13,
         oc.frt_13 AS frt_13,
         oc.mt3_13 AS mt3_13,
         oc.oca_14 AS oca_14,
         oc.qtd_14 AS qtd_14,
         oc.frt_14 AS frt_14,
         oc.mt3_14 AS mt3_14,
         oc.oca_15 AS oca_15,
         oc.qtd_15 AS qtd_15,
         oc.frt_15 AS frt_15,
         oc.mt3_15 AS mt3_15,
         oc.oca_16 AS oca_16,
         oc.qtd_16 AS qtd_16,
         oc.frt_16 AS frt_16,
         oc.mt3_16 AS mt3_16,
         oc.oca_17 AS oca_17,
         oc.qtd_17 AS qtd_17,
         oc.frt_17 AS frt_17,
         oc.mt3_17 AS mt3_17,
         oc.oca_18 AS oca_18,
         oc.qtd_18 AS qtd_18,
         oc.frt_18 AS frt_18,
         oc.mt3_18 AS mt3_18,
         oc.oca_19 AS oca_19,
         oc.qtd_19 AS qtd_19,
         oc.frt_19 AS frt_19,
         oc.mt3_19 AS mt3_19,
         oc.oca_20 AS oca_20,
         oc.qtd_20 AS qtd_20,
         oc.frt_20 AS frt_20,
         oc.mt3_20 AS mt3_20,
         oc.oca_21 AS oca_21,
         oc.qtd_21 AS qtd_21,
         oc.frt_21 AS frt_21,
         oc.mt3_21 AS mt3_21,
         oc.oca_22 AS oca_22,
         oc.qtd_22 AS qtd_22,
         oc.frt_22 AS frt_22,
         oc.mt3_22 AS mt3_22,
         oc.oca_23 AS oca_23,
         oc.qtd_23 AS qtd_23,
         oc.frt_23 AS frt_23,
         oc.mt3_23 AS mt3_23,
         oc.oca_24 AS oca_24,
         oc.qtd_24 AS qtd_24,
         oc.frt_24 AS frt_24,
         oc.mt3_24 AS mt3_24,
         oc.oca_25 AS oca_25,
         oc.qtd_25 AS qtd_25,
         oc.frt_25 AS frt_25,
         oc.mt3_25 AS mt3_25,
         oc.oca_26 AS oca_26,
         oc.qtd_26 AS qtd_26,
         oc.frt_26 AS frt_26,
         oc.mt3_26 AS mt3_26,
         oc.oca_27 AS oca_27,
         oc.qtd_27 AS qtd_27,
         oc.frt_27 AS frt_27,
         oc.mt3_27 AS mt3_27,
         oc.oca_28 AS oca_28,
         oc.qtd_28 AS qtd_28,
         oc.frt_28 AS frt_28,
         oc.mt3_28 AS mt3_28,
         oc.oca_29 AS oca_29,
         oc.qtd_29 AS qtd_29,
         oc.frt_29 AS frt_29,
         oc.mt3_29 AS mt3_29,
         oc.oca_30 AS oca_30,
         oc.qtd_30 AS qtd_30,
         oc.frt_30 AS frt_30,
         oc.mt3_30 AS mt3_30
      FROM tgfcab cab
      JOIN tgfite ite
        ON ite.nunota = cab.nunota
      JOIN tgfpro pro
        ON pro.codprod = ite.codprod
      JOIN tgfgru gru
        ON gru.codgrupoprod = pro.codgrupoprod
      LEFT JOIN tgford ord
        ON ord.ordemcarga = cab.ordemcarga
      LEFT JOIN pedidos_com_observacao_qtd obs_qtd
        ON obs_qtd.codprod = ite.codprod
      LEFT JOIN pedidos_com_observacao_texto obs_txt
        ON obs_txt.codprod = ite.codprod
      LEFT JOIN estoque_disponivel est
        ON est.codprod = ite.codprod
      LEFT JOIN estoque_definido est_def
        ON est_def.codprod = ite.codprod
      LEFT JOIN ordens_por_produto oc
        ON oc.codprod = ite.codprod
     WHERE cab.tipmov = 'P'
       AND cab.pendente = 'S'
       AND ite.pendente = 'S'
       AND cab.ordemcarga IN (${ocSql})
       AND COALESCE(ord.ad_formconc, 'N') IN (${sitSql})
     GROUP BY gru.codgrupoprod,
              gru.descrgrupoprod,
              ite.codprod,
              pro.descrprod,
              obs_qtd.qtdpedobs,
              obs_txt.pedcomobs,
              obs_txt.p01_nunota,
            obs_txt.p02_nunota,
            obs_txt.p03_nunota,
            obs_txt.p04_nunota,
            obs_txt.p05_nunota,
            obs_txt.p06_nunota,
            obs_txt.p07_nunota,
            obs_txt.p08_nunota,
            obs_txt.p09_nunota,
            obs_txt.p10_nunota,
            obs_txt.p11_nunota,
            obs_txt.p12_nunota,
            obs_txt.p13_nunota,
            obs_txt.p14_nunota,
            obs_txt.p15_nunota,
            obs_txt.p16_nunota,
            obs_txt.p17_nunota,
            obs_txt.p18_nunota,
            obs_txt.p19_nunota,
            obs_txt.p20_nunota,
              pro.marca,
              pro.estmin,
              oc.codpro_sa,
              oc.estsa,
              oc.codpro_pint,
              oc.estpint,
              est.estoque,
              est_def.estoque_def,
              oc.oca_01,
            oc.qtd_01,
            oc.frt_01,
            oc.mt3_01,
            oc.oca_02,
            oc.qtd_02,
            oc.frt_02,
            oc.mt3_02,
            oc.oca_03,
            oc.qtd_03,
            oc.frt_03,
            oc.mt3_03,
            oc.oca_04,
            oc.qtd_04,
            oc.frt_04,
            oc.mt3_04,
            oc.oca_05,
            oc.qtd_05,
            oc.frt_05,
            oc.mt3_05,
            oc.oca_06,
            oc.qtd_06,
            oc.frt_06,
            oc.mt3_06,
            oc.oca_07,
            oc.qtd_07,
            oc.frt_07,
            oc.mt3_07,
            oc.oca_08,
            oc.qtd_08,
            oc.frt_08,
            oc.mt3_08,
            oc.oca_09,
            oc.qtd_09,
            oc.frt_09,
            oc.mt3_09,
            oc.oca_10,
            oc.qtd_10,
            oc.frt_10,
            oc.mt3_10,
            oc.oca_11,
            oc.qtd_11,
            oc.frt_11,
            oc.mt3_11,
            oc.oca_12,
            oc.qtd_12,
            oc.frt_12,
            oc.mt3_12,
            oc.oca_13,
            oc.qtd_13,
            oc.frt_13,
            oc.mt3_13,
            oc.oca_14,
            oc.qtd_14,
            oc.frt_14,
            oc.mt3_14,
            oc.oca_15,
            oc.qtd_15,
            oc.frt_15,
            oc.mt3_15,
            oc.oca_16,
            oc.qtd_16,
            oc.frt_16,
            oc.mt3_16,
            oc.oca_17,
            oc.qtd_17,
            oc.frt_17,
            oc.mt3_17,
            oc.oca_18,
            oc.qtd_18,
            oc.frt_18,
            oc.mt3_18,
            oc.oca_19,
            oc.qtd_19,
            oc.frt_19,
            oc.mt3_19,
            oc.oca_20,
            oc.qtd_20,
            oc.frt_20,
            oc.mt3_20,
            oc.oca_21,
            oc.qtd_21,
            oc.frt_21,
            oc.mt3_21,
            oc.oca_22,
            oc.qtd_22,
            oc.frt_22,
            oc.mt3_22,
            oc.oca_23,
            oc.qtd_23,
            oc.frt_23,
            oc.mt3_23,
            oc.oca_24,
            oc.qtd_24,
            oc.frt_24,
            oc.mt3_24,
            oc.oca_25,
            oc.qtd_25,
            oc.frt_25,
            oc.mt3_25,
            oc.oca_26,
            oc.qtd_26,
            oc.frt_26,
            oc.mt3_26,
            oc.oca_27,
            oc.qtd_27,
            oc.frt_27,
            oc.mt3_27,
            oc.oca_28,
            oc.qtd_28,
            oc.frt_28,
            oc.mt3_28,
            oc.oca_29,
            oc.qtd_29,
            oc.frt_29,
            oc.mt3_29,
            oc.oca_30,
            oc.qtd_30,
            oc.frt_30,
            oc.mt3_30
)
SELECT codgrupoprod AS "CodGrupo",
       descrgrupoprod AS "Desc Grupo",
       codprod AS "Codigo",
       marca AS "Marca",
       descrprod AS "Produto",
       qtdpedobs AS "Qtd Ped OBS",
       pedcomobs AS "Ped Com OBS",
       pendente AS "Pendente",
       estoque AS "Estoque",
       codpro_sa AS "Codpro SA",
       OPTION_LABEL('TGFPRO', 'AD_SET_PRODUCAO',
           (SELECT p.ad_set_producao
              FROM tgfpro p
             WHERE p.codprod = codpro_sa)
       ) AS "Setor SA",
       estsa AS "Estoque SA",
       codpro_pint AS "Codpro PINT",
       estpint AS "Est PINT",
       estoque_def AS "Est.Defeito",
       CASE WHEN dif >= 0 THEN dif ELSE 0 END AS "Dif +",
       CASE WHEN dif < 0 THEN dif ELSE 0 END AS "Dif -",
       situacao AS "Situação",
       vlttot AS "Vlr.Item",
       frete AS "Frete",
       estmin AS "Est Minimo",
       farol AS "Farol",
       oca_01 AS "OCA_01",
       qtd_01 AS "QTD_01",
       frt_01 AS "FRT_01",
       mt3_01 AS "MT3_01",
       oca_02 AS "OCA_02",
       qtd_02 AS "QTD_02",
       frt_02 AS "FRT_02",
       mt3_02 AS "MT3_02",
       oca_03 AS "OCA_03",
       qtd_03 AS "QTD_03",
       frt_03 AS "FRT_03",
       mt3_03 AS "MT3_03",
       oca_04 AS "OCA_04",
       qtd_04 AS "QTD_04",
       frt_04 AS "FRT_04",
       mt3_04 AS "MT3_04",
       oca_05 AS "OCA_05",
       qtd_05 AS "QTD_05",
       frt_05 AS "FRT_05",
       mt3_05 AS "MT3_05",
       oca_06 AS "OCA_06",
       qtd_06 AS "QTD_06",
       frt_06 AS "FRT_06",
       mt3_06 AS "MT3_06",
       oca_07 AS "OCA_07",
       qtd_07 AS "QTD_07",
       frt_07 AS "FRT_07",
       mt3_07 AS "MT3_07",
       oca_08 AS "OCA_08",
       qtd_08 AS "QTD_08",
       frt_08 AS "FRT_08",
       mt3_08 AS "MT3_08",
       oca_09 AS "OCA_09",
       qtd_09 AS "QTD_09",
       frt_09 AS "FRT_09",
       mt3_09 AS "MT3_09",
       oca_10 AS "OCA_10",
       qtd_10 AS "QTD_10",
       frt_10 AS "FRT_10",
       mt3_10 AS "MT3_10",
       oca_11 AS "OCA_11",
       qtd_11 AS "QTD_11",
       frt_11 AS "FRT_11",
       mt3_11 AS "MT3_11",
       oca_12 AS "OCA_12",
       qtd_12 AS "QTD_12",
       frt_12 AS "FRT_12",
       mt3_12 AS "MT3_12",
       oca_13 AS "OCA_13",
       qtd_13 AS "QTD_13",
       frt_13 AS "FRT_13",
       mt3_13 AS "MT3_13",
       oca_14 AS "OCA_14",
       qtd_14 AS "QTD_14",
       frt_14 AS "FRT_14",
       mt3_14 AS "MT3_14",
       oca_15 AS "OCA_15",
       qtd_15 AS "QTD_15",
       frt_15 AS "FRT_15",
       mt3_15 AS "MT3_15",
       oca_16 AS "OCA_16",
       qtd_16 AS "QTD_16",
       frt_16 AS "FRT_16",
       mt3_16 AS "MT3_16",
       oca_17 AS "OCA_17",
       qtd_17 AS "QTD_17",
       frt_17 AS "FRT_17",
       mt3_17 AS "MT3_17",
       oca_18 AS "OCA_18",
       qtd_18 AS "QTD_18",
       frt_18 AS "FRT_18",
       mt3_18 AS "MT3_18",
       oca_19 AS "OCA_19",
       qtd_19 AS "QTD_19",
       frt_19 AS "FRT_19",
       mt3_19 AS "MT3_19",
       oca_20 AS "OCA_20",
       qtd_20 AS "QTD_20",
       frt_20 AS "FRT_20",
       mt3_20 AS "MT3_20",
       oca_21 AS "OCA_21",
       qtd_21 AS "QTD_21",
       frt_21 AS "FRT_21",
       mt3_21 AS "MT3_21",
       oca_22 AS "OCA_22",
       qtd_22 AS "QTD_22",
       frt_22 AS "FRT_22",
       mt3_22 AS "MT3_22",
       oca_23 AS "OCA_23",
       qtd_23 AS "QTD_23",
       frt_23 AS "FRT_23",
       mt3_23 AS "MT3_23",
       oca_24 AS "OCA_24",
       qtd_24 AS "QTD_24",
       frt_24 AS "FRT_24",
       mt3_24 AS "MT3_24",
       oca_25 AS "OCA_25",
       qtd_25 AS "QTD_25",
       frt_25 AS "FRT_25",
       mt3_25 AS "MT3_25",
       oca_26 AS "OCA_26",
       qtd_26 AS "QTD_26",
       frt_26 AS "FRT_26",
       mt3_26 AS "MT3_26",
       oca_27 AS "OCA_27",
       qtd_27 AS "QTD_27",
       frt_27 AS "FRT_27",
       mt3_27 AS "MT3_27",
       oca_28 AS "OCA_28",
       qtd_28 AS "QTD_28",
       frt_28 AS "FRT_28",
       mt3_28 AS "MT3_28",
       oca_29 AS "OCA_29",
       qtd_29 AS "QTD_29",
       frt_29 AS "FRT_29",
       mt3_29 AS "MT3_29",
       oca_30 AS "OCA_30",
       qtd_30 AS "QTD_30",
       frt_30 AS "FRT_30",
       mt3_30 AS "MT3_30"
  FROM resumo_produto
 ORDER BY codprod
      </snk:query>
      </c:catch>
      <c:choose>
        <c:when test="${not empty erroConsulta}">
          <section class="empty-state" style="text-align:left;border-color:#d9534f">
            <strong style="color:#b52b27">Falha ao executar a consulta</strong>
            <p>Os filtros foram carregados, mas houve uma exceção ao processar a consulta. Detalhe técnico:</p>
            <pre style="white-space:pre-wrap;overflow-wrap:anywhere;background:#fff4f3;padding:12px;border-radius:8px;border:1px solid #edc5c2;font-size:12px"><c:out value="${erroConsulta}"/></pre>
          </section>
        </c:when>
        <c:when test="${not empty dados.rows}">
          <div class="result-info"><strong>Produtos encontrados</strong><span>Use a rolagem horizontal para consultar todas as Ordens de Carga.</span></div>
          <div class="table-wrap"><table class="result-table">
            <thead><tr><c:forEach items="${dados.rows[0]}" var="col"><c:if test="${not (col.key eq 'P01_NUNOTA' or col.key eq 'P02_NUNOTA' or col.key eq 'P03_NUNOTA' or col.key eq 'P04_NUNOTA' or col.key eq 'P05_NUNOTA' or col.key eq 'P06_NUNOTA' or col.key eq 'P07_NUNOTA' or col.key eq 'P08_NUNOTA' or col.key eq 'P09_NUNOTA' or col.key eq 'P10_NUNOTA' or col.key eq 'P11_NUNOTA' or col.key eq 'P12_NUNOTA' or col.key eq 'P13_NUNOTA' or col.key eq 'P14_NUNOTA' or col.key eq 'P15_NUNOTA' or col.key eq 'P16_NUNOTA' or col.key eq 'P17_NUNOTA' or col.key eq 'P18_NUNOTA' or col.key eq 'P19_NUNOTA' or col.key eq 'P20_NUNOTA')}"><th><c:out value="${col.key}"/></th></c:if></c:forEach></tr></thead>
            <tbody>
              <c:forEach items="${dados.rows}" var="row">
                <tr>
                  <c:forEach items="${row}" var="col">
                    <c:if test="${not (col.key eq 'P01_NUNOTA' or col.key eq 'P02_NUNOTA' or col.key eq 'P03_NUNOTA' or col.key eq 'P04_NUNOTA' or col.key eq 'P05_NUNOTA' or col.key eq 'P06_NUNOTA' or col.key eq 'P07_NUNOTA' or col.key eq 'P08_NUNOTA' or col.key eq 'P09_NUNOTA' or col.key eq 'P10_NUNOTA' or col.key eq 'P11_NUNOTA' or col.key eq 'P12_NUNOTA' or col.key eq 'P13_NUNOTA' or col.key eq 'P14_NUNOTA' or col.key eq 'P15_NUNOTA' or col.key eq 'P16_NUNOTA' or col.key eq 'P17_NUNOTA' or col.key eq 'P18_NUNOTA' or col.key eq 'P19_NUNOTA' or col.key eq 'P20_NUNOTA')}">
                    <c:choose>
                      <c:when test="${col.key eq 'Farol' or col.key eq 'FAROL' or col.key eq 'farol'}">
                        <td class="farol-cell">
                          <c:choose>
                            <c:when test="${col.value eq 'RED'}"><span class="farol-dot red" title="Faltando" aria-label="Faltando"></span></c:when>
                            <c:when test="${col.value eq 'YELLOW'}"><span class="farol-dot yellow" title="Atenção" aria-label="Atenção"></span></c:when>
                            <c:when test="${col.value eq 'BLUE'}"><span class="farol-dot blue" title="Sobrando" aria-label="Sobrando"></span></c:when>
                            <c:otherwise><c:out value="${col.value}"/></c:otherwise>
                          </c:choose>
                        </td>
                      </c:when>
                      <c:otherwise>
                        <td><c:out value="${col.value}"/></td>
                      </c:otherwise>
                    </c:choose>
                    </c:if>
                  </c:forEach>
                </tr>
              </c:forEach>
            </tbody>
          </table></div>
        </c:when>
        <c:otherwise><section class="empty-state"><strong>Nenhum registro encontrado.</strong><p>Verifique as Ordens de Carga e a Situação da Conferência selecionadas.</p></section></c:otherwise>
      </c:choose>
    </c:otherwise>
  </c:choose>
</main>
</body>
</html>
