const assert = require('assert');
const Cubo = require('../js/cubo-producao.js');
const dim = [
  {CODPROD:'10', LINHA:'ACO', ESTOQUE_DEMAIS_LOCAIS:'12', ESTOQUE_LOCAL_2030000:'3'},
  {CODPROD:'20', LINHA:'APD', ESTOQUE_DEMAIS_LOCAIS:'8', ESTOQUE_LOCAL_2030000:'2'}
];
const fato = [
  {CODPROD:'10', DATA_PRODUCAO:'2026-12-01', ANO:'2026', MES:'12', MES_NUMERO:'12', DIA_SEMANA:'TER', STATUS_OP:'FINALIZADO', QTD_PRODUZIDA:'5'},
  {CODPROD:'10', DATA_PRODUCAO:'2026-12-02', ANO:'2026', MES:'12', MES_NUMERO:'12', DIA_SEMANA:'QUA', STATUS_OP:'FINALIZADO', QTD_PRODUZIDA:'7'},
  {CODPROD:'20', DATA_PRODUCAO:'2026-12-01', ANO:'2026', MES:'12', MES_NUMERO:'12', DIA_SEMANA:'TER', STATUS_OP:'EM ANDAMENTO', QTD_PRODUZIDA:'4'}
];
assert.strictEqual(Cubo.validate(fato, dim).valid, true);
let r = Cubo.run({fato, dimensao:dim, rows:['linha'], measures:['producao']});
assert.strictEqual(r.totals.producao, 16);
r = Cubo.run({fato, dimensao:dim, rows:['linha'], measures:['estoqueDemais','estoque2030000','estoqueTotal']});
assert.strictEqual(r.totals.estoqueDemais, 20);
assert.strictEqual(r.totals.estoque2030000, 5);
assert.strictEqual(r.totals.estoqueTotal, 25);
assert.throws(() => Cubo.run({fato, dimensao:dim, rows:['data'], measures:['estoqueDemais']}), /posição atual por produto/);
assert.throws(() => Cubo.validate(fato.concat(fato[0]), dim).valid === false ? (()=>{throw new Error('invalid')})() : null);
console.log('OK: testes de produção, estoque sem multiplicação e bloqueio de dimensão temporal.');
