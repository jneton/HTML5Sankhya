(function () {
  'use strict';
  var $ = function (id) { return document.getElementById(id); };
  var engine = window.CuboProducao;
  var factHeaders = ['DATA_PRODUCAO','ANO','MES_NUMERO','MES','DIA','DIA_SEMANA','GRUPO_NIVEL_1','DESC_NIVEL_1','GRUPO_NIVEL_2','DESC_NIVEL_2','GRUPO_NIVEL_3','DESC_NIVEL_3','GRUPO_NIVEL_4','DESC_NIVEL_4','CODGRUPOPROD','DESCRGRUPOPROD','LINHA','COD_SETOR_PRODUCAO','DESC_SET_PRODUCAO','CODPROD','REFERENCIA','DESCPRODUTO','CODTIPOLOGIA','DESCTIPOLOGIA','ATIVO','STATUS_OP','QTD_PRODUZIDA'];
  var dimHeaders = ['GRUPO_NIVEL_1','DESC_NIVEL_1','GRUPO_NIVEL_2','DESC_NIVEL_2','GRUPO_NIVEL_3','DESC_NIVEL_3','GRUPO_NIVEL_4','DESC_NIVEL_4','CODGRUPOPROD','DESCRGRUPOPROD','LINHA','COD_SETOR_PRODUCAO','DESC_SETOR_PRODUCAO','CODPROD','REFERENCIA','DESCPRODUTO','CODTIPOLOGIA','DESCTIPOLOGIA','ATIVO','ESTMIN','ESTMAX','ESTOQUE_DEMAIS_LOCAIS','ESTOQUE_LOCAL_2030000'];
  function readTable(id, headers) {
    return Array.prototype.map.call($(id).tBodies[0].rows, function (tr) {
      var o = {}; Array.prototype.forEach.call(tr.cells, function (td, i) { o[headers[i]] = td.textContent.trim(); }); return o;
    });
  }
  var fato = readTable('fatoData', factHeaders), dimensao = readTable('dimData', dimHeaders);
  if (!fato.length || !dimensao.length) { document.getElementById('kpiStatus').textContent = 'Sem dados'; document.getElementById('pivotBody').innerHTML = '<tr><td class="error-message">Uma das consultas não retornou registros. Verifique a execução das consultas no Sankhya.</td></tr>'; document.getElementById('kpiFato').textContent = String(fato.length); document.getElementById('kpiDim').textContent = String(dimensao.length); return; }
  var dimDefs = engine.DIMENSIONS, measureDefs = engine.MEASURES, selected = null, lastRows = [];
  var rowSelect = $('rowDim'), colSelect = $('colDim'), measureSelect = $('measure');
  function addOptions(el, options, first) {
    el.innerHTML = '';
    if (first) { var z = document.createElement('option'); z.value = ''; z.textContent = first; el.appendChild(z); }
    Object.keys(options).forEach(function (k) { var o = document.createElement('option'); o.value = k; o.textContent = options[k]; el.appendChild(o); });
  }
  var dims = {}; Object.keys(dimDefs).forEach(function (k) { dims[k] = dimDefs[k].label; });
  var measures = {}; Object.keys(measureDefs).forEach(function (k) { measures[k] = measureDefs[k].label; });
  addOptions(rowSelect, dims); addOptions(colSelect, dims, 'Sem dimensão'); addOptions(measureSelect, measures);
  rowSelect.value = 'linha'; measureSelect.value = 'producao';
  function esc(v) { return String(v == null ? '' : v).replace(/[&<>"']/g, function (c) { return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); }
  function n(v) { var x = Number(String(v == null ? 0 : v).replace(',', '.')); return Number.isFinite(x) ? x : 0; }
  function fmt(v) { return n(v).toLocaleString('pt-BR', {maximumFractionDigits: 2}); }
  function filteredData() {
    var q = $('search').value.trim().toLocaleLowerCase('pt-BR');
    if (!q) return {fato:fato, dimensao:dimensao};
    var ids = new Set(dimensao.filter(function (d) { return [d.CODPROD,d.REFERENCIA,d.DESCPRODUTO,d.LINHA,d.DESCRGRUPOPROD].join(' ').toLocaleLowerCase('pt-BR').indexOf(q) >= 0; }).map(function(d){return String(d.CODPROD);}));
    return {fato:fato.filter(function(f){return ids.has(String(f.CODPROD));}), dimensao:dimensao.filter(function(d){return ids.has(String(d.CODPROD));})};
  }
  function render() {
    var data = filteredData(), rows = [rowSelect.value], cols = colSelect.value ? [colSelect.value] : [], measure = measureSelect.value;
    var filters = {};
    if (selected) filters[rowSelect.value] = selected;
    try {
      var result = engine.run({fato:data.fato, dimensao:data.dimensao, rows:rows, columns:cols, measures:[measure], filters:filters});
      lastRows = result.rows;
      var colNames = result.columns.length ? result.columns : [{key:'Total',label:'Total'}];
      $('pivotHead').innerHTML = '<tr><th>'+esc(dimDefs[rowSelect.value].label)+'</th>'+colNames.map(function(c){return '<th>'+esc(c.label)+'</th>';}).join('')+'<th>Total</th></tr>';
      var colTotals = {}, grand = 0; colNames.forEach(function(c){colTotals[c.key]=0;});
      $('pivotBody').innerHTML = result.rows.length ? result.rows.map(function(r){
        var cells = {}; r.cells.forEach(function(c){cells[c.key]=c.values[measure]||0;});
        var total = 0; colNames.forEach(function(c){total += cells[c.key]||0; colTotals[c.key] += cells[c.key]||0;}); grand += total;
        return '<tr data-label="'+esc(r.label)+'" class="'+(selected===r.label?'selected':'')+'"><td><button class="row-link" type="button">'+esc(r.label)+'</button></td>'+colNames.map(function(c){return '<td class="num">'+fmt(cells[c.key]||0)+'</td>';}).join('')+'<td class="num total">'+fmt(total)+'</td></tr>';
      }).join('') : '<tr><td colspan="'+(colNames.length+2)+'">Nenhum registro encontrado.</td></tr>';
      $('pivotFoot').innerHTML = '<tr><th>TOTAL GERAL</th>'+colNames.map(function(c){return '<th class="num">'+fmt(colTotals[c.key]||0)+'</th>';}).join('')+'<th class="num">'+fmt(grand)+'</th></tr>';
      Array.prototype.forEach.call($('pivotBody').querySelectorAll('tr[data-label]'), function(tr){tr.addEventListener('click',function(){selected=selected===tr.dataset.label?null:tr.dataset.label;render();});});
      $('kpiFato').textContent = fmt(data.fato.length); $('kpiDim').textContent = fmt(data.dimensao.length); $('kpiTotal').textContent = fmt(grand); $('kpiStatus').textContent = 'Consistente'; $('kpiStatus').className = 'ok';
      $('tableTitle').textContent = measureDefs[measure].label+' por '+dimDefs[rowSelect.value].label; $('resultCount').textContent = result.rows.length+' agrupamentos';
      var productSet = new Set(data.fato.map(function(f){return String(f.CODPROD);}));
      var details = data.dimensao.filter(function(d){return productSet.has(String(d.CODPROD));});
      if (selected) details = details.filter(function(d){return String(d[rowSelect.value==='linha'?'LINHA':(dimDefs[rowSelect.value].source==='dim'?dimDefs[rowSelect.value].field:'CODPROD')])===selected;});
      var prodTotals = {}; data.fato.forEach(function(f){prodTotals[f.CODPROD]=(prodTotals[f.CODPROD]||0)+n(f.QTD_PRODUZIDA);});
      $('detailBody').innerHTML = details.slice(0,1000).map(function(d){return '<tr><td>'+esc(d.CODPROD)+'</td><td>'+esc(d.REFERENCIA)+'</td><td>'+esc(d.DESCPRODUTO)+'</td><td>'+esc(d.LINHA)+'</td><td>'+esc(d.DESC_SETOR_PRODUCAO)+'</td><td>'+esc(d.DESCTIPOLOGIA)+'</td><td class="num">'+fmt(d.ESTOQUE_DEMAIS_LOCAIS)+'</td><td class="num">'+fmt(d.ESTOQUE_LOCAL_2030000)+'</td><td class="num">'+fmt(prodTotals[d.CODPROD]||0)+'</td></tr>';}).join('');
      $('detailCount').textContent = details.length+' produtos'+(details.length>1000?' (primeiros 1.000)':'');
    } catch (e) { $('kpiStatus').textContent='Erro'; $('kpiStatus').className='error'; $('pivotBody').innerHTML='<tr><td class="error-message">'+esc(e.message)+'</td></tr>'; $('kpiTotal').textContent='—'; }
  }
  $('apply').addEventListener('click',function(){selected=null;render();}); $('clear').addEventListener('click',function(){$('search').value='';rowSelect.value='linha';colSelect.value='';measureSelect.value='producao';selected=null;render();});
  $('search').addEventListener('keydown',function(e){if(e.key==='Enter'){selected=null;render();}}); $('search').addEventListener('input',function(){selected=null;render();});
  [rowSelect,colSelect,measureSelect].forEach(function(el){el.addEventListener('change',function(){selected=null;render();});});
  $('csv').addEventListener('click',function(){var lines=[], head=[dimDefs[rowSelect.value].label].concat(lastRows.length&&lastRows[0].cells.length?lastRows[0].cells.map(function(c){return c.label;}):['Total']);lines.push(head.map(csv).join(';'));lastRows.forEach(function(r){var map={};r.cells.forEach(function(c){map[c.label]=c.values[measureSelect.value]||0;});lines.push([r.label].concat(head.slice(1).map(function(h){return map[h]||0;})).map(csv).join(';'));});var blob=new Blob(['\ufeff'+lines.join('\r\n')],{type:'text/csv;charset=utf-8;'});var a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='cubo_producao.csv';a.click();URL.revokeObjectURL(a.href);});
  function csv(v){return '"'+String(v==null?'':v).replace(/"/g,'""')+'"';}
  $('kpiFato').textContent=fmt(fato.length); $('kpiDim').textContent=fmt(dimensao.length);
  var check=engine.validate(fato,dimensao); if(!check.valid){$('kpiStatus').textContent='Inconsistente';$('kpiStatus').className='error';$('pivotBody').innerHTML='<tr><td class="error-message">'+esc(check.errors.slice(0,8).join(' | '))+'</td></tr>';return;} render();
})();
