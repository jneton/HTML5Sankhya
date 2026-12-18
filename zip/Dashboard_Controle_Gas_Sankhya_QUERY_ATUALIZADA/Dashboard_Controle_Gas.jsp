<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="snk" uri="/WEB-INF/tld/sankhyaUtil.tld" %>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Controle de Gás</title>
    <snk:load/>
    <style>
        :root{--bg:#f4f6f9;--surface:#fff;--ink:#243247;--muted:#718096;--line:#e5eaf0;--blue:#2878c8;--teal:#159b91;--orange:#e69a35;--red:#d95d5d;--green:#26966f;--shadow:0 3px 14px rgba(30,55,90,.07)}
        *{box-sizing:border-box}body{margin:0;padding:18px;background:var(--bg);font-family:Arial,Helvetica,sans-serif;color:var(--ink);font-size:13px}
        .dashboard{max-width:1600px;margin:0 auto}.topbar{display:flex;align-items:center;justify-content:space-between;gap:16px;flex-wrap:wrap;margin-bottom:16px}
        .heading h1{font-size:22px;margin:0 0 5px;font-weight:700}.heading p{margin:0;color:var(--muted);font-size:12px}
        .filters{display:flex;align-items:end;gap:10px;flex-wrap:wrap;background:var(--surface);padding:12px 14px;border:1px solid var(--line);border-radius:10px;box-shadow:var(--shadow)}
        .filter{display:flex;flex-direction:column;gap:5px}.filter label{font-size:11px;color:var(--muted);font-weight:bold;text-transform:uppercase;letter-spacing:.4px}
        select,.refresh{height:34px;border:1px solid #d6dee8;border-radius:6px;background:#fff;padding:0 10px;color:var(--ink);font-size:12px}
        .refresh{border:0;background:var(--blue);color:#fff;font-weight:bold;padding:0 15px;cursor:pointer}.refresh:hover{filter:brightness(.95)}
        .export{height:34px;border:1px solid #159b91;border-radius:6px;background:#fff;color:#117c75;font-weight:bold;padding:0 13px;cursor:pointer;white-space:nowrap}.export:hover{background:#effaf8}.export:disabled{opacity:.45;cursor:not-allowed}
        .status{font-size:11px;color:var(--muted);min-height:16px;margin:0 0 10px}.status.error{color:var(--red)}
        .kpis{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px;margin-bottom:14px}
        .kpi,.panel{background:var(--surface);border:1px solid var(--line);border-radius:10px;box-shadow:var(--shadow)}.kpi{padding:14px 16px;position:relative;overflow:visible;z-index:1;cursor:help}.kpi:hover,.kpi:focus{z-index:20}.kpi:focus{outline:2px solid rgba(40,120,200,.35);outline-offset:2px}.kpi-tooltip{position:absolute;left:14px;top:calc(100% + 9px);width:min(290px,calc(100vw - 48px));padding:10px 12px;background:#243247;color:#fff;border-radius:7px;box-shadow:0 6px 20px rgba(20,35,55,.22);font-size:12px;line-height:1.45;font-weight:normal;text-transform:none;letter-spacing:0;white-space:normal;z-index:30;opacity:0;visibility:hidden;transform:translateY(-4px);transition:opacity .15s ease,transform .15s ease,visibility .15s;pointer-events:none}.kpi:hover .kpi-tooltip,.kpi:focus .kpi-tooltip,.kpi:focus-within .kpi-tooltip{opacity:1;visibility:visible;transform:translateY(0)}.kpi-tooltip:before{content:"";position:absolute;bottom:100%;left:18px;border:6px solid transparent;border-bottom-color:#243247}
        .kpi:before{content:"";position:absolute;left:0;top:0;bottom:0;width:4px;background:var(--blue)}.kpi:nth-child(2):before{background:var(--teal)}.kpi:nth-child(3):before{background:var(--orange)}.kpi:nth-child(4):before{background:var(--red)}
        .kpi-label{font-size:11px;color:var(--muted);text-transform:uppercase;letter-spacing:.45px;font-weight:bold}.kpi-value{font-size:25px;font-weight:700;margin:9px 0 4px;white-space:nowrap}.kpi-foot{font-size:11px;color:var(--muted)}
        .charts{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px;margin-bottom:14px}.panel{padding:14px 16px;min-width:0}.panel.wide{grid-column:1/-1}
        .panel-head{display:flex;align-items:center;justify-content:space-between;gap:10px;margin-bottom:8px}.panel-title{font-size:14px;font-weight:bold;margin:0}.panel-subtitle{font-size:11px;color:var(--muted);margin-top:4px}.legend{display:flex;gap:12px;flex-wrap:wrap;font-size:10px;color:var(--muted)}.legend span{display:flex;align-items:center;gap:5px}.dot{width:8px;height:8px;border-radius:50%;display:inline-block}
        .chart{width:100%;height:245px;display:block;overflow:visible}.chart.large{height:270px}.chart text{font-family:Arial,sans-serif;fill:#7b8797;font-size:10px}.chart .gridline{stroke:#e9edf2;stroke-width:1}.chart .axis{stroke:#cfd7e1;stroke-width:1}.chart .line{fill:none;stroke-width:2.5;stroke-linecap:round;stroke-linejoin:round}.chart .point{stroke:#fff;stroke-width:1.5}
        .table-wrap{overflow:auto;max-height:390px;border:1px solid var(--line);border-radius:7px}table{border-collapse:collapse;width:100%;font-size:11px;white-space:nowrap}thead th{position:sticky;top:0;background:#f0f4f8;color:#526174;text-align:right;padding:10px 9px;font-size:10px;text-transform:uppercase;z-index:1}thead th:first-child,tbody td:first-child{text-align:left}tbody td{text-align:right;padding:9px;border-top:1px solid #edf0f4}tbody tr:hover{background:#f7faff}.positive{color:var(--green)}.negative{color:var(--red)}.empty{padding:35px;text-align:center;color:var(--muted)}
        @media(max-width:900px){.kpis{grid-template-columns:repeat(2,minmax(0,1fr))}.kpi:nth-child(even) .kpi-tooltip{left:auto;right:14px}.kpi:nth-child(even) .kpi-tooltip:before{left:auto;right:18px}.charts{grid-template-columns:1fr}.panel.wide{grid-column:auto}}
        @media(max-width:520px){body{padding:10px}.heading h1{font-size:19px}.kpis{gap:8px}.kpi{padding:12px}.kpi-value{font-size:20px}.filters{width:100%}.filter{flex:1}.filter select{width:100%}.refresh{flex:1}}
    </style>
</head>
<body>
<div class="dashboard">
    <div class="topbar">
        <div class="heading"><h1>Controle e Consumo de Gás</h1><p>Acompanhamento diário dos tanques, estoque, medição e movimentações</p></div>
        <div class="filters">
            <div class="filter"><label for="fAno">Ano</label><select id="fAno"></select></div>
            <div class="filter"><label for="fMes">Mês</label><select id="fMes"><option value="0">Todos os meses</option><option value="1">Janeiro</option><option value="2">Fevereiro</option><option value="3">Março</option><option value="4">Abril</option><option value="5">Maio</option><option value="6">Junho</option><option value="7">Julho</option><option value="8">Agosto</option><option value="9">Setembro</option><option value="10">Outubro</option><option value="11">Novembro</option><option value="12">Dezembro</option></select></div>
            <button class="refresh" id="btnAtualizar" type="button">Atualizar</button>
        </div>
    </div>
    <div id="status" class="status">Selecione o período para carregar os indicadores.</div>
    <section class="kpis">
        <article class="kpi" tabindex="0" aria-describedby="tipSaldo"><div class="kpi-label">Saldo atual Sankhya</div><div class="kpi-value" id="kSaldo">—</div><div class="kpi-foot" id="kSaldoData">Última data do período</div><span class="kpi-tooltip" id="tipSaldo" role="tooltip">Mostra o saldo de gás calculado pelo Sankhya para o produto acompanhado, considerando o estoque e as movimentações registradas. A referência corresponde à última data disponível no período selecionado.</span></article>
        <article class="kpi" tabindex="0" aria-describedby="tipAnalogico"><div class="kpi-label">Medidor analógico</div><div class="kpi-value" id="kAnalogico">—</div><div class="kpi-foot">Leitura calculada dos dois tanques</div><span class="kpi-tooltip" id="tipAnalogico" role="tooltip">Representa a quantidade estimada pelo medidor analógico. O cálculo soma as leituras dos tanques 656 e 657 e multiplica o total pelo fator de conversão 40,18.</span></article>
        <article class="kpi" tabindex="0" aria-describedby="tipDiferenca"><div class="kpi-label">Diferença medidor x Sankhya</div><div class="kpi-value" id="kDiferenca">—</div><div class="kpi-foot">Medidor analógico menos saldo Sankhya</div><span class="kpi-tooltip" id="tipDiferenca" role="tooltip">É a diferença entre o valor do medidor analógico e o saldo Sankhya. Resultado positivo indica medidor acima do saldo; resultado negativo indica medidor abaixo do saldo.</span></article>
        <article class="kpi" tabindex="0" aria-describedby="tipMovimento"><div class="kpi-label">Movimentação no período</div><div class="kpi-value" id="kMovimento">—</div><div class="kpi-foot">Soma das movimentações diárias</div><span class="kpi-tooltip" id="tipMovimento" role="tooltip">Apresenta a soma das movimentações diárias registradas no Sankhya para o produto e o período selecionados. O sinal de entrada ou saída segue a configuração de movimentação do estoque.</span></article>
    </section>
    <section class="charts">
        <article class="panel wide"><div class="panel-head"><div><h2 class="panel-title" id="tituloSaldo">Evolução do saldo</h2><div class="panel-subtitle">Comparativo entre saldo Sankhya e medidor analógico</div></div><div class="legend"><span><i class="dot" style="background:#2878c8"></i>Saldo Sankhya</span><span><i class="dot" style="background:#159b91"></i>Medidor analógico</span></div></div><svg id="chartSaldo" class="chart large" role="img" aria-label="Gráfico de evolução do saldo Sankhya e medidor analógico"></svg></article>
        <article class="panel"><div class="panel-head"><div><h2 class="panel-title">Movimentação de gás</h2><div class="panel-subtitle">Movimentação registrada no Sankhya</div></div></div><div class="legend"><span><i class="dot" style="background:#e69a35"></i>Entrada / saída</span></div><svg id="chartMov" class="chart" role="img" aria-label="Gráfico de movimentação de gás"></svg></article>
        <article class="panel"><div class="panel-head"><div><h2 class="panel-title">Diferença de medição</h2><div class="panel-subtitle">Diferença entre medidor analógico e saldo Sankhya</div></div></div><div class="legend"><span><i class="dot" style="background:#d95d5d"></i>Diferença</span></div><svg id="chartDif" class="chart" role="img" aria-label="Gráfico da diferença de medição"></svg></article>
        <article class="panel wide"><div class="panel-head"><div><h2 class="panel-title">Nível dos tanques</h2><div class="panel-subtitle">Leituras registradas para os tanques 656 e 657</div></div><div class="legend"><span><i class="dot" style="background:#2878c8"></i>Tanque 656</span><span><i class="dot" style="background:#159b91"></i>Tanque 657</span></div></div><svg id="chartTanques" class="chart" role="img" aria-label="Gráfico de leitura dos tanques"></svg></article>
    </section>
    <section class="panel"><div class="panel-head"><div><h2 class="panel-title">Detalhamento diário</h2><div class="panel-subtitle">Leituras e movimentações do período selecionado</div></div><button class="export" id="btnExportarCSV" type="button" disabled>Exportar CSV</button></div><div class="table-wrap"><table><thead><tr><th>Data</th><th>Dia</th><th>Tanque 656</th><th>Tanque 657</th><th>Total tanques</th><th>Medidor analógico</th><th>Saldo Sankhya</th><th>Vazão total</th><th>Med. digital</th><th>Diferença</th><th>Movimentação</th><th>Saída med. vazão</th><th>Saída med. física</th><th>% tanque</th><th>Cód. inclusão</th><th>Usuário inclusão</th><th>Data/hora inclusão</th><th>Cód. alteração</th><th>Usuário alteração</th><th>Data/hora alteração</th></tr></thead><tbody id="tbodyDados"><tr><td colspan="20" class="empty">Aguardando consulta...</td></tr></tbody></table></div></section>
</div>
<script>
(function(){
    'use strict';
    var dados=[];
    var meses=['Jan','Fev','Mar','Abr','Mai','Jun','Jul','Ago','Set','Out','Nov','Dez'];
    var $=function(id){return document.getElementById(id);};
    function fmt(v,d){if(v===null||v===undefined||v==='')return '—';return Number(v).toLocaleString('pt-BR',{minimumFractionDigits:d===undefined?2:d,maximumFractionDigits:d===undefined?2:d});}
    function num(v){var n=Number(v);return Number.isFinite(n)?n:0;}
    function dateBR(s){if(!s)return '';var v=String(s).slice(0,10),p=v.split('-');if(p.length===3)return p[2]+'/'+p[1]+'/'+p[0];var d=new Date(s);return Number.isNaN(d.getTime())?v:d.toLocaleDateString('pt-BR');}
    function dateTimeBR(s){if(s===null||s===undefined||s==='')return '—';var v=String(s);var iso=v.match(/^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}:\d{2}(?::\d{2})?)/);if(iso)return iso[3]+'/'+iso[2]+'/'+iso[1]+' '+iso[4];return v;}
    function esc(v){return String(v===null||v===undefined?'':v).replace(/[&<>\"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','\"':'&quot;',"'":'&#39;'}[c];});}
    function sqlDate(d){return ('0'+d.getDate()).slice(-2)+'/'+('0'+(d.getMonth()+1)).slice(-2)+'/'+d.getFullYear();}
    function setStatus(msg,isError){$('status').textContent=msg;$('status').className='status'+(isError?' error':'');}
    function initYears(){var y=new Date().getFullYear(),s=$('fAno');for(var i=y;i>=Math.max(y-7,2020);i--){var o=document.createElement('option');o.value=i;o.textContent=i;s.appendChild(o);}s.value=y;}

    // Query baseada na regra SQL fornecida: leitura dos tanques no dia (e referência do dia útil anterior para sábado/domingo).
    // O filtro final exibe somente datas cuja soma dos indicadores dos tanques seja maior que zero.
    var SQL_DADOS = `WITH
parametros AS (
    SELECT TRUNC(?) AS data_inicial,
           TRUNC(?) AS data_final
      FROM dual
),
calendario AS (
    SELECT dados.dia,
           TO_CHAR(dados.dia, 'YYYY') AS ano,
           TO_CHAR(dados.dia, 'MM') AS mes,
           TO_CHAR(dados.dia, 'YYYYMM') AS anomes,
           CASE TRUNC(dados.dia) - TRUNC(dados.dia, 'IW')
               WHEN 0 THEN 'SEG' WHEN 1 THEN 'TER' WHEN 2 THEN 'QUA'
               WHEN 3 THEN 'QUI' WHEN 4 THEN 'SEX' WHEN 5 THEN 'SÁB'
               WHEN 6 THEN 'DOM'
           END AS dias
      FROM (
          SELECT p.data_inicial + LEVEL - 1 AS dia
            FROM parametros p
          CONNECT BY LEVEL <= p.data_final - p.data_inicial + 1
      ) dados
),
estoque_atual AS (
    SELECT NVL(SUM(est.estoque), 0) AS estoque
      FROM tgfest est
     WHERE est.codemp = 1 AND est.codprod = 1012
),
movimentacao_diaria AS (
    SELECT ese.dtreferencia AS dia,
           SUM(ese.qtdneg * ese.atualestoque) AS movimentacao
      FROM tgfese ese
     WHERE ese.codemp = 1 AND ese.codprod = 1012
     GROUP BY ese.dtreferencia
),
movimentacao_por_data AS (
    SELECT ese.dtreferencia AS dia,
           SUM(ese.qtdneg * ese.atualestoque) AS movimentacao
      FROM tgfese ese
     WHERE ese.codemp = 1 AND ese.codprod = 1012
       AND ese.dtreferencia IS NOT NULL
     GROUP BY ese.dtreferencia
),
eixo_datas AS (
    SELECT cal.dia, 0 AS movimentacao FROM calendario cal
    UNION ALL
    SELECT mov.dia, mov.movimentacao FROM movimentacao_por_data mov
),
eixo_datas_agregado AS (
    SELECT eixo.dia, SUM(eixo.movimentacao) AS movimentacao
      FROM eixo_datas eixo GROUP BY eixo.dia
),
movimentacao_acumulada AS (
    SELECT eixo.dia,
           SUM(eixo.movimentacao) OVER (
               ORDER BY eixo.dia ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ) AS acumulado
      FROM eixo_datas_agregado eixo
),
total_movimentacao AS (
    SELECT NVL(SUM(mov.movimentacao), 0) AS total FROM movimentacao_por_data mov
),
movimentacao_futura AS (
    SELECT cal.dia, (total.total - NVL(acum.acumulado, 0)) AS entrada_saida
      FROM calendario cal
      INNER JOIN movimentacao_acumulada acum ON acum.dia = cal.dia
      CROSS JOIN total_movimentacao total
),
base_diaria AS (
    SELECT cal.dia, cal.dias, cal.anomes,
           NVL(mov.movimentacao, 0) AS movimento,
           (est.estoque - NVL(fut.entrada_saida, 0)) AS saldo
      FROM calendario cal
      CROSS JOIN estoque_atual est
      LEFT JOIN movimentacao_diaria mov ON mov.dia = cal.dia
      LEFT JOIN movimentacao_futura fut ON fut.dia = cal.dia
),
datas_leitura AS (
    SELECT b.dia, b.dias, b.anomes, b.saldo, b.movimento,
           CASE WHEN b.dias = 'SÁB' THEN b.dia - 1
                WHEN b.dias = 'DOM' THEN b.dia - 2 ELSE b.dia END AS data_referencia
      FROM base_diaria b
),
leituras_calculadas AS (
    SELECT d.dia, d.dias, d.anomes, d.saldo, d.movimento,
           NVL(ctr.tanque_656, 0) AS tanque_656,
           NVL(ctr.tanque_657, 0) AS tanque_657,
           ctr.codusu, usu_inc.nomeusu AS userinc, ctr.dtinclusao,
           ctr.coduso_alt, usu_alt.nomeusu AS useralt, ctr.dtalteracao,
           NVL(ctr.medvazao_ttl, ctrl_ref.medvazao_ttl) AS medvazao_ttl,
           NVL(leitura_anterior.medvazao_ttl, 0) AS vazao_ant,
           NVL(ctr.meddigtanque, ctrl_ref.meddigtanque) AS meddigtanque,
           NVL(leitura_anterior.meddigtanque, 0) AS digtanque_ant,
           COALESCE(ctr.meddigtanqueperc, ctrl_ref.meddigtanqueperc, 0) AS meddigtanqueperc
      FROM datas_leitura d
      LEFT JOIN ad_ctrolgas ctr ON ctr.dtleitura = d.dia
      LEFT JOIN ad_ctrolgas ctrl_ref ON ctrl_ref.dtleitura = d.data_referencia
      LEFT JOIN tsiusu usu_inc ON usu_inc.codusu = ctr.codusu
      LEFT JOIN tsiusu usu_alt ON usu_alt.codusu = ctr.coduso_alt
      OUTER APPLY (
          SELECT a.medvazao_ttl, a.meddigtanque
            FROM ad_ctrolgas a
           WHERE a.dtleitura < d.data_referencia
           ORDER BY a.dtleitura DESC FETCH FIRST 1 ROW ONLY
      ) leitura_anterior
),
resultado AS (
    SELECT l.dia, l.dias, l.anomes, l.codusu, l.userinc, l.dtinclusao,
           l.coduso_alt, l.useralt, l.dtalteracao, l.tanque_656, l.tanque_657,
           (l.tanque_656 + l.tanque_657) AS total_tanque,
           ((l.tanque_656 + l.tanque_657) * 40.18) AS medidor_analogico,
           l.saldo AS saldosankhya, l.vazao_ant,
           NVL(l.medvazao_ttl, l.vazao_ant) AS medvazao_ttl,
           l.digtanque_ant, NVL(l.meddigtanque, l.digtanque_ant) AS meddigtanque,
           (((l.tanque_656 + l.tanque_657) * 40.18) - l.saldo) AS dif_ma_san,
           l.movimento AS movimentosankhya, l.meddigtanqueperc
      FROM leituras_calculadas l
)
SELECT TO_CHAR(r.dia, 'YYYY-MM-DD') AS dia,
       r.dias, r.tanque_656, r.tanque_657, r.total_tanque, r.medidor_analogico,
       r.saldosankhya, r.medvazao_ttl, r.meddigtanque, r.dif_ma_san,
       r.movimentosankhya, (r.vazao_ant - r.medvazao_ttl) AS saimedvaz,
       (r.digtanque_ant - r.meddigtanque) AS saifis, r.meddigtanqueperc,
       r.codusu, r.userinc,
       TO_CHAR(r.dtinclusao, 'DD/MM/YYYY HH24:MI:SS') AS dtinclusao,
       r.coduso_alt, r.useralt,
       TO_CHAR(r.dtalteracao, 'DD/MM/YYYY HH24:MI:SS') AS dtalteracao
  FROM resultado r
 WHERE (r.tanque_656 + r.tanque_657 + r.total_tanque + r.medidor_analogico) > 0
 ORDER BY r.anomes DESC, r.dia DESC`;

    function queryDados(){
        var ano=Number($('fAno').value),mes=Number($('fMes').value);
        var inicio=mes?new Date(ano,mes-1,1):new Date(ano,0,1);
        var fim=mes?new Date(ano,mes,0):new Date(ano,11,31);
        var hoje=new Date();hoje.setHours(0,0,0,0);if(fim>hoje)fim=hoje;
        setStatus('Consultando dados do período...');$('btnAtualizar').disabled=true;
        var params=[{value:sqlDate(inicio),type:'D'},{value:sqlDate(fim),type:'D'}];
        executeQuery(SQL_DADOS,params,function(value){
            try{dados=JSON.parse(value||'[]');if(!Array.isArray(dados))throw new Error('Retorno da consulta inválido.');render();setStatus(dados.length+' dias carregados · '+(mes?meses[mes-1]+' de ':'Ano ') + ano+'.');}
            catch(e){setStatus('Erro ao interpretar o retorno: '+e.message,true);}
            $('btnAtualizar').disabled=false;
        },function(err){setStatus('Erro ao executar consulta: '+err,true);$('btnAtualizar').disabled=false;});
    }
    function aggregate(){
        var map={};dados.forEach(function(r){var dia=String(r.DIA||'');if(dia.length<7)return;var key=dia.slice(0,7);if(!map[key])map[key]={key:key,last:r,mov:0};map[key].last=r;map[key].mov+=num(r.MOVIMENTOSANKHYA);});
        return Object.keys(map).sort().map(function(k){return map[k];});
    }
    function chart(svgId,series,labels,large){
        var svg=$(svgId),w=Math.max(svg.clientWidth||600,320),h=large?270:245,p={l:48,r:14,t:15,b:35},pw=w-p.l-p.r,ph=h-p.t-p.b;
        svg.setAttribute('viewBox','0 0 '+w+' '+h);svg.innerHTML='';
        var all=[];series.forEach(function(s){s.values.forEach(function(v){if(v!==null&&Number.isFinite(v))all.push(v);});});
        if(!all.length){svg.innerHTML='<text x="50%" y="50%" text-anchor="middle">Sem dados para o período</text>';return;}
        var min=Math.min(0,Math.min.apply(null,all)),max=Math.max.apply(null,all);if(min===max){max=min+1;}var pad=(max-min)*.12;min-=pad;max+=pad;
        function x(i){return p.l+(labels.length===1?pw/2:i*pw/(labels.length-1));}function y(v){return p.t+(max-v)*ph/(max-min);}
        for(var g=0;g<=4;g++){var val=max-(max-min)*g/4,yy=y(val);svg.insertAdjacentHTML('beforeend','<line class="gridline" x1="'+p.l+'" y1="'+yy+'" x2="'+(w-p.r)+'" y2="'+yy+'"/><text x="'+(p.l-7)+'" y="'+(yy+3)+'" text-anchor="end">'+fmt(val,0)+'</text>');}
        svg.insertAdjacentHTML('beforeend','<line class="axis" x1="'+p.l+'" y1="'+(h-p.b)+'" x2="'+(w-p.r)+'" y2="'+(h-p.b)+'"/>');
        var step=Math.max(1,Math.ceil(labels.length/(large?12:9)));
        labels.forEach(function(l,i){if(i%step===0||i===labels.length-1)svg.insertAdjacentHTML('beforeend','<text x="'+x(i)+'" y="'+(h-12)+'" text-anchor="middle">'+l+'</text>');});
        series.forEach(function(s){var pts=s.values.map(function(v,i){return v===null?'':x(i)+','+y(v);}).filter(Boolean).join(' ');if(!pts)return;svg.insertAdjacentHTML('beforeend','<polyline class="line" stroke="'+s.color+'" points="'+pts+'"/>');s.values.forEach(function(v,i){if(v!==null)svg.insertAdjacentHTML('beforeend','<circle class="point" cx="'+x(i)+'" cy="'+y(v)+'" r="3.2" fill="'+s.color+'"><title>'+labels[i]+': '+fmt(v)+'</title></circle>');});});
    }
    function barChart(svgId,values,labels){
        var svg=$(svgId),w=Math.max(svg.clientWidth||500,320),h=245,p={l:48,r:14,t:15,b:35},pw=w-p.l-p.r,ph=h-p.t-p.b;svg.setAttribute('viewBox','0 0 '+w+' '+h);svg.innerHTML='';
        if(!values.length){svg.innerHTML='<text x="50%" y="50%" text-anchor="middle">Sem dados para o período</text>';return;}
        var max=Math.max(1,...values.map(Math.abs))*1.15,min=Math.min(0,...values),range=max-min||1;
        for(var g=0;g<=4;g++){var v=max-range*g/4,yy=p.t+(max-v)*ph/range;svg.insertAdjacentHTML('beforeend','<line class="gridline" x1="'+p.l+'" y1="'+yy+'" x2="'+(w-p.r)+'" y2="'+yy+'"/><text x="'+(p.l-7)+'" y="'+(yy+3)+'" text-anchor="end">'+fmt(v,0)+'</text>');}
        var slot=pw/values.length,bw=Math.max(2,Math.min(28,slot*.58)),zero=p.t+(max-0)*ph/range;
        values.forEach(function(v,i){var yy=p.t+(max-v)*ph/range,top=Math.min(yy,zero),hh=Math.max(1,Math.abs(zero-yy)),xx=p.l+i*slot+(slot-bw)/2;svg.insertAdjacentHTML('beforeend','<rect x="'+xx+'" y="'+top+'" width="'+bw+'" height="'+hh+'" rx="2" fill="#e69a35"><title>'+labels[i]+': '+fmt(v)+'</title></rect>');if(i%Math.max(1,Math.ceil(values.length/9))===0||i===values.length-1)svg.insertAdjacentHTML('beforeend','<text x="'+(xx+bw/2)+'" y="'+(h-12)+'" text-anchor="middle">'+labels[i]+'</text>');});
    }
    function csvCell(value){
        if(value===null||value===undefined)return '';
        var text=String(value);
        return '"'+text.replace(/"/g,'""')+'"';
    }
    function csvText(value){
        var text=value===null||value===undefined?'':String(value);
        return /^[=+@\-\t\r]/.test(text)?"'"+text:text;
    }
    function csvNumber(value){
        if(value===null||value===undefined||value==='')return '';
        var n=Number(value);
        return Number.isFinite(n)?String(n).replace('.',','):String(value);
    }
    function exportarCSV(){
        if(!dados.length){setStatus('Não há dados para exportar.',true);return;}
        var headers=['Data','Dia','Tanque 656','Tanque 657','Total tanques','Medidor analógico','Saldo Sankhya','Vazão total','Med. digital','Diferença','Movimentação','Saída med. vazão','Saída med. física','% tanque','Cód. inclusão','Usuário inclusão','Data/hora inclusão','Cód. alteração','Usuário alteração','Data/hora alteração'];
        var rows=dados.slice().reverse().map(function(r){
            return [
                dateBR(r.DIA),r.DIAS||'',csvNumber(r.TANQUE_656),csvNumber(r.TANQUE_657),
                csvNumber(r.TOTAL_TANQUE),csvNumber(r.MEDIDOR_ANALOGICO),csvNumber(r.SALDOSANKHYA),
                csvNumber(r.MEDVAZAO_TTL),csvNumber(r.MEDDIGTANQUE),csvNumber(r.DIF_MA_SAN),
                csvNumber(r.MOVIMENTOSANKHYA),csvNumber(r.SAIMEDVAZ),csvNumber(r.SAIFIS),
                csvNumber(r.MEDDIGTANQUEPERC),r.CODUSU||'',csvText(r.USERINC||''),dateTimeBR(r.DTINCLUSAO)==='—'?'':dateTimeBR(r.DTINCLUSAO),
                r.CODUSO_ALT||'',csvText(r.USERALT||''),dateTimeBR(r.DTALTERACAO)==='—'?'':dateTimeBR(r.DTALTERACAO)
            ].map(csvCell).join(';');
        });
        var csv='\uFEFF'+headers.map(csvCell).join(';')+'\r\n'+rows.join('\r\n');
        var ano=$('fAno').value,mes=Number($('fMes').value);
        var nome='Controle_Gas_'+ano+'_'+(mes?String(mes).padStart(2,'0'):'Todos_Meses')+'.csv';
        var blob=new Blob([csv],{type:'text/csv;charset=utf-8;'});
        var url=URL.createObjectURL(blob),link=document.createElement('a');
        link.href=url;link.download=nome;document.body.appendChild(link);link.click();
        document.body.removeChild(link);setTimeout(function(){URL.revokeObjectURL(url);},1000);
        setStatus(rows.length+' registros exportados para '+nome+'.');
    }
    function render(){
        var monthly=Number($('fMes').value)===0,rows=monthly?aggregate():dados.map(function(r){return {key:String(r.DIA||''),last:r,mov:num(r.MOVIMENTOSANKHYA)};}).filter(function(o){return o.key.length>=10;});
        var latest=dados.length?dados[dados.length-1]:null;
        if(!latest){['kSaldo','kAnalogico','kDiferenca','kMovimento'].forEach(function(id){$(id).textContent='—';});$('tbodyDados').innerHTML='<tr><td colspan="20" class="empty">Nenhum registro encontrado.</td></tr>';$('btnExportarCSV').disabled=true;chart('chartSaldo',[],[],true);barChart('chartMov',[],[]);chart('chartDif',[],[],false);chart('chartTanques',[],[],false);return;}
        var totalMov=dados.reduce(function(a,r){return a+num(r.MOVIMENTOSANKHYA);},0);
        $('kSaldo').textContent=fmt(latest.SALDOSANKHYA);$('kSaldoData').textContent='Referência: '+dateBR(latest.DIA);
        $('kAnalogico').textContent=fmt(latest.MEDIDOR_ANALOGICO);$('kDiferenca').textContent=fmt(latest.DIF_MA_SAN);$('kMovimento').textContent=fmt(totalMov);
        $('tituloSaldo').textContent=monthly?'Evolução mensal do saldo':'Evolução diária do saldo';
        var labels=rows.map(function(o){return monthly?meses[Number(o.key.slice(5,7))-1]:o.key.slice(8,10);});
        chart('chartSaldo',[{color:'#2878c8',values:rows.map(function(o){return num(o.last.SALDOSANKHYA);})},{color:'#159b91',values:rows.map(function(o){return num(o.last.MEDIDOR_ANALOGICO);})}],labels,true);
        barChart('chartMov',rows.map(function(o){return o.mov;}),labels);
        chart('chartDif',[{color:'#d95d5d',values:rows.map(function(o){return num(o.last.DIF_MA_SAN);})}],labels,false);
        chart('chartTanques',[{color:'#2878c8',values:rows.map(function(o){return num(o.last.TANQUE_656);})},{color:'#159b91',values:rows.map(function(o){return num(o.last.TANQUE_657);})}],labels,false);
        $('btnExportarCSV').disabled=dados.length===0;
        $('tbodyDados').innerHTML=dados.slice().reverse().map(function(r){return '<tr><td>'+dateBR(r.DIA)+'</td><td>'+esc(r.DIAS||'')+'</td><td>'+fmt(r.TANQUE_656)+'</td><td>'+fmt(r.TANQUE_657)+'</td><td>'+fmt(r.TOTAL_TANQUE)+'</td><td>'+fmt(r.MEDIDOR_ANALOGICO)+'</td><td>'+fmt(r.SALDOSANKHYA)+'</td><td>'+fmt(r.MEDVAZAO_TTL)+'</td><td>'+fmt(r.MEDDIGTANQUE)+'</td><td class="'+(num(r.DIF_MA_SAN)>=0?'positive':'negative')+'">'+fmt(r.DIF_MA_SAN)+'</td><td>'+fmt(r.MOVIMENTOSANKHYA)+'</td><td>'+fmt(r.SAIMEDVAZ)+'</td><td>'+fmt(r.SAIFIS)+'</td><td>'+fmt(r.MEDDIGTANQUEPERC)+'</td><td>'+esc(r.CODUSU||'—')+'</td><td>'+esc(r.USERINC||'—')+'</td><td>'+esc(dateTimeBR(r.DTINCLUSAO))+'</td><td>'+esc(r.CODUSO_ALT||'—')+'</td><td>'+esc(r.USERALT||'—')+'</td><td>'+esc(dateTimeBR(r.DTALTERACAO))+'</td></tr>';}).join('');
    }
    $('btnAtualizar').addEventListener('click',queryDados);$('fAno').addEventListener('change',queryDados);$('fMes').addEventListener('change',queryDados);$('btnExportarCSV').addEventListener('click',exportarCSV);
    window.addEventListener('resize',function(){if(dados.length)render();});
    initYears();queryDados();
})();
</script>
</body>
</html>
