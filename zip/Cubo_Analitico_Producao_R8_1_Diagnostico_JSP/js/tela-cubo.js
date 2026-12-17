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
var rowSel=$('rowDim'),colSel=$('colDim'),measureSel=$('measure');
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
function filtered(){var q=$('search').value.trim().toLocaleLowerCase('pt-BR');if(!q)return {fato:fato,dim:dim};var ids=new Set(dim.filter(d=>[d.CODPROD,d.REFERENCIA,d.DESCPRODUTO,d.LINHA,d.DESCRGRUPOPROD].join(' ').toLocaleLowerCase('pt-BR').includes(q)).map(d=>String(d.CODPROD)));return {fato:fato.filter(f=>ids.has(String(f.CODPROD))),dim:dim.filter(d=>ids.has(String(d.CODPROD)))};}
function render(){var data=filtered(),row=rowSel.value,cols=colSel.value?[colSel.value]:[],measure=measureSel.value,filters={};if(selected)filters[row]=selected;
try{var result=engine.run({fato:data.fato,dimensao:data.dim,rows:[row],columns:cols,measures:[measure],filters:filters});lastRows=result.rows;var colNames=result.columns.length?result.columns:[{key:'Total',label:'Total'}];$('pivotHead').innerHTML='<tr><th>'+esc(dimDefs[row].label)+'</th>'+colNames.map(c=>'<th>'+esc(c.label)+'</th>').join('')+'<th>Total</th></tr>';
var colTotals={},grand=0;colNames.forEach(c=>colTotals[c.key]=0);$('pivotBody').innerHTML=result.rows.length?result.rows.map(r=>{var cells={};r.cells.forEach(c=>cells[c.key]=c.values[measure]||0);var total=0;colNames.forEach(c=>{total+=cells[c.key]||0;colTotals[c.key]+=cells[c.key]||0;});grand+=total;return '<tr data-label="'+esc(r.label)+'" class="'+(selected===r.label?'selected':'')+'"><td><button class="row-link" type="button">'+esc(r.label)+'</button></td>'+colNames.map(c=>'<td class="num">'+fmt(cells[c.key]||0)+'</td>').join('')+'<td class="num total">'+fmt(total)+'</td></tr>';}).join(''):'<tr><td colspan="'+(colNames.length+2)+'">Nenhum registro encontrado.</td></tr>';
$('pivotFoot').innerHTML='<tr><th>TOTAL GERAL</th>'+colNames.map(c=>'<th class="num">'+fmt(colTotals[c.key]||0)+'</th>').join('')+'<th class="num">'+fmt(grand)+'</th></tr>';
Array.prototype.forEach.call($('pivotBody').querySelectorAll('tr[data-label]'),tr=>tr.addEventListener('click',function(){selected=selected===tr.dataset.label?null:tr.dataset.label;render();}));
$('kpiFato').textContent=fmt(data.fato.length);$('kpiDim').textContent=fmt(data.dim.length);$('kpiTotal').textContent=fmt(grand);$('kpiStatus').textContent='Consistente';$('kpiStatus').className='ok';$('tableTitle').textContent=measureDefs[measure].label+' por '+dimDefs[row].label;$('resultCount').textContent=result.rows.length+' agrupamentos · fonte '+result.metadata.source;
var stock=['sumByProduct','stockTotal'].includes(measureDefs[measure].aggregation),products=stock?null:new Set(data.fato.map(f=>String(f.CODPROD)));var details=data.dim.filter(d=>!products||products.has(String(d.CODPROD)));if(selected)details=details.filter(d=>String(d[dimDefs[row].source==='dim'?dimDefs[row].field:'CODPROD'])===selected);
var prodTotals={};data.fato.forEach(f=>prodTotals[f.CODPROD]=(prodTotals[f.CODPROD]||0)+num(f.QTD_PRODUZIDA));$('detailBody').innerHTML=details.slice(0,1000).map(d=>'<tr><td>'+esc(d.CODPROD)+'</td><td>'+esc(d.REFERENCIA)+'</td><td>'+esc(d.DESCPRODUTO)+'</td><td>'+esc(d.LINHA)+'</td><td>'+esc(d.DESC_SET_PRODUCAO)+'</td><td>'+esc(d.DESCTIPOLOGIA)+'</td><td class="num">'+fmt(d.ESTOQUE_DEMAIS_LOCAIS)+'</td><td class="num">'+fmt(d.ESTOQUE_LOCAL_2030000)+'</td><td class="num">'+fmt(prodTotals[d.CODPROD]||0)+'</td></tr>').join('');$('detailCount').textContent=details.length+' produtos'+(details.length>1000?' (primeiros 1.000)':'');
}catch(e){$('kpiStatus').textContent='Erro';$('kpiStatus').className='error';$('pivotBody').innerHTML='<tr><td class="error-message">'+esc(e.message)+'</td></tr>';$('kpiTotal').textContent='—';}}
$('apply').addEventListener('click',function(){selected=null;render();});$('clear').addEventListener('click',function(){$('search').value='';rowSel.value='linha';colSel.value='';measureSel.value='producao';selected=null;render();});$('search').addEventListener('input',function(){selected=null;render();});[rowSel,colSel,measureSel].forEach(el=>el.addEventListener('change',function(){selected=null;render();}));
$('csv').addEventListener('click',function(){var lines=[],head=[dimDefs[rowSel.value].label].concat(lastRows.length&&lastRows[0].cells.length?lastRows[0].cells.map(c=>c.label):['Total']);lines.push(head.map(csv).join(';'));lastRows.forEach(r=>{var m={};r.cells.forEach(c=>m[c.label]=c.values[measureSel.value]||0);lines.push([r.label].concat(head.slice(1).map(h=>m[h]||0)).map(csv).join(';'));});var blob=new Blob(['\ufeff'+lines.join('\r\n')],{type:'text/csv;charset=utf-8;'}),a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='cubo_producao.csv';a.click();URL.revokeObjectURL(a.href);});function csv(v){return '"'+String(v==null?'':v).replace(/"/g,'""')+'"';}
$('kpiFato').textContent=fmt(fato.length);$('kpiDim').textContent=fmt(dim.length);var check=engine.validate(fato,dim);if(!check.valid){$('kpiStatus').textContent='Inconsistente';$('kpiStatus').className='error';$('validationMessage').textContent=check.errors.slice(0,10).join(' | ');$('pivotBody').innerHTML='<tr><td class="error-message">'+esc(check.errors.slice(0,10).join(' | '))+'</td></tr>';return;}$('validationMessage').textContent='Relacionamento CODPROD validado: '+check.factProducts+' produtos da FATO encontrados na DIM. DIM com '+check.distinctProducts+' produtos distintos.';render();
})();
