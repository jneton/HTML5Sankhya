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
  const dateKey=v=>{const s=String(v??'').trim();if(/^\d{2}\/\d{2}\/\d{4}$/.test(s)){const [d,m,y]=s.split('/');return `${y}-${m}-${d}`;}return s.slice(0,10);};
  function validate(fato,dimensao){
    const errors=[],dimMap=new Map();
    if(!Array.isArray(fato)||!Array.isArray(dimensao))return {valid:false,errors:['FATO e DIM devem ser arrays.']};
    dimensao.forEach((d,i)=>{const k=norm(d.CODPROD);if(dimMap.has(k))errors.push(`CODPROD duplicado na DIM: ${k} (linhas ${dimMap.get(k)+1} e ${i+1}).`);else dimMap.set(k,i);});
    const keys=new Set(),missing=new Set();
    fato.forEach((f,i)=>{const p=norm(f.CODPROD);if(!dimMap.has(p))missing.add(p);const k=[p,dateKey(f.DATA_PRODUCAO),norm(f.STATUS_OP)].join('|');if(keys.has(k))errors.push(`Chave de grão repetida na FATO: ${k}.`);keys.add(k);if(!Number.isFinite(Number(String(f.QTD_PRODUZIDA??'').replace(',','.'))))errors.push(`FATO linha ${i+1}: QTD_PRODUZIDA não numérica.`);});
    if(missing.size)errors.push(`${missing.size} produto(s) da FATO não encontrado(s) na DIM: ${[...missing].slice(0,15).join(', ')}${missing.size>15?'...':''}`);
    return {valid:errors.length===0,errors,factRows:fato.length,dimensionRows:dimensao.length,distinctProducts:dimMap.size,factProducts:new Set(fato.map(f=>norm(f.CODPROD))).size,missingProducts:[...missing]};
  }
  function run(cfg){
    const fato=cfg.fato||[],dimensao=cfg.dimensao||[],rows=cfg.rows||['linha'],columns=cfg.columns||[],measures=cfg.measures||['producao'],filters=cfg.filters||{};
    const validation=validate(fato,dimensao);if(!validation.valid)throw new Error('Dados inconsistentes:\n'+validation.errors.slice(0,20).join('\n'));
    if(!rows.length&&!columns.length)throw new Error('Selecione ao menos uma dimensão.');if(!measures.length)throw new Error('Selecione ao menos uma medida.');
    [...rows,...columns].forEach(k=>{if(!DIMENSIONS[k])throw new Error(`Dimensão não reconhecida: ${k}`);});
    measures.forEach(m=>{if(!MEASURES[m])throw new Error(`Medida não reconhecida: ${m}`);});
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
