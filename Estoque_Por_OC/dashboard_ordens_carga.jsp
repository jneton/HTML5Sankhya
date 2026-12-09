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
    String codprodDetalheRecebido = request.getParameter("detailCodprod");
    String nunotaDetalheRecebido = request.getParameter("detailNunota");
    String nunotaDetalheSql = "NULL";
    if (nunotaDetalheRecebido != null) {
        String nunotaInformada = nunotaDetalheRecebido.trim();
        if (nunotaInformada.matches("[0-9]{1,12}")) nunotaDetalheSql = nunotaInformada;
    }
    String codprodDetalheSql = "NULL";
    if (codprodDetalheRecebido != null) {
        String codigoInformado = codprodDetalheRecebido.trim();
        if (codigoInformado.matches("[0-9]{1,10}")) codprodDetalheSql = codigoInformado;
    }
    boolean detalheSolicitado = !"NULL".equals(codprodDetalheSql);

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
    request.setAttribute("codprodDetalhe", detalheSolicitado ? codprodDetalheSql : "");
    request.setAttribute("codprodDetalheSql", codprodDetalheSql);
    request.setAttribute("nunotaDetalhe", "NULL".equals(nunotaDetalheSql) ? "" : nunotaDetalheSql);
    request.setAttribute("nunotaDetalheSql", nunotaDetalheSql);
    request.setAttribute("selecionarTodasOc", Boolean.valueOf(!filtrosAplicados));
    request.setAttribute("situacaoNSelecionada", Boolean.valueOf(situacoesSelecionadas.contains("N")));
    request.setAttribute("situacaoSSelecionada", Boolean.valueOf(situacoesSelecionadas.contains("S")));
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Dashboard - Ordens de Carga</title>
  <style type="text/css">
*{box-sizing:border-box}html,body{margin:0;padding:0;width:100%;font-family:Arial,Helvetica,sans-serif;color:#23334d;background:#fff;font-size:13px}.dashboard{width:100%;min-width:0;padding:14px}.header{display:flex;justify-content:space-between;align-items:flex-start;gap:10px;flex-wrap:wrap;margin-bottom:16px;padding-bottom:12px;border-bottom:1px solid #e3e9f2}h2{margin:0;font-size:23px;color:#172b4d;font-weight:700}.header p{margin:5px 0 0;color:#65758b;font-size:13px}.header-note{color:#65758b;font-size:12px}.filters-panel{border:1px solid #d6e0ef;border-radius:10px;background:#fff;box-shadow:0 2px 8px rgba(20,48,86,.06);overflow:hidden;margin-bottom:14px}.filters-topline{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:14px 18px;border-bottom:1px solid #e1e8f2;background:linear-gradient(180deg,#fbfdff,#f5f8fc);border-left:5px solid #245fbd}.filters-title{display:flex;align-items:center;gap:12px;min-width:0}.filters-title-icon{display:flex;align-items:center;justify-content:center;width:34px;height:34px;border-radius:9px;background:#e7f0ff;color:#205cb5;font-size:20px}.filters-title strong{display:block;font-size:16px;color:#1b3154}.filters-title small{display:block;margin-top:3px;color:#718198;font-size:11px}.filters-hint{border:1px solid #d9e6fa;border-radius:20px;background:#edf4ff;color:#245da8;padding:5px 10px;font-size:11px;white-space:nowrap}.filters-content{display:grid;grid-template-columns:minmax(0,1.45fr) minmax(250px,.9fr);gap:0;padding:16px 18px}.filter-card{min-width:0;padding:0 18px 0 0}.status-card{padding:0 0 0 20px;border-left:1px solid #e0e7f0}.filter-heading{display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:12px}.filter-heading-main{display:flex;align-items:center;gap:9px;min-width:0}.filter-heading strong{font-size:15px;color:#203653}.filter-icon{display:inline-flex;align-items:center;justify-content:center;width:28px;height:28px;border-radius:8px;background:#edf4ff;color:#245fbd;font-size:16px;font-weight:bold}.counter{font-size:11px;color:#245da8;background:#edf4ff;border-radius:20px;padding:5px 9px;white-space:nowrap}.search-wrap{position:relative;margin-bottom:9px}.search-icon{position:absolute;left:11px;top:8px;color:#8291a6;font-size:15px}.search-input{display:block;width:100%;height:38px;border:1px solid #cbd7e7;border-radius:7px;background:#fff;padding:0 12px 0 36px;color:#23334d;font-size:13px;outline:none}.search-input:focus{border-color:#4383d7;box-shadow:0 0 0 3px rgba(52,119,207,.12)}.search-input::placeholder{color:#8a98aa}.filter-tools{display:flex;align-items:center;gap:12px;margin:0 0 9px}.link-button{border:0;background:none;padding:2px 0;color:#1d61b5;cursor:pointer;font-size:12px;font-weight:600}.link-button:hover{text-decoration:underline;color:#124889}.clear-button{color:#64748b}.tools-separator{height:15px;width:1px;background:#d7e0eb}.check-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:5px;max-height:190px;overflow:auto;padding:2px 5px 2px 2px;border:1px solid #e0e7f0;border-radius:8px;background:#f8fafd}.check-option{display:flex;align-items:flex-start;gap:9px;min-width:0;padding:8px 9px;border:1px solid transparent;border-radius:6px;background:#fff;cursor:pointer;line-height:1.3;color:#33445e}.check-option:hover{background:#f1f6ff;border-color:#d6e5fb}.check-option:has(input:checked){background:#edf4ff;border-color:#c7dcfb;color:#194d91}.check-option input{width:15px;height:15px;margin:1px 0 0;flex:0 0 auto;accent-color:#2166c5}.check-option span{overflow-wrap:anywhere;font-size:12px}.no-results{grid-column:1/-1;padding:18px;text-align:center;color:#7b899b;font-size:12px}.status-options{display:grid;gap:10px}.status-option{position:relative;display:flex;align-items:center;gap:11px;min-height:64px;padding:10px 13px;border:1px solid #dce4ef;border-radius:8px;background:#fff;cursor:pointer}.status-option:hover{border-color:#9dbce7;background:#f7faff}.status-option input{position:absolute;opacity:0;width:1px;height:1px}.status-check{display:flex;align-items:center;justify-content:center;width:22px;height:22px;border:1.5px solid #aab8ca;border-radius:50%;color:transparent;flex:0 0 auto}.status-option input:checked+.status-check{background:#2468c7;border-color:#2468c7;color:#fff}.status-option input:checked+.status-check:after{content:"✓";font-size:14px;font-weight:bold}.status-option:has(input:checked){border-color:#a9c8f2;background:#f0f6ff}.status-copy strong{display:block;color:#263b59;font-size:14px}.status-copy small{display:block;margin-top:3px;color:#7a899d;font-size:11px}.filter-actions{display:flex;align-items:center;gap:12px;flex-wrap:wrap;padding:12px 16px;background:#fbfcfe;border-top:1px solid #e1e8f2}.primary-button{display:inline-flex;align-items:center;gap:8px;background:#2166c5;border:1px solid #1c5bb1;color:#fff;border-radius:7px;padding:10px 16px;font-size:13px;font-weight:bold;cursor:pointer;box-shadow:0 2px 4px rgba(33,102,197,.18)}.primary-button:hover{background:#1856a9}.refresh-icon{font-size:18px;line-height:12px}.summary-divider{height:26px;width:1px;background:#d5deea;margin:0 2px}.summary-icon{display:inline-flex;align-items:center;justify-content:center;width:19px;height:19px;border-radius:50%;background:#e8eef7;color:#61748e;font-size:12px;font-weight:bold}.selection-summary{color:#52647e;font-size:12px}.result-info{display:flex;flex-wrap:wrap;justify-content:space-between;gap:6px;margin:8px 0;color:#526174;font-size:11px}.table-wrap{width:100%;max-height:70vh;overflow:auto;border:1px solid #dce2e8;background:#fff}.result-table{width:max-content;min-width:100%;border-collapse:separate;border-spacing:0;font-size:11px;white-space:nowrap}.result-table th,.result-table td{padding:6px 8px;border-right:1px solid #e1e6ec;border-bottom:1px solid #e1e6ec;text-align:right}.result-table th{position:sticky;top:0;z-index:2;background:#eaf0f6;color:#26394d;font-weight:bold;text-align:center}.result-table th:nth-child(-n+6),.result-table td:nth-child(-n+6){text-align:left}.result-table tbody tr:nth-child(even){background:#f7f9fb}.result-table tbody tr:hover{background:#f1f6ff}.empty-state{margin-top:12px;padding:18px;border:1px solid #dce2e8;border-radius:8px;background:#f8fafc;color:#526174}.empty-state p{margin-bottom:0}@media(max-width:850px){.filters-content{grid-template-columns:1fr;gap:16px}.filter-card{padding:0}.status-card{padding:15px 0 0;border-left:0;border-top:1px solid #e0e7f0}.check-grid{grid-template-columns:1fr 1fr}}@media(max-width:560px){.dashboard{padding:9px}.filters-topline{padding:12px}.filters-content{padding:13px}.check-grid{grid-template-columns:1fr}.filter-actions{padding:11px}.summary-divider{display:none}.filters-hint{display:none}}
/* Filtros em janela modal: mantém a tela principal limpa. */
.header-actions{display:flex;align-items:center;justify-content:flex-end;gap:12px;flex-wrap:wrap}
.open-filters-button{display:inline-flex;align-items:center;gap:9px;border:1px solid #1c5bb1;border-radius:8px;background:#2166c5;color:#fff;padding:10px 15px;font-size:13px;font-weight:700;cursor:pointer;box-shadow:0 2px 5px rgba(33,102,197,.16)}
.open-filters-button:hover{background:#1856a9}
.open-filters-button span{font-size:17px;line-height:1}
.top-selection-summary{color:#61728a;font-size:12px}
.filters-form{margin:0}
.modal-backdrop{display:none;position:fixed;inset:0;z-index:9999;align-items:center;justify-content:center;padding:18px;background:rgba(15,28,48,.48)}
.modal-backdrop.is-open{display:flex}
body.modal-open{overflow:hidden}
.filters-dialog{width:min(820px,96vw);max-height:90vh;overflow:hidden;display:flex;flex-direction:column;margin:0;border:1px solid #cbd7e7;border-radius:12px;background:#fff;box-shadow:0 18px 55px rgba(10,25,48,.28);animation:modalIn .16s ease-out}
@keyframes modalIn{from{opacity:0;transform:translateY(8px) scale(.99)}to{opacity:1;transform:translateY(0) scale(1)}}
.filters-dialog .filters-topline{flex:0 0 auto}
.modal-close{width:32px;height:32px;border:0;border-radius:7px;background:transparent;color:#60718a;font-size:26px;line-height:1;cursor:pointer}
.modal-close:hover{background:#eaf0f7;color:#203653}
.filters-dialog .filters-content{grid-template-columns:minmax(0,1.5fr) minmax(220px,.8fr);gap:0;overflow:auto;min-height:0}
.filters-dialog .check-grid{grid-template-columns:1fr;max-height:330px;min-height:190px}
.filters-dialog .filter-card{padding-right:18px}
.filters-dialog .status-card{padding-left:20px;padding-right:0}
.filters-dialog .filter-actions{flex:0 0 auto}
.secondary-button{display:inline-flex;align-items:center;justify-content:center;border:1px solid #cbd5e1;border-radius:7px;background:#fff;color:#42536b;padding:10px 15px;font-size:13px;font-weight:600;cursor:pointer}
.secondary-button:hover{background:#f3f6fa}
@media(max-width:650px){.header{align-items:flex-start}.header-actions{width:100%;justify-content:flex-start}.filters-dialog{width:100%;max-height:94vh}.filters-dialog .filters-content{grid-template-columns:1fr;gap:14px;padding:13px}.filters-dialog .filter-card{padding:0}.filters-dialog .status-card{padding:14px 0 0;border-left:0;border-top:1px solid #e0e7f0}.filters-dialog .check-grid{max-height:230px}.filters-dialog .filters-topline{padding:12px}.filters-dialog .filter-actions{padding:11px;gap:8px}}
@media(prefers-reduced-motion:reduce){.filters-dialog{animation:none}}

/* Indicador visual da coluna FAROL */
.result-table td.farol-cell {
    text-align: center;
    vertical-align: middle;
    min-width: 54px;
}
.result-table .farol-dot {
    display: inline-block;
    width: 13px;
    height: 13px;
    border-radius: 50%;
    border: 1px solid rgba(0, 0, 0, .18);
    box-shadow: inset 0 1px 2px rgba(255,255,255,.45), 0 1px 2px rgba(0,0,0,.18);
    vertical-align: middle;
}
.result-table .farol-dot.red { background: #e53935; }
.result-table .farol-dot.yellow { background: #fbc02d; }
.result-table .farol-dot.blue { background: #2878d0; }

/* Linha de totalização calculada sobre os registros retornados pelos filtros. */
.result-table tfoot .total-row td{position:sticky;bottom:0;z-index:1;background:#dce8f5;color:#172b4d;font-size:11px;font-weight:700;border-top:2px solid #7895b8;border-bottom:0}
.result-table tfoot .total-row .total-label{text-align:left;letter-spacing:.3px}


/* Selecao de produto e tabela de detalhamento */
.result-table tbody tr.detail-select-row{cursor:pointer}
.result-table tbody tr.detail-select-row:focus{outline:2px solid #4383d7;outline-offset:-2px;background:#eaf3ff}
.detail-section{margin-top:18px;border:1px solid #d6e0ef;border-radius:9px;background:#fff;overflow:hidden}
.detail-heading{display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;padding:13px 16px;border-bottom:1px solid #e1e8f2;background:#f5f8fc}
.detail-heading h3{margin:0;color:#1b3154;font-size:16px}
.detail-heading p{margin:4px 0 0;color:#718198;font-size:11px}
.detail-filter-note{color:#245da8;background:#edf4ff;border:1px solid #d9e6fa;border-radius:20px;padding:5px 10px;font-size:11px}
.detail-table-wrap{width:100%;max-height:360px;overflow:auto}
.detail-table{width:100%;min-width:900px;border-collapse:separate;border-spacing:0;font-size:11px;white-space:nowrap}
.detail-table th,.detail-table td{padding:7px 9px;border-right:1px solid #e1e6ec;border-bottom:1px solid #e1e6ec;text-align:right}
.detail-table th{position:sticky;top:0;z-index:1;background:#eaf0f6;color:#26394d;text-align:center}
.detail-table th:nth-child(2),.detail-table td:nth-child(2),.detail-table th:nth-child(3),.detail-table td:nth-child(3),.detail-table th:nth-child(8),.detail-table td:nth-child(8){text-align:left}
.detail-table tbody tr:nth-child(even){background:#f7f9fb}
.detail-table tbody tr:hover{background:#f1f6ff}
.negative-value{color:#c62828!important;font-weight:700}
.detail-error{margin:12px}

/* Rodape de totalizacao da tabela de detalhamento do produto. */
.detail-table tfoot .detail-total-row td{position:sticky;bottom:0;z-index:2;background:#dce8f5;color:#172b4d;font-weight:700;border-top:2px solid #7895b8;border-bottom:0}
.detail-table tfoot .detail-total-row .detail-total-label{text-align:left;letter-spacing:.3px}
.detail-table tfoot .detail-total-row td.negative-value{color:#c62828!important}

/* Valores negativos em vermelho em todas as grades e nas linhas de total. */
.result-table td.negative-value,
.result-table tfoot td.negative-value,
.detail-table td.negative-value,
.detail-table tfoot td.negative-value {
    color: #c62828 !important;
    font-weight: 700;
}


/* Acabamento da tabela de resumo e destaque dos totais. */
.orders-summary-section{margin-top:18px}
.orders-summary-section .detail-table-wrap{max-height:420px}
.orders-summary-table{min-width:1180px}
.orders-summary-table th{white-space:normal;min-width:78px;line-height:1.25}
.orders-summary-table th:nth-child(2),.orders-summary-table td:nth-child(2),.orders-summary-table th:nth-child(6),.orders-summary-table td:nth-child(6),.orders-summary-table th:nth-child(8),.orders-summary-table td:nth-child(8),.orders-summary-table th:nth-child(9),.orders-summary-table td:nth-child(9){text-align:left}
.orders-summary-table td:nth-child(10),.orders-summary-table td:nth-child(11),.orders-summary-table td:nth-child(12){font-variant-numeric:tabular-nums}
.detail-table tfoot .detail-total-row td{background:#dce8f5;color:#172b4d;font-weight:700;border-top:2px solid #7895b8;padding-top:10px;padding-bottom:10px}
.detail-table tfoot .detail-total-row td.negative-value{color:#c62828!important}


/* Seleção do pedido no resumo e apresentação dos itens vinculados. */
.orders-summary-table tbody tr.summary-selectable-row{cursor:pointer;transition:background .15s ease}
.orders-summary-table tbody tr.summary-selectable-row:hover{background:#edf4ff}
.orders-summary-table tbody tr.summary-selectable-row:focus{outline:2px solid #3977c8;outline-offset:-2px}
.orders-summary-table tbody tr.selected-summary-row{background:#dceaff!important;box-shadow:inset 4px 0 0 #2867b2}
.pedido-itens-section{margin-top:18px}
.pedido-itens-table{min-width:850px}
.pedido-itens-table th:nth-child(3),.pedido-itens-table td:nth-child(3){text-align:left;min-width:260px}
.pedido-itens-table td:nth-child(n+4){font-variant-numeric:tabular-nums;text-align:right}


/* ===== Evolução visual híbrida: responsiva, equilibrada e compatível com Sankhya ===== */
:root{--hybrid-ink:#172b4d;--hybrid-muted:#66758b;--hybrid-line:#e3eaf3;--hybrid-bg:#f4f7fb;--hybrid-blue:#2867b2;--hybrid-teal:#168a83;--hybrid-violet:#7356b5;--hybrid-amber:#b8791b}
body{background:var(--hybrid-bg)!important;color:var(--hybrid-ink)}
.dashboard{width:min(100% - 32px,1600px)!important;max-width:1600px!important;margin:20px auto 36px!important;padding:0!important}
.header{position:relative;display:flex;align-items:center;justify-content:space-between;gap:18px;flex-wrap:wrap;padding:22px 24px!important;margin-bottom:16px!important;border:1px solid var(--hybrid-line)!important;border-radius:16px!important;background:linear-gradient(115deg,#172b4d 0%,#244d79 62%,#2867b2 100%)!important;color:#fff!important;box-shadow:0 8px 24px rgba(25,48,79,.12)}
.header h2,.header p{color:#fff!important}.header h2{font-size:clamp(21px,2.4vw,29px)!important;font-weight:750!important;letter-spacing:-.5px}.header p{opacity:.78!important;font-size:13px!important}
.header-actions{display:flex;align-items:center;gap:10px;flex-wrap:wrap}.open-filters-button{border:1px solid rgba(255,255,255,.35)!important;background:#fff!important;color:#1e4774!important;border-radius:10px!important;padding:10px 15px!important;font-weight:700!important;box-shadow:0 2px 8px rgba(0,0,0,.08)}
.top-selection-summary{color:#eaf2fc!important;background:rgba(255,255,255,.12)!important;border:1px solid rgba(255,255,255,.2)!important;border-radius:9px!important;padding:9px 12px!important}
.hybrid-kpi-grid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:13px;margin:0 0 18px}
.hybrid-kpi-card{min-width:0;display:flex;align-items:center;gap:13px;padding:17px 18px;border:1px solid var(--hybrid-line);border-radius:14px;background:#fff;box-shadow:0 3px 12px rgba(28,50,79,.045)}
.hybrid-kpi-icon{width:42px;height:42px;flex:0 0 42px;display:grid;place-items:center;border-radius:12px;font-size:22px;font-weight:800}
.kpi-blue{color:#2867b2;background:#eaf2fc}.kpi-teal{color:#168a83;background:#e6f6f3}.kpi-violet{color:#7356b5;background:#f0ecfa}.kpi-amber{color:#b8791b;background:#fff4df}
.hybrid-kpi-card div{min-width:0;display:flex;flex-direction:column;gap:3px}.hybrid-kpi-card small{font-size:11px;color:var(--hybrid-muted);font-weight:650}.hybrid-kpi-card strong{font-size:clamp(17px,1.8vw,23px);line-height:1.2;color:var(--hybrid-ink);font-weight:760;font-variant-numeric:tabular-nums;overflow-wrap:anywhere}.hybrid-kpi-card em{font-style:normal;font-size:10px;color:#8a97a9}
.detail-section{border:1px solid var(--hybrid-line)!important;border-radius:14px!important;background:#fff!important;box-shadow:0 3px 14px rgba(28,50,79,.04);margin-top:16px!important}
.detail-heading{padding:16px 19px!important;background:linear-gradient(180deg,#fff,#f8fafd)!important;border-bottom:1px solid var(--hybrid-line)!important}
.detail-heading h3{font-size:15px!important;font-weight:750!important;color:var(--hybrid-ink)!important}
.detail-heading p{font-size:11px!important;color:var(--hybrid-muted)!important}
.detail-filter-note{font-weight:650!important}
.detail-table-wrap{max-width:100%;overflow:auto!important;overscroll-behavior-x:contain;border-radius:0 0 14px 14px}
table.result-table,table.detail-table{border-collapse:separate!important;border-spacing:0!important;width:100%;font-size:11px!important}
.result-table thead th,.detail-table thead th{position:sticky;top:0;z-index:2;background:#edf3fa!important;color:#304968!important;font-size:9px!important;text-transform:uppercase;letter-spacing:.35px;font-weight:750!important;padding:11px 10px!important;border-bottom:1px solid #dbe5f0!important;white-space:nowrap}
.result-table tbody td,.detail-table tbody td{padding:10px!important;border-bottom:1px solid #edf1f6!important;color:#35445a!important;vertical-align:middle}
.result-table tbody tr:nth-child(even),.detail-table tbody tr:nth-child(even){background:#fafbfd}
.result-table tbody tr:hover,.detail-table tbody tr:hover{background:#f0f6fd!important}
.result-table tbody tr.detail-select-row,.orders-summary-table tbody tr.summary-selectable-row{cursor:pointer}
.orders-summary-table tbody tr.selected-summary-row{background:#e5f0ff!important;box-shadow:inset 4px 0 0 var(--hybrid-blue)}
.detail-table tfoot .detail-total-row td{position:sticky;bottom:0;background:#eaf1fa!important;color:#172b4d!important;font-size:11px!important;font-weight:800!important;border-top:2px solid #9bb4d2!important;padding:12px 10px!important}
.detail-table td.negative-value,.result-table td.negative-value{color:#c62828!important;font-weight:700}
.filters-dialog,.filters-panel{border-radius:16px!important}
.empty-state{border:1px dashed #cbd7e5!important;border-radius:12px!important;background:#f9fbfd!important;padding:22px!important;color:#63748b!important}
@media(max-width:1100px){.hybrid-kpi-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.dashboard{width:calc(100% - 24px)!important}}
@media(max-width:680px){.dashboard{width:calc(100% - 16px)!important;margin:8px auto 22px!important}.header{padding:17px!important;border-radius:12px!important}.header-actions{width:100%}.open-filters-button{flex:1}.top-selection-summary{flex:1;text-align:center}.hybrid-kpi-grid{gap:8px;margin-bottom:12px}.hybrid-kpi-card{padding:12px 10px;gap:9px;border-radius:11px}.hybrid-kpi-icon{width:34px;height:34px;flex-basis:34px;font-size:18px}.hybrid-kpi-card strong{font-size:16px}.hybrid-kpi-card small{font-size:10px}.hybrid-kpi-card em{font-size:9px}.detail-heading{padding:13px!important}.detail-heading h3{font-size:14px!important}.result-table,.detail-table{min-width:760px}.orders-summary-table{min-width:1100px!important}.pedido-itens-table{min-width:820px!important}}
@media(prefers-reduced-motion:reduce){.orders-summary-table tbody tr.summary-selectable-row{transition:none}}
/* Resumo e itens do pedido lado a lado no desktop; empilhados em telas menores. */
.orders-detail-grid{display:grid;grid-template-columns:minmax(0,1fr);gap:16px;align-items:start;margin-top:16px}
.orders-detail-grid.has-selected-detail{grid-template-columns:minmax(0,1.15fr) minmax(0,.85fr)}
.orders-detail-grid>.detail-section{min-width:0;margin-top:0!important}
.orders-detail-grid .detail-table-wrap{min-width:0;max-width:100%;overflow:auto!important}
.orders-detail-grid .orders-summary-table{min-width:1080px}
.orders-detail-grid .pedido-itens-table{min-width:800px}
.orders-detail-grid .detail-heading{min-height:82px}
@media(max-width:1250px){.orders-detail-grid.has-selected-detail{grid-template-columns:minmax(0,1fr)}}
@media(max-width:680px){.orders-detail-grid{gap:12px}.orders-detail-grid .detail-heading{min-height:0}.orders-detail-grid .orders-summary-table{min-width:1080px!important}.orders-detail-grid .pedido-itens-table{min-width:800px!important}}


.summary-heading-actions{display:flex;align-items:center;gap:9px;flex-wrap:wrap}
.export-csv-button{display:inline-flex;align-items:center;justify-content:center;gap:7px;min-height:36px;padding:8px 12px;border:1px solid #16804a;border-radius:8px;background:#eaf7ef;color:#17663e;font-size:11px;font-weight:750;cursor:pointer;white-space:nowrap;transition:background .15s ease,border-color .15s ease}
.export-csv-button:hover{background:#d9f0e2;border-color:#116b3d}
.export-csv-button:focus-visible{outline:3px solid rgba(33,102,197,.28);outline-offset:2px}
.export-csv-button span{font-size:17px;line-height:12px}
@media(max-width:680px){.summary-heading-actions{width:100%;justify-content:space-between}.export-csv-button{flex:1}}
  
/* Destaque persistente da linha selecionada nas duas tabelas interativas. */
.result-table tbody tr.selected-product-row > td{background:#dceaff!important;color:#173b68!important;font-weight:700!important;border-top:1px solid #9bbce5!important;border-bottom:1px solid #9bbce5!important}
.result-table tbody tr.selected-product-row > td:first-child{box-shadow:inset 4px 0 0 #2867b2}
.orders-summary-table tbody tr.selected-summary-row > td{background:#dceaff!important;color:#173b68!important;font-weight:700!important}
.orders-summary-table tbody tr.selected-summary-row > td:first-child{box-shadow:inset 4px 0 0 #2867b2}

/* Todas as tabelas: largura automática de acordo com o conteúdo. */
table.result-table, table.detail-table, table.orders-summary-table, table.pedido-itens-table {
  width: max-content !important;
  min-width: 100% !important;
  table-layout: auto !important;
}
table.result-table th, table.result-table td,
table.detail-table th, table.detail-table td,
table.orders-summary-table th, table.orders-summary-table td,
table.pedido-itens-table th, table.pedido-itens-table td {
  width: auto !important;
  min-width: 0 !important;
  white-space: nowrap;
}
/* Ped Com OBS: largura triplicada (276px), sem truncamento e com quebra de texto. */
table.result-table th:nth-child(7),
table.result-table td:nth-child(7) {
  width: 276px !important;
  min-width: 276px !important;
  max-width: 276px !important;
  white-space: normal !important;
  overflow: visible !important;
  text-overflow: clip !important;
  overflow-wrap: anywhere;
  word-break: normal;
  line-height: 1.35;
  vertical-align: top;
}
/* Descrições longas também podem quebrar quando necessário, sem truncamento. */
table.pedido-itens-table th:nth-child(3),
table.pedido-itens-table td:nth-child(3) {
  white-space: normal !important;
  overflow-wrap: anywhere;
}

</style>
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
      document.getElementById('ocCsv').value=listaOc.join(',');document.getElementById('sitCsv').value=listaSit.join(',');document.getElementById('aplicar').value='1';document.getElementById('detailCodprod').value='';document.getElementById('detailNunota').value='';return true;}
    function selecionarProdutoDetalhe(linha){
      var tabela=linha.closest('.result-table');
      if(!tabela || !tabela.tHead || !tabela.tHead.rows.length) return;
      var cabecalhos=tabela.tHead.rows[0].cells, indiceCodigo=-1;
      for(var i=0;i<cabecalhos.length;i++){
        if((cabecalhos[i].textContent||'').trim()==='Codigo'){indiceCodigo=i;break;}
      }
      if(indiceCodigo<0 || !linha.cells[indiceCodigo]) return;
      var codprod=(linha.cells[indiceCodigo].textContent||'').trim();
      if(!/^[0-9]{1,10}$/.test(codprod)){alert('Não foi possível identificar o código do produto selecionado.');return;}
      var oc=document.querySelectorAll('input[name="ocCheck"]:checked');
      var sit=document.querySelectorAll('input[name="sitCheck"]:checked');
      if(!oc.length || !sit.length){alert('Selecione ao menos uma Ordem de Carga e uma Situação.');return;}
      var listaOc=[],listaSit=[];
      for(var j=0;j<oc.length;j++) listaOc.push(oc[j].value);
      for(var k=0;k<sit.length;k++) listaSit.push(sit[k].value);
      document.getElementById('ocCsv').value=listaOc.join(',');
      document.getElementById('sitCsv').value=listaSit.join(',');
      document.getElementById('aplicar').value='1';
      document.getElementById('detailCodprod').value=codprod;
      document.getElementById('detailNunota').value='';
      document.getElementById('filtersForm').submit();
    }
    function selecionarPedidoDetalhe(linha){
      if(!linha) return;
      var nunota=(linha.getAttribute('data-nunota')||'').trim();
      if(!/^[0-9]{1,12}$/.test(nunota)){
        alert('Não foi possível identificar a NUNOTA do pedido selecionado.');
        return;
      }
      var oc=document.querySelectorAll('input[name="ocCheck"]:checked');
      var sit=document.querySelectorAll('input[name="sitCheck"]:checked');
      if(!oc.length || !sit.length){
        alert('Selecione ao menos uma Ordem de Carga e uma Situação.');
        return;
      }
      var listaOc=[],listaSit=[];
      for(var i=0;i<oc.length;i++) listaOc.push(oc[i].value);
      for(var j=0;j<sit.length;j++) listaSit.push(sit[j].value);
      document.getElementById('ocCsv').value=listaOc.join(',');
      document.getElementById('sitCsv').value=listaSit.join(',');
      document.getElementById('aplicar').value='1';
      document.getElementById('detailCodprod').value='';
      document.getElementById('detailNunota').value=nunota;
      document.getElementById('filtersForm').submit();
    }
    function formatarTabelaItensPedido(){
      var tabela=document.querySelector('.pedido-itens-table');
      if(!tabela || !tabela.tBodies.length) return;

      var formatoM3=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:4});
      var formatoQtd=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:0,maximumFractionDigits:4});
      var formatoMoeda=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2});
      var totais={m3:0,qtd:0,valor:0,frete:0};

      function converterNumero(texto){
        var valor=(texto||'').toString().trim().replace(/\s/g,'').replace(/R\$/gi,'');
        if(!valor || valor==='-' || valor==='—') return null;
        /* Aceita tanto o retorno numérico do Oracle (1234.56) quanto pt-BR (1.234,56). */
        if(valor.indexOf(',')>=0 && valor.indexOf('.')>=0){
          if(valor.lastIndexOf(',')>valor.lastIndexOf('.')) valor=valor.replace(/\./g,'').replace(',','.');
          else valor=valor.replace(/,/g,'');
        } else if(valor.indexOf(',')>=0){
          valor=valor.replace(/\./g,'').replace(',','.');
        }
        var numero=Number(valor);
        return Number.isFinite(numero)?numero:null;
      }

      var linhas=tabela.tBodies[0].rows;
      for(var r=0;r<linhas.length;r++){
        var celulas=linhas[r].cells;
        var m3=converterNumero(celulas[3] ? celulas[3].textContent : '');
        var qtd=converterNumero(celulas[4] ? celulas[4].textContent : '');
        var valor=converterNumero(celulas[5] ? celulas[5].textContent : '');
        var frete=converterNumero(celulas[6] ? celulas[6].textContent : '');

        if(m3!==null){totais.m3+=m3;celulas[3].textContent=formatoM3.format(m3);celulas[3].classList.toggle('negative-value',m3<0);}
        if(qtd!==null){totais.qtd+=qtd;celulas[4].textContent=formatoQtd.format(qtd);celulas[4].classList.toggle('negative-value',qtd<0);}
        if(valor!==null){totais.valor+=valor;celulas[5].textContent=formatoMoeda.format(valor);celulas[5].classList.toggle('negative-value',valor<0);}
        if(frete!==null){totais.frete+=frete;celulas[6].textContent=formatoMoeda.format(frete);celulas[6].classList.toggle('negative-value',frete<0);}
      }

      /* Recria o rodapé para garantir uma única linha de totalização. */
      var rodape=tabela.tFoot || tabela.createTFoot();
      rodape.innerHTML='';
      var linhaTotal=rodape.insertRow();
      linhaTotal.className='detail-total-row';

      var rotulo=linhaTotal.insertCell();
      rotulo.colSpan=3;
      rotulo.textContent='TOTAL';
      rotulo.className='detail-total-label';

      [
        {valor:totais.m3,formato:formatoM3},
        {valor:totais.qtd,formato:formatoQtd},
        {valor:totais.valor,formato:formatoMoeda},
        {valor:totais.frete,formato:formatoMoeda}
      ].forEach(function(item){
        var celula=linhaTotal.insertCell();
        celula.textContent=item.formato.format(item.valor);
        celula.classList.add('numeric-ptbr');
        celula.classList.toggle('negative-value',item.valor<0);
      });
    }

    function atualizarIndicadoresHibridos(){
      var tabela=document.querySelector('.orders-summary-table');
      if(!tabela || !tabela.tBodies.length) return;
      var linhas=tabela.tBodies[0].rows;
      var somaM3=0, somaNotas=0, somaFretes=0, qtd=0;
      function numeroPt(valor){
        var v=(valor||'').toString().trim().replace(/\s/g,'').replace(/R\$/gi,'');
        if(!v) return 0;
        if(v.indexOf(',')>=0 && v.indexOf('.')>=0){
          if(v.lastIndexOf(',')>v.lastIndexOf('.')) v=v.replace(/\./g,'').replace(',','.');
          else v=v.replace(/,/g,'');
        } else if(v.indexOf(',')>=0) v=v.replace(/\./g,'').replace(',','.');
        var n=Number(v); return Number.isFinite(n)?n:0;
      }
      for(var i=0;i<linhas.length;i++){
        if(linhas[i].cells.length<12) continue;
        qtd++;
        somaM3+=numeroPt(linhas[i].cells[9].textContent);
        somaNotas+=numeroPt(linhas[i].cells[10].textContent);
        somaFretes+=numeroPt(linhas[i].cells[11].textContent);
      }
      var inteiro=new Intl.NumberFormat('pt-BR',{maximumFractionDigits:0});
      var decimal=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:3});
      var moeda=new Intl.NumberFormat('pt-BR',{style:'currency',currency:'BRL'});
      var el;
      el=document.getElementById('kpiPedidos'); if(el) el.textContent=inteiro.format(qtd);
      el=document.getElementById('kpiM3'); if(el) el.textContent=decimal.format(somaM3);
      el=document.getElementById('kpiNotas'); if(el) el.textContent=moeda.format(somaNotas);
      el=document.getElementById('kpiFretes'); if(el) el.textContent=moeda.format(somaFretes);
    }
    function exportarProdutosCSV(){
      var tabela=document.querySelector('.result-table');
      if(!tabela || !tabela.tHead || !tabela.tHead.rows.length || !tabela.tBodies.length){
        alert('A tabela de produtos não possui dados para exportar.');
        return;
      }
      function protegerCampo(valor, ehNumero){
        valor=(valor==null?'':String(valor)).replace(/\r\n|\r|\n/g,' ').trim();
        /* Impede que textos iniciados por operadores sejam executados como fórmulas no Excel. */
        if(!ehNumero && /^[\s]*[=+@]/.test(valor)) valor="'"+valor;
        return '"'+valor.replace(/"/g,'""')+'"';
      }
      function valorCelula(celula){
        var texto=(celula.innerText||celula.textContent||'').trim();
        if(!texto){
          var indicador=celula.querySelector('[aria-label], [title]');
          if(indicador) texto=indicador.getAttribute('aria-label')||indicador.getAttribute('title')||'';
        }
        return texto;
      }
      function linhaCSV(linha){
        var campos=[];
        for(var i=0;i<linha.cells.length;i++){
          var texto=valorCelula(linha.cells[i]);
          var ehNumero=/^-?\d[\d.,\s]*$/.test(texto);
          campos.push(protegerCampo(texto,ehNumero));
          for(var c=1;c<(linha.cells[i].colSpan||1);c++) campos.push('""');
        }
        return campos.join(';');
      }
      var linhas=[];
      linhas.push(linhaCSV(tabela.tHead.rows[tabela.tHead.rows.length-1]));
      var corpo=tabela.tBodies[0];
      for(var r=0;r<corpo.rows.length;r++) linhas.push(linhaCSV(corpo.rows[r]));
      var conteudo='\uFEFF'+linhas.join('\r\n');
      var arquivo=new Blob([conteudo],{type:'text/csv;charset=utf-8;'});
      var url=URL.createObjectURL(arquivo);
      var link=document.createElement('a');
      var data=new Date();
      var dataArquivo=data.getFullYear()+String(data.getMonth()+1).padStart(2,'0')+String(data.getDate()).padStart(2,'0');
      link.href=url;
      link.download='Produtos_Encontrados_Ordens_Carga_'+dataArquivo+'.csv';
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      setTimeout(function(){URL.revokeObjectURL(url);},1000);
    }

    function exportarResumoOrdensCSV(){
      var tabela=document.querySelector('.orders-summary-table');
      if(!tabela || !tabela.tHead || !tabela.tHead.rows.length || !tabela.tBodies.length){
        alert('A tabela de resumo não possui dados para exportar.');
        return;
      }
      function protegerCampo(valor, ehNumero){
        valor=(valor==null?'':String(valor)).replace(/\r\n|\r|\n/g,' ');
        /* Evita que textos iniciados por operadores sejam interpretados como fórmulas no Excel. */
        if(!ehNumero && /^[\s]*[=+@]/.test(valor)) valor="'"+valor;
        return '"'+valor.replace(/"/g,'""')+'"';
      }
      function linhaCSV(linha){
        var campos=[];
        for(var i=0;i<linha.cells.length;i++){
          var celula=linha.cells[i];
          var texto=(celula.innerText||celula.textContent||'').trim();
          var ehNumero=/^-?\d[\d.,\s]*$/.test(texto);
          campos.push(protegerCampo(texto,ehNumero));
          /* Expande colspan para manter o mesmo número de campos em todas as linhas do CSV. */
          for(var c=1;c<(celula.colSpan||1);c++) campos.push('""');
        }
        return campos.join(';');
      }
      var linhas=[];
      var cabecalho=tabela.tHead.rows[tabela.tHead.rows.length-1];
      linhas.push(linhaCSV(cabecalho));
      var corpo=tabela.tBodies[0];
      for(var r=0;r<corpo.rows.length;r++) linhas.push(linhaCSV(corpo.rows[r]));
      /* Inclui também o total geral exibido no rodapé da tabela. */
      if(tabela.tFoot){
        for(var f=0;f<tabela.tFoot.rows.length;f++) linhas.push(linhaCSV(tabela.tFoot.rows[f]));
      }
      var conteudo='\uFEFF'+linhas.join('\r\n');
      var arquivo=new Blob([conteudo],{type:'text/csv;charset=utf-8;'});
      var url=URL.createObjectURL(arquivo);
      var link=document.createElement('a');
      var data=new Date();
      var dataArquivo=data.getFullYear()+String(data.getMonth()+1).padStart(2,'0')+String(data.getDate()).padStart(2,'0');
      link.href=url;
      link.download='Resumo_Pedidos_OC_Situacao_'+dataArquivo+'.csv';
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      setTimeout(function(){URL.revokeObjectURL(url);},1000);
    }

    function formatarTabelaResumoOrdens(){
      var tabela=document.querySelector('.orders-summary-table');
      if(!tabela || !tabela.tBodies.length || !tabela.tHead || !tabela.tHead.rows.length) return;
      var moeda=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2});
      var quantidade=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:0,maximumFractionDigits:4});
      var indices={9:'TOTALM3',10:'VLRNOTA',11:'VLRFRETE'};
      var totais={TOTALM3:0,VLRNOTA:0,VLRFRETE:0};
      function numeroCelula(valor){
        var t=(valor||'').toString().trim().replace(/\s/g,'').replace(/R\$/gi,'');
        if(!t || t==='-' || t==='—') return null;
        if(t.indexOf(',')>=0 && t.indexOf('.')>=0){
          if(t.lastIndexOf(',')>t.lastIndexOf('.')) t=t.replace(/\./g,'').replace(',','.');
          else t=t.replace(/,/g,'');
        } else if(t.indexOf(',')>=0){ t=t.replace(/\./g,'').replace(',','.'); }
        var n=Number(t); return Number.isFinite(n)?n:null;
      }
      for(var r=0;r<tabela.tBodies[0].rows.length;r++){
        var celulas=tabela.tBodies[0].rows[r].cells;
        for(var c=0;c<celulas.length;c++){
          var n=numeroCelula(celulas[c].textContent);
          if(n===null) continue;
          if(indices[c]) totais[indices[c]]+=n;
          if(c===9) celulas[c].textContent=quantidade.format(n);
          else if(c===10 || c===11) celulas[c].textContent=moeda.format(n);
          celulas[c].classList.toggle('negative-value',n<0);
          if(c>=9 && c<=11) celulas[c].classList.add('numeric-ptbr');
        }
      }
      var rodape=tabela.tFoot||tabela.createTFoot();
      rodape.innerHTML='';
      var linha=rodape.insertRow(); linha.className='detail-total-row';
      var rotulo=linha.insertCell(); rotulo.colSpan=9; rotulo.textContent='TOTAL GERAL'; rotulo.className='detail-total-label';
      [9,10,11].forEach(function(indice){
        var celula=linha.insertCell(); var chave=indices[indice]; var total=totais[chave];
        celula.textContent=(indice===9?quantidade:moeda).format(total);
        celula.classList.add('numeric-ptbr'); celula.classList.toggle('negative-value',total<0);
      });
    }

    function formatarTabelaDetalhe(){
      var tabela=document.querySelector('.detail-table');
      if(!tabela || !tabela.tBodies.length || !tabela.tHead || !tabela.tHead.rows.length) return;
      var moeda=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2});
      var quantidade=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:0,maximumFractionDigits:4});
      var cab=tabela.tHead.rows[0].cells;
      var colunasTotalizaveis={'Pendente':true,'M³':true,'Valor':true,'Frete':true};
      var totais={'Pendente':0,'M³':0,'Valor':0,'Frete':0};
      function ler(texto){texto=(texto||'').trim().replace(/\s/g,'');if(!texto)return null;if(texto.indexOf(',')>=0)texto=texto.replace(/\./g,'').replace(',','.');var n=Number(texto);return Number.isFinite(n)?n:null;}
      for(var r=0;r<tabela.tBodies[0].rows.length;r++){
        var celulas=tabela.tBodies[0].rows[r].cells;
        for(var c=0;c<celulas.length;c++){
          var nome=(cab[c].textContent||'').trim(),n=ler(celulas[c].textContent||'');
          if(n===null)continue;
          if(colunasTotalizaveis[nome])totais[nome]+=n;
          if(nome==='Valor'||nome==='Frete')celulas[c].textContent=moeda.format(n);
          else if(nome==='Pendente'||nome==='M³')celulas[c].textContent=quantidade.format(n);
          if(n<0)celulas[c].classList.add('negative-value');
        }
      }
      var rodape=tabela.tFoot||tabela.createTFoot();
      rodape.innerHTML='';
      var linhaTotal=rodape.insertRow();
      linhaTotal.className='detail-total-row';
      var rotulo=linhaTotal.insertCell();
      rotulo.colSpan=8;
      rotulo.textContent='TOTAL';
      rotulo.className='detail-total-label';
      ['Pendente','M³','Valor','Frete'].forEach(function(nome){
        var celula=linhaTotal.insertCell();
        var valor=totais[nome];
        celula.textContent=(nome==='Valor'||nome==='Frete'?moeda:quantidade).format(valor);
        if(valor<0)celula.classList.add('negative-value');
      });
    }
    window.addEventListener('DOMContentLoaded',function(){
      var tabela=document.querySelector('.result-table');
      if(tabela){
        tabela.addEventListener('click',function(e){var linha=e.target.closest('tbody tr');if(linha)selecionarProdutoDetalhe(linha);});
        tabela.addEventListener('keydown',function(e){if(e.key==='Enter'||e.key===' '){var linha=e.target.closest('tbody tr');if(linha){e.preventDefault();selecionarProdutoDetalhe(linha);}}});
      }
      formatarTabelaDetalhe();
      var resumo=document.querySelector('.orders-summary-table');
      if(resumo){
        resumo.addEventListener('click',function(e){
          var linha=e.target.closest('tbody tr.summary-selectable-row');
          if(linha) selecionarPedidoDetalhe(linha);
        });
        resumo.addEventListener('keydown',function(e){
          if(e.key==='Enter'||e.key===' '){
            var linha=e.target.closest('tr.summary-selectable-row');
            if(linha){e.preventDefault();selecionarPedidoDetalhe(linha);}
          }
        });
      }
      formatarTabelaResumoOrdens();
      formatarTabelaItensPedido();
      atualizarIndicadoresHibridos();
    });
    function formatarNumerosPtBR(){
      var tabela=document.querySelector('.result-table');
      if(!tabela || !tabela.tHead || !tabela.tBodies.length) return;
      var cabecalhos=tabela.tHead.rows[0].cells;
      var formatoMoeda=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2});
      var formatoQtd=new Intl.NumberFormat('pt-BR',{minimumFractionDigits:0,maximumFractionDigits:4});
      function ehMoeda(nome){nome=nome.toUpperCase();return nome==='VLR.ITEM'||nome==='FRETE'||/^FRT_\d{2}$/.test(nome);}
      function ehQuantidade(nome){nome=nome.toUpperCase();return nome==='QTD PED OBS'||nome==='PENDENTE'||nome==='ESTOQUE'||nome==='EST.DEFEITO'||nome==='DIF +'||nome==='DIF -'||nome==='EST MINIMO'||nome==='ESTOQUE SA'||nome==='EST PINT'||/^QTD_\d{2}$/.test(nome)||/^MT3_\d{2}$/.test(nome);}
      function lerNumeroPtBR(texto){
        texto=(texto||'').toString().trim();
        if(!texto || texto==='-' || texto==='—') return null;
        texto=texto.replace(/\s/g,'').replace(/R\$/g,'');
        if(texto.indexOf(',')>=0) texto=texto.replace(/\./g,'').replace(',','.');
        var numero=Number(texto);
        return Number.isFinite(numero)?numero:null;
      }
      var colunasTotalizaveis={
        'Pendente':1,'Estoque':1,'Estoque SA':1,'Est PINT':1,'Est.Defeito':1,
        'Dif +':1,'Dif -':1,'Vlr.Item':1,'Frete':1,'Est Minimo':1
      };
      for(var n=1;n<=30;n++){
        var sufixo=String(n).padStart(2,'0');
        colunasTotalizaveis['QTD_'+sufixo]=1;
        colunasTotalizaveis['MT3_'+sufixo]=1;
        colunasTotalizaveis['FRT_'+sufixo]=1;
      }
      var totais={}, linhas=tabela.tBodies[0].rows;
      for(var c=0;c<cabecalhos.length;c++){
        var nome=(cabecalhos[c].textContent||'').trim();
        if(colunasTotalizaveis[nome]) totais[c]=0;
      }
      for(var r=0;r<linhas.length;r++){
        var celulas=linhas[r].cells;
        for(var c=0;c<celulas.length&&c<cabecalhos.length;c++){
          var nome=(cabecalhos[c].textContent||'').trim();
          var texto=(celulas[c].textContent||'').trim();
          if(colunasTotalizaveis[nome]){
            var valor=lerNumeroPtBR(texto);
            if(valor!==null) totais[c]+=valor;
          }
          if(!ehMoeda(nome)&&!ehQuantidade(nome)) continue;
          var numero=lerNumeroPtBR(texto);
          if(numero===null) continue;
          celulas[c].textContent=(ehMoeda(nome)?formatoMoeda:formatoQtd).format(numero);
          celulas[c].classList.add('numeric-ptbr');
          if(numero<0) celulas[c].classList.add('negative-value');
          else celulas[c].classList.remove('negative-value');
        }
      }
      var rodape=tabela.tFoot;
      if(!rodape) rodape=tabela.createTFoot();
      rodape.innerHTML='';
      var linhaTotal=rodape.insertRow();
      linhaTotal.className='total-row';
      for(var c=0;c<cabecalhos.length;c++){
        var celula=linhaTotal.insertCell();
        var nome=(cabecalhos[c].textContent||'').trim();
        if(c===0){celula.textContent='TOTAL';celula.classList.add('total-label');}
        else if(Object.prototype.hasOwnProperty.call(totais,c)){
          celula.textContent=(ehMoeda(nome)?formatoMoeda:formatoQtd).format(totais[c]);
          celula.classList.add('numeric-ptbr');
          if(totais[c]<0) celula.classList.add('negative-value');
        }else{celula.textContent='';}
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
  <section class="hybrid-kpi-grid" aria-label="Indicadores do resumo de pedidos">
    <article class="hybrid-kpi-card"><span class="hybrid-kpi-icon kpi-blue">&#9635;</span><div><small>Pedidos no resumo</small><strong id="kpiPedidos">0</strong><em>Pedidos encontrados</em></div></article>
    <article class="hybrid-kpi-card"><span class="hybrid-kpi-icon kpi-teal">&#9632;</span><div><small>Volume total</small><strong id="kpiM3">0,00</strong><em>M³ nos pedidos</em></div></article>
    <article class="hybrid-kpi-card"><span class="hybrid-kpi-icon kpi-violet">&#36;</span><div><small>Valor das notas</small><strong id="kpiNotas">R$ 0,00</strong><em>Total do resumo</em></div></article>
    <article class="hybrid-kpi-card"><span class="hybrid-kpi-icon kpi-amber">&#8644;</span><div><small>Valor dos fretes</small><strong id="kpiFretes">R$ 0,00</strong><em>Total do resumo</em></div></article>
  </section>


  <snk:query var="listaOrdens">
    SELECT TO_CHAR(ordemcarga) AS ordemcarga, roteiro,
           LPAD(TO_CHAR(ordemcarga, 'FM999999'), 6, ' ') || ' - ' || roteiro AS descricao
      FROM tgford
     WHERE situacao = 'A'
       AND ordemcarga > 0
     ORDER BY ordemcarga DESC
  </snk:query>

  <form id="filtersForm" method="post" accept-charset="UTF-8" class="filters-form" onsubmit="return validarFiltros();">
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
    <input type="hidden" id="detailCodprod" name="detailCodprod" value="${codprodDetalhe}">
    <input type="hidden" id="detailNunota" name="detailNunota" value="${nunotaDetalhe}">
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
       oca_14 AS "OCA_14",
       mt3_13 AS "MT3_13",
       frt_13 AS "FRT_13",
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
          <div class="result-info"><strong>Produtos encontrados</strong><div class="summary-heading-actions"><span>Use a rolagem horizontal para consultar todas as Ordens de Carga.</span><button type="button" class="export-csv-button" onclick="exportarProdutosCSV()" title="Exportar todas as colunas e linhas dos produtos encontrados para CSV"><span aria-hidden="true">⇩</span> Exportar CSV</button></div></div>
          <%-- A ordem da grade é definida explicitamente; não depende da iteração do Map retornado pelo Sankhya. --%>
          <% request.setAttribute("colunasGrid", Arrays.asList("CodGrupo|Desc Grupo|Codigo|Marca|Produto|Qtd Ped OBS|Ped Com OBS|Pendente|Estoque|Codpro SA|Setor SA|Estoque SA|Codpro PINT|Est PINT|Est.Defeito|Dif +|Dif -|Situação|Vlr.Item|Frete|Est Minimo|Farol|OCA_01|QTD_01|MT3_01|FRT_01|OCA_02|QTD_02|FRT_02|MT3_02|OCA_03|QTD_03|FRT_03|MT3_03|OCA_04|QTD_04|FRT_04|MT3_04|OCA_05|QTD_05|FRT_05|MT3_05|OCA_06|QTD_06|FRT_06|MT3_06|OCA_07|QTD_07|FRT_07|MT3_07|OCA_08|QTD_08|FRT_08|MT3_08|OCA_09|QTD_09|FRT_09|MT3_09|OCA_10|QTD_10|FRT_10|MT3_10|OCA_11|QTD_11|FRT_11|MT3_11|OCA_12|QTD_12|FRT_12|MT3_12|OCA_13|QTD_13|OCA_14|MT3_13|FRT_13|QTD_14|FRT_14|MT3_14|OCA_15|QTD_15|FRT_15|MT3_15|OCA_16|QTD_16|FRT_16|MT3_16|OCA_17|QTD_17|FRT_17|MT3_17|OCA_18|QTD_18|FRT_18|MT3_18|OCA_19|QTD_19|FRT_19|MT3_19|OCA_20|QTD_20|FRT_20|MT3_20|OCA_21|QTD_21|FRT_21|MT3_21|OCA_22|QTD_22|FRT_22|MT3_22|OCA_23|QTD_23|FRT_23|MT3_23|OCA_24|QTD_24|FRT_24|MT3_24|OCA_25|QTD_25|FRT_25|MT3_25|OCA_26|QTD_26|FRT_26|MT3_26|OCA_27|QTD_27|FRT_27|MT3_27|OCA_28|QTD_28|FRT_28|MT3_28|OCA_29|QTD_29|FRT_29|MT3_29|OCA_30|QTD_30|FRT_30|MT3_30".split("\\|"))); %>
          <div class="table-wrap"><table class="result-table">
            <thead><tr><c:forEach items="${colunasGrid}" var="coluna"><th><c:out value="${coluna}"/></th></c:forEach></tr></thead>
            <tbody>
              <c:forEach items="${dados.rows}" var="row">
                <tr class="detail-select-row${codprodDetalhe eq row.CODIGO ? ' selected-product-row' : ''}" data-codprod="${row.CODIGO}" tabindex="0" role="button" aria-label="Selecionar produto para detalhamento">
                  <c:forEach items="${colunasGrid}" var="coluna">
                    <c:choose>
                      <c:when test="${coluna eq 'Farol'}">
                        <td class="farol-cell">
                          <c:choose>
                            <c:when test="${row[coluna] eq 'RED'}"><span class="farol-dot red" title="Faltando" aria-label="Faltando"></span></c:when>
                            <c:when test="${row[coluna] eq 'YELLOW'}"><span class="farol-dot yellow" title="Atenção" aria-label="Atenção"></span></c:when>
                            <c:when test="${row[coluna] eq 'BLUE'}"><span class="farol-dot blue" title="Sobrando" aria-label="Sobrando"></span></c:when>
                            <c:otherwise><c:out value="${row[coluna]}"/></c:otherwise>
                          </c:choose>
                        </td>
                      </c:when>
                      <c:otherwise>
                        <td><c:out value="${row[coluna]}"/></td>
                      </c:otherwise>
                    </c:choose>
                  </c:forEach>
                </tr>
              </c:forEach>
            </tbody>
          </table></div>
          <c:if test="${not empty codprodDetalhe}">
            <section class="detail-section">
              <div class="detail-heading">
                <div><h3>Detalhamento do produto <c:out value="${codprodDetalhe}"/></h3><p>Pedidos pendentes conforme as Ordens de Carga e a Situação selecionadas.</p></div>
                <span class="detail-filter-note">Produto selecionado na grade acima</span>
              </div>
              <c:catch var="erroDetalhe">
                <snk:query var="dadosDetalhe">
WITH itens_filtrados AS
(
    SELECT cab.codparc,
           par.razaosocial,
           cid.nomecid,
           uf.uf,
           cab.dtneg,
           cab.nunota,
           ite.codprod,
           pro.descrprod,
           pro.m3,
           ite.qtdneg,
           ite.ad_vlrliq,
           ite.ad_vlrunitfrete,
           (ite.qtdneg - ite.qtdentregue - ite.qtdconferida) AS qtdpendente
      FROM tgfcab cab
      INNER JOIN tgfpar par ON par.codparc = cab.codparc
      INNER JOIN tgfite ite ON ite.nunota = cab.nunota
      INNER JOIN tgfpro pro ON pro.codprod = ite.codprod
      INNER JOIN tsicid cid ON cid.codcid = par.codcid
      INNER JOIN tsiufs uf ON uf.coduf = cid.uf
      LEFT JOIN tgford ord ON ord.ordemcarga = cab.ordemcarga
     WHERE cab.tipmov = 'P'
       AND ite.pendente = 'S'
       AND cab.ordemcarga IN (${ocSql})
       AND ite.codprod = ${codprodDetalheSql}
       AND NVL(ord.ad_formconc, 'N') IN (${sitSql})
),
itens_calculados AS
(
    SELECT codparc,
           razaosocial,
           nomecid,
           uf,
           dtneg,
           nunota,
           codprod,
           descrprod,
           qtdpendente AS pendente,
           qtdpendente * m3 AS m3,
           qtdpendente * (ad_vlrliq / NULLIF(qtdneg, 0)) AS valor,
           qtdpendente * ad_vlrunitfrete AS frete
      FROM itens_filtrados
)
SELECT codparc AS CODPARC,
       razaosocial AS RAZAOSOCIAL,
       nomecid AS NOMECID,
       uf AS UF,
       dtneg AS DTNEG,
       nunota AS NUNOTA,
       codprod AS CODPROD,
       descrprod AS DESCRPROD,
       pendente AS PENDENTE,
       m3 AS M3,
       valor AS VALOR,
       frete AS FRETE
  FROM itens_calculados
 ORDER BY nunota
                </snk:query>
              </c:catch>
              <c:choose>
                <c:when test="${not empty erroDetalhe}">
                  <div class="empty-state detail-error"><strong>Não foi possível carregar o detalhamento.</strong><p><c:out value="${erroDetalhe}"/></p></div>
                </c:when>
                <c:when test="${not empty dadosDetalhe.rows}">
                  <div class="detail-table-wrap"><table class="detail-table">
                    <thead><tr><th>Cód. Parceiro</th><th>Parceiro</th><th>Cidade</th><th>UF</th><th>Data Negociação</th><th>NUNOTA</th><th>Código Produto</th><th>Produto</th><th>Pendente</th><th>M³</th><th>Valor</th><th>Frete</th></tr></thead>
                    <tbody><c:forEach items="${dadosDetalhe.rows}" var="det"><tr>
                      <td><c:out value="${det.CODPARC}"/></td><td><c:out value="${det.RAZAOSOCIAL}"/></td><td><c:out value="${det.NOMECID}"/></td><td><c:out value="${det.UF}"/></td><td><c:out value="${det.DTNEG}"/></td><td><c:out value="${det.NUNOTA}"/></td><td><c:out value="${det.CODPROD}"/></td><td><c:out value="${det.DESCRPROD}"/></td><td><c:out value="${det.PENDENTE}"/></td><td><c:out value="${det.M3}"/></td><td><c:out value="${det.VALOR}"/></td><td><c:out value="${det.FRETE}"/></td>
                    </tr></c:forEach></tbody>
                  </table></div>
                </c:when>
                <c:otherwise><div class="empty-state">Nenhum pedido pendente encontrado para este produto com os filtros selecionados.</div></c:otherwise>
              </c:choose>
            </section>
          </c:if>

          <div class="orders-detail-grid<c:if test="${not empty nunotaDetalhe}"> has-selected-detail</c:if>">
          <section class="detail-section orders-summary-section">
            <div class="detail-heading">
              <div><h3>Resumo de pedidos por Ordem de Carga e Situação</h3><p>Consolidado dos pedidos pendentes conforme as Ordens de Carga e a Situação selecionadas.</p></div>
              <div class="summary-heading-actions">
                <span class="detail-filter-note">Filtros P_OC e SIT</span>
                <button type="button" class="export-csv-button" onclick="exportarResumoOrdensCSV()" title="Exportar todas as colunas e linhas do resumo para CSV">
                  <span aria-hidden="true">⇩</span> Exportar CSV
                </button>
              </div>
            </div>
            <c:catch var="erroResumoOrdens">
              <snk:query var="dadosResumoOrdens">
WITH top_operacoes AS
(
    SELECT DISTINCT top.codtipoper,
                    top.dhalter,
                    top.descroper
      FROM tgftop top
),
tabelas_precos AS
(
    SELECT DISTINCT tab.nutab,
                    nta.nometab AS destabprc
      FROM tgftab tab
      INNER JOIN tgfnta nta
              ON nta.codtab = tab.codtab
),
itens_pendentes AS
(
    SELECT cab.nunota,
           cab.codtipoper,
           cab.dhtipoper,
           cab.dtneg,
           cab.codparc,
           cab.ordemcarga,
           ite.nutab,
           ite.codprod,
           ite.qtdneg,
           ite.qtdentregue,
           ite.qtdconferida,
           ite.ad_vlrliq,
           ite.ad_vlrunitfrete,
           pro.m3,
           par.razaosocial,
           cid.nomecid,
           uf.uf,
           ord.ad_formconc,
           (ite.qtdneg - ite.qtdentregue - ite.qtdconferida) AS qtdpendente
      FROM tgfcab cab
      INNER JOIN tgfite ite
              ON ite.nunota = cab.nunota
      INNER JOIN tgfpro pro
              ON pro.codprod = ite.codprod
      INNER JOIN tgfpar par
              ON par.codparc = cab.codparc
      INNER JOIN tsicid cid
              ON cid.codcid = par.codcid
      INNER JOIN tsiufs uf
              ON uf.coduf = cid.uf
      LEFT JOIN tgford ord
             ON ord.ordemcarga = cab.ordemcarga
     WHERE cab.tipmov = 'P'
       AND cab.pendente = 'S'
       AND cab.ordemcarga IN (${ocSql})
       AND NVL(ord.ad_formconc, 'N') IN (${sitSql})
),
dados_calculados AS
(
    SELECT ip.nunota,
           ip.codtipoper,
           top.descroper AS desctop,
           ip.dtneg,
           ip.codparc,
           ip.razaosocial,
           ip.nutab,
           tab.destabprc,
           ip.nomecid || '-' || ip.uf AS cidadeuf,
           ip.m3 * ip.qtdpendente AS totalm3,
           (ip.ad_vlrliq / NULLIF(ip.qtdneg, 0)) * ip.qtdpendente AS vlritem,
           ip.qtdpendente * ip.ad_vlrunitfrete AS vlrfrete
      FROM itens_pendentes ip
      LEFT JOIN top_operacoes top
             ON top.codtipoper = ip.codtipoper
            AND top.dhalter = ip.dhtipoper
      LEFT JOIN tabelas_precos tab
             ON tab.nutab = ip.nutab
)
SELECT dc.codtipoper AS CODTIPOPER,
       dc.desctop AS DESCTOP,
       dc.nunota AS NUNOTA,
       dc.dtneg AS DTNEG,
       dc.codparc AS CODPARC,
       dc.razaosocial AS RAZAOSOCIAL,
       dc.nutab AS NUTAB,
       dc.destabprc AS DESTABPRC,
       dc.cidadeuf AS CIDADEUF,
       SUM(dc.totalm3) AS TOTALM3,
       SUM(dc.vlritem) AS VLRNOTA,
       SUM(dc.vlrfrete) AS VLRFRETE
  FROM dados_calculados dc
 GROUP BY dc.codtipoper,
          dc.desctop,
          dc.nunota,
          dc.dtneg,
          dc.codparc,
          dc.razaosocial,
          dc.nutab,
          dc.destabprc,
          dc.cidadeuf
 ORDER BY dc.nunota,
          dc.dtneg
              </snk:query>
            </c:catch>
            <c:choose>
              <c:when test="${not empty erroResumoOrdens}">
                <div class="empty-state detail-error"><strong>Não foi possível carregar o resumo dos pedidos.</strong><p><c:out value="${erroResumoOrdens}"/></p></div>
              </c:when>
              <c:when test="${not empty dadosResumoOrdens.rows}">
                <div class="detail-table-wrap"><table class="detail-table orders-summary-table">
                  <thead><tr><th>Cód. TOP</th><th>Operação</th><th>NUNOTA</th><th>Data Negociação</th><th>Cód. Parceiro</th><th>Parceiro</th><th>NUTAB</th><th>Tabela de Preço</th><th>Cidade/UF</th><th>Total M³</th><th>Valor Nota</th><th>Valor Frete</th></tr></thead>
                  <tbody><c:forEach items="${dadosResumoOrdens.rows}" var="res">
                    <tr class="summary-selectable-row${nunotaDetalhe eq res.NUNOTA ? ' selected-summary-row' : ''}" data-nunota="${res.NUNOTA}" tabindex="0" role="button" title="Clique para visualizar os itens deste pedido"><td><c:out value="${res.CODTIPOPER}"/></td><td><c:out value="${res.DESCTOP}"/></td><td><c:out value="${res.NUNOTA}"/></td><td><c:out value="${res.DTNEG}"/></td><td><c:out value="${res.CODPARC}"/></td><td><c:out value="${res.RAZAOSOCIAL}"/></td><td><c:out value="${res.NUTAB}"/></td><td><c:out value="${res.DESTABPRC}"/></td><td><c:out value="${res.CIDADEUF}"/></td><td><c:out value="${res.TOTALM3}"/></td><td><c:out value="${res.VLRNOTA}"/></td><td><c:out value="${res.VLRFRETE}"/></td></tr>
                  </c:forEach></tbody>
                </table></div>
              </c:when>
              <c:otherwise><div class="empty-state">Nenhum pedido pendente encontrado para as Ordens de Carga e Situação selecionadas.</div></c:otherwise>
            </c:choose>
          </section>
          <c:if test="${not empty nunotaDetalhe}">
    <section class="detail-section pedido-itens-section">
      <div class="detail-heading">
        <div>
          <h3>Itens pendentes do pedido <c:out value="${nunotaDetalhe}"/></h3>
          <p>Produtos e valores pendentes vinculados à NUNOTA selecionada no resumo de pedidos.</p>
        </div>
        <span class="detail-filter-note">Pedido selecionado</span>
      </div>
      <c:catch var="erroItensPedido">
        <snk:query var="dadosItensPedido">
WITH itens_filtrados AS
(
    SELECT cab.nunota,
           ite.codprod,
           pro.descrprod,
           pro.m3,
           ite.qtdneg,
           ite.qtdentregue,
           ite.qtdconferida,
           ite.ad_vlrliq,
           ite.ad_vlrunitfrete,
           (ite.qtdneg - ite.qtdentregue - ite.qtdconferida) AS qtdpendente
      FROM tgfcab cab
      INNER JOIN tgfite ite
              ON ite.nunota = cab.nunota
      INNER JOIN tgfpro pro
              ON pro.codprod = ite.codprod
     WHERE cab.tipmov = 'P'
       AND cab.pendente = 'S'
       AND ite.pendente = 'S'
       AND cab.nunota = ${nunotaDetalheSql}
),
itens_calculados AS
(
    SELECT nunota,
           codprod,
           descrprod,
           (m3 * qtdpendente) AS m3,
           qtdpendente AS qtdneg,
           qtdpendente * (ad_vlrliq / NULLIF(qtdneg, 0)) AS vlrtot,
           qtdpendente * ad_vlrunitfrete AS vlrfrete
      FROM itens_filtrados
)
SELECT nunota,
       codprod,
       descrprod,
       m3,
       qtdneg,
       vlrtot,
       vlrfrete
  FROM itens_calculados
 ORDER BY codprod
        </snk:query>
      </c:catch>
      <c:choose>
        <c:when test="${not empty erroItensPedido}">
          <div class="empty-state detail-error"><strong>Não foi possível carregar os itens do pedido.</strong><p><c:out value="${erroItensPedido}"/></p></div>
        </c:when>
        <c:when test="${not empty dadosItensPedido.rows}">
          <div class="detail-table-wrap">
            <table class="detail-table pedido-itens-table">
              <thead>
                <tr><th>NUNOTA</th><th>Código Produto</th><th>Descrição do Produto</th><th>M³</th><th>Qtd. Pendente</th><th>Valor Pendente</th><th>Frete Pendente</th></tr>
              </thead>
              <tbody>
                <c:forEach items="${dadosItensPedido.rows}" var="itemPedido">
                  <tr>
                    <td><c:out value="${itemPedido.NUNOTA}"/></td>
                    <td><c:out value="${itemPedido.CODPROD}"/></td>
                    <td><c:out value="${itemPedido.DESCRPROD}"/></td>
                    <td><c:out value="${itemPedido.M3}"/></td>
                    <td><c:out value="${itemPedido.QTDNEG}"/></td>
                    <td><c:out value="${itemPedido.VLRTOT}"/></td>
                    <td><c:out value="${itemPedido.VLRFRETE}"/></td>
                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </c:when>
        <c:otherwise>
          <div class="empty-state">Não existem itens pendentes para o pedido selecionado.</div>
        </c:otherwise>
      </c:choose>
    </section>
  </c:if>
          </div>
        </c:when>
        <c:otherwise><section class="empty-state"><strong>Nenhum registro encontrado.</strong><p>Verifique as Ordens de Carga e a Situação da Conferência selecionadas.</p></section></c:otherwise>
      </c:choose>
    </c:otherwise>
  </c:choose>



</main>
</body>
</html>
