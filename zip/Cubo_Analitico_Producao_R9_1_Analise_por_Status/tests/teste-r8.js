/* Teste local do motor inline da R8 (executar com: node tests/teste-r8.js) */
const fs = require('fs');
const vm = require('vm');
const jsp = fs.readFileSync(require('path').join(__dirname, '..', 'producao_cube.jsp'), 'utf8');
const scripts = [...jsp.matchAll(/<script>([\s\S]*?)<\/script>/g)];
if (!scripts.length) throw new Error('Nenhum bloco JavaScript inline encontrado no JSP.');
vm.runInThisContext(scripts[0][1]);
const engine = globalThis.CuboProducao;
const fato = [
  { CODPROD: '100', DATA_PRODUCAO: '2026-01-01', STATUS_OP: 'FINALIZADO', QTD_PRODUZIDA: '10' },
  { CODPROD: '200', DATA_PRODUCAO: '2026-01-01', STATUS_OP: 'FINALIZADO', QTD_PRODUZIDA: '20' }
];
const dim = [
  { CODPROD: '100', ESTOQUE_DEMAIS_LOCAIS: '5', ESTOQUE_LOCAL_2030000: '2' },
  { CODPROD: '200', ESTOQUE_DEMAIS_LOCAIS: '7', ESTOQUE_LOCAL_2030000: '3' },
  { CODPROD: '300', ESTOQUE_DEMAIS_LOCAIS: '11', ESTOQUE_LOCAL_2030000: '4' }
];
const validation = engine.validate(fato, dim);
if (!validation.valid) throw new Error(JSON.stringify(validation));
const production = engine.run({ fato, dimensao: dim, rows: ['produto'], measures: ['producao'] });
const stock = engine.run({ fato, dimensao: dim, rows: ['produto'], measures: ['estoqueTotal'] });
if (production.totals.producao !== 30) throw new Error('Total de produção incorreto.');
if (stock.totals.estoqueTotal !== 32) throw new Error('Total de estoque incorreto.');
if (validation.distinctProducts !== 3 || validation.factProducts !== 2) throw new Error('Contagem dimensional incorreta.');
console.log('R8 OK: cobertura FATO/DIM, produção=30, estoque total DIM=32; produto sem produção mantido na DIM.');
