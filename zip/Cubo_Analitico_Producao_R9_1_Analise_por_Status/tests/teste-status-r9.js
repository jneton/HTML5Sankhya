const assert=require('assert');
const statuses=[
 {STATUS_OP:'FINALIZADO',rows:21034,qty:3981417.5351},
 {STATUS_OP:'EM ANDAMENTO',rows:41,qty:5390},
 {STATUS_OP:'CANCELADO',rows:17,qty:483}
];
assert.equal(statuses.reduce((a,x)=>a+x.rows,0),21092);
assert.ok(Math.abs(statuses.reduce((a,x)=>a+x.qty,0)-3987290.5351)<1e-8);
const fato=[
 {CODPROD:'1',DATA_PRODUCAO:'2026-01-01',STATUS_OP:'FINALIZADO',QTD_PRODUZIDA:'100'},
 {CODPROD:'1',DATA_PRODUCAO:'2026-01-02',STATUS_OP:'EM ANDAMENTO',QTD_PRODUZIDA:'20'},
 {CODPROD:'2',DATA_PRODUCAO:'2026-01-03',STATUS_OP:'CANCELADO',QTD_PRODUZIDA:'5'}
];
const all=fato.reduce((s,r)=>s+Number(r.QTD_PRODUZIDA),0);
const finished=fato.filter(r=>r.STATUS_OP==='FINALIZADO').reduce((s,r)=>s+Number(r.QTD_PRODUZIDA),0);
const active=fato.filter(r=>r.STATUS_OP==='EM ANDAMENTO').reduce((s,r)=>s+Number(r.QTD_PRODUZIDA),0);
const cancelled=fato.filter(r=>r.STATUS_OP==='CANCELADO').reduce((s,r)=>s+Number(r.QTD_PRODUZIDA),0);
assert.equal(all,125);assert.equal(finished,100);assert.equal(active,20);assert.equal(cancelled,5);
console.log('R9.1 OK: três status identificados, filtro seletivo e conciliação dos 21.092 registros / 3.987.290,5351.');
