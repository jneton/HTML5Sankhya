/* Motor multidimensional independente - Oracle 19c / Sankhya HTML5
 * Sem dependencias externas. Compatibilidade ES6+.
 * FATO: CODPROD + DATA_PRODUCAO + STATUS_OP.
 * DIM: uma linha por CODPROD. Estoque nunca e somado a partir da FATO.
 */
(function (root) {
  'use strict';

  const DIMENSIONS = {
    ano: { label: 'Ano', source: 'fato', field: 'ANO' },
    mes: { label: 'Mês', source: 'fato', field: 'MES' },
    mesNumero: { label: 'Mês (número)', source: 'fato', field: 'MES_NUMERO' },
    data: { label: 'Data', source: 'fato', field: 'DATA_PRODUCAO' },
    diaSemana: { label: 'Dia da semana', source: 'fato', field: 'DIA_SEMANA' },
    status: { label: 'Status da OP', source: 'fato', field: 'STATUS_OP' },
    linha: { label: 'Linha', source: 'dim', field: 'LINHA' },
    grupo1: { label: 'Grupo nível 1', source: 'dim', field: 'GRUPO_NIVEL_1' },
    descGrupo1: { label: 'Descrição grupo nível 1', source: 'dim', field: 'DESC_NIVEL_1' },
    grupo2: { label: 'Grupo nível 2', source: 'dim', field: 'GRUPO_NIVEL_2' },
    descGrupo2: { label: 'Descrição grupo nível 2', source: 'dim', field: 'DESC_NIVEL_2' },
    grupo3: { label: 'Grupo nível 3', source: 'dim', field: 'GRUPO_NIVEL_3' },
    descGrupo3: { label: 'Descrição grupo nível 3', source: 'dim', field: 'DESC_NIVEL_3' },
    grupo4: { label: 'Grupo nível 4', source: 'dim', field: 'GRUPO_NIVEL_4' },
    descGrupo4: { label: 'Descrição grupo nível 4', source: 'dim', field: 'DESC_NIVEL_4' },
    codGrupo: { label: 'Código do grupo', source: 'dim', field: 'CODGRUPOPROD' },
    descGrupo: { label: 'Descrição do grupo', source: 'dim', field: 'DESCRGRUPOPROD' },
    setor: { label: 'Setor de produção', source: 'dim', field: 'DESC_SETOR_PRODUCAO' },
    codSetor: { label: 'Código do setor', source: 'dim', field: 'COD_SETOR_PRODUCAO' },
    tipologia: { label: 'Tipologia', source: 'dim', field: 'DESCTIPOLOGIA' },
    codTipologia: { label: 'Código tipologia', source: 'dim', field: 'CODTIPOLOGIA' },
    produto: { label: 'Produto', source: 'dim', field: 'CODPROD' },
    referencia: { label: 'Referência', source: 'dim', field: 'REFERENCIA' },
    descricao: { label: 'Descrição do produto', source: 'dim', field: 'DESCPRODUTO' },
    ativo: { label: 'Produto ativo', source: 'dim', field: 'ATIVO' }
  };

  const MEASURES = {
    producao: { label: 'Produção', source: 'fato', field: 'QTD_PRODUZIDA', aggregation: 'sum' },
    produtosProduzidos: { label: 'Produtos produzidos (distintos)', source: 'fato', field: 'CODPROD', aggregation: 'countDistinct' },
    estoqueDemais: { label: 'Estoque - demais locais', source: 'dim', field: 'ESTOQUE_DEMAIS_LOCAIS', aggregation: 'sumByProduct' },
    estoque2030000: { label: 'Estoque - local 2030000', source: 'dim', field: 'ESTOQUE_LOCAL_2030000', aggregation: 'sumByProduct' },
    estoqueTotal: { label: 'Estoque total', source: 'dim', field: null, aggregation: 'stockTotal' },
    estoqueMinimo: { label: 'Estoque mínimo', source: 'dim', field: 'ESTMIN', aggregation: 'sumByProduct' },
    estoqueMaximo: { label: 'Estoque máximo', source: 'dim', field: 'ESTMAX', aggregation: 'sumByProduct' }
  };

  const norm = v => v === null || v === undefined || String(v).trim() === '' ? '(Não informado)' : String(v).trim();
  const num = v => { const n = Number(String(v ?? '0').replace(',', '.')); return Number.isFinite(n) ? n : 0; };
  const dateKey = v => {
    if (v instanceof Date) return v.toISOString().slice(0, 10);
    const s = String(v ?? '').trim();
    if (/^\d{2}\/\d{2}\/\d{4}$/.test(s)) { const [d,m,y] = s.split('/'); return `${y}-${m}-${d}`; }
    return s.slice(0, 10);
  };

  function validate(fato, dimensao) {
    const errors = [];
    if (!Array.isArray(fato) || !Array.isArray(dimensao)) return { valid: false, errors: ['FATO e DIM devem ser arrays de objetos.'] };
    const dimMap = new Map();
    dimensao.forEach((d, i) => {
      const k = norm(d.CODPROD);
      if (dimMap.has(k)) errors.push(`CODPROD duplicado na DIM: ${k} (linhas ${dimMap.get(k) + 1} e ${i + 1}).`);
      else dimMap.set(k, i);
    });
    const factKeys = new Set();
    fato.forEach((f, i) => {
      const product = norm(f.CODPROD);
      if (!dimMap.has(product)) errors.push(`FATO linha ${i + 1}: produto ${product} não existe na DIM.`);
      const key = [product, dateKey(f.DATA_PRODUCAO), norm(f.STATUS_OP)].join('|');
      if (factKeys.has(key)) errors.push(`Chave de grão repetida na FATO: ${key}.`);
      factKeys.add(key);
      if (!Number.isFinite(Number(String(f.QTD_PRODUZIDA ?? '').replace(',', '.')))) errors.push(`FATO linha ${i + 1}: QTD_PRODUZIDA não numérica.`);
    });
    return { valid: errors.length === 0, errors, factRows: fato.length, dimensionRows: dimensao.length, distinctProducts: dimMap.size };
  }

  function valueOf(row, dimension, dimRow) {
    const def = DIMENSIONS[dimension];
    if (!def) throw new Error(`Dimensão não reconhecida: ${dimension}`);
    return norm((def.source === 'fato' ? row : dimRow)?.[def.field]);
  }

  function run(config) {
    const fato = config.fato || [], dimensao = config.dimensao || [];
    const rows = config.rows || ['linha'];
    const columns = config.columns || [];
    const measures = config.measures || ['producao'];
    const filters = config.filters || {};
    const validation = validate(fato, dimensao);
    if (!validation.valid) throw new Error(`Dados inconsistentes:\n${validation.errors.slice(0, 20).join('\n')}`);
    if (!rows.length && !columns.length) throw new Error('Selecione ao menos uma dimensão em Linhas ou Colunas.');
    if (!measures.length) throw new Error('Selecione ao menos uma medida.');
    measures.forEach(m => { if (!MEASURES[m]) throw new Error(`Medida não reconhecida: ${m}`); });
    [...rows, ...columns].forEach(d => { if (!DIMENSIONS[d]) throw new Error(`Dimensão não reconhecida: ${d}`); });
    const stockMeasures = measures.filter(m => ['sumByProduct', 'stockTotal'].includes(MEASURES[m].aggregation));
    if (stockMeasures.length && [...rows, ...columns].some(k => DIMENSIONS[k].source === 'fato')) {
      throw new Error('Medidas de estoque representam uma posição atual por produto. Remova dimensões temporais/status da FATO (data, ano, mês, dia da semana ou status) para evitar repetir o estoque em vários períodos.');
    }

    const dimMap = new Map(dimensao.map(d => [norm(d.CODPROD), d]));
    const groups = new Map();
    const distinctByCell = new Map();
    const seenStock = new Map();
    let accepted = 0;

    fato.forEach(f => {
      const d = dimMap.get(norm(f.CODPROD));
      if (!d) return;
      const allDims = [...new Set([...rows, ...columns])];
      const vals = {};
      for (const key of allDims) vals[key] = valueOf(f, key, d);
      const filterOk = Object.entries(filters).every(([key, selected]) => {
        if (selected === null || selected === undefined || selected === '' || (Array.isArray(selected) && !selected.length)) return true;
        const actual = vals[key] ?? valueOf(f, key, d);
        return Array.isArray(selected) ? selected.map(String).includes(actual) : actual === String(selected);
      });
      if (!filterOk) return;
      accepted++;
      const rowKey = rows.map(k => vals[k]).join('¦') || 'Geral';
      const colKey = columns.map(k => vals[k]).join('¦') || 'Total';
      const cellKey = `${rowKey}§${colKey}`;
      if (!groups.has(rowKey)) groups.set(rowKey, { key: rowKey, label: rows.map(k => vals[k]).join(' / ') || 'Geral', cells: new Map() });
      const group = groups.get(rowKey);
      if (!group.cells.has(colKey)) group.cells.set(colKey, { key: colKey, label: columns.map(k => vals[k]).join(' / ') || 'Total', values: {}, _products: new Set() });
      const cell = group.cells.get(colKey);
      cell._products.add(norm(f.CODPROD));
      measures.forEach(m => {
        const def = MEASURES[m];
        if (def.aggregation === 'sum') cell.values[m] = (cell.values[m] || 0) + num(f[def.field]);
        if (def.aggregation === 'countDistinct') {
          if (!distinctByCell.has(cellKey)) distinctByCell.set(cellKey, new Set());
          distinctByCell.get(cellKey).add(norm(f[def.field]));
        }
        if (def.aggregation === 'sumByProduct' || def.aggregation === 'stockTotal') {
          // Deduplica por produto dentro da célula: estoque pertence à DIM, não à FATO.
          const stockKey = `${cellKey}§${norm(f.CODPROD)}§${m}`;
          if (!seenStock.has(stockKey)) {
            const amount = def.aggregation === 'stockTotal' ? num(d.ESTOQUE_DEMAIS_LOCAIS) + num(d.ESTOQUE_LOCAL_2030000) : num(d[def.field]);
            cell.values[m] = (cell.values[m] || 0) + amount;
            seenStock.set(stockKey, true);
          }
        }
      });
    });

    groups.forEach(g => g.cells.forEach(c => measures.forEach(m => {
      if (MEASURES[m].aggregation === 'countDistinct') c.values[m] = (distinctByCell.get(`${g.key}§${c.key}`) || new Set()).size;
      if (c.values[m] === undefined) c.values[m] = 0;
    })));

    const resultRows = [...groups.values()].sort((a,b) => a.label.localeCompare(b.label, 'pt-BR', { numeric: true }));
    const colLabels = new Map();
    resultRows.forEach(g => g.cells.forEach(c => colLabels.set(c.key, c.label)));
    const totals = Object.fromEntries(measures.map(m => [m, 0]));
    resultRows.forEach(g => g.cells.forEach(c => measures.forEach(m => {
      if (MEASURES[m].aggregation !== 'countDistinct') totals[m] += c.values[m] || 0;
    })));
    measures.filter(m => MEASURES[m].aggregation === 'countDistinct').forEach(m => {
      const products = new Set();
      fato.forEach(f => {
        const d = dimMap.get(norm(f.CODPROD)); if (!d) return;
        const allDims = [...new Set([...rows, ...columns])];
        const matches = allDims.every(k => { const def = DIMENSIONS[k]; const v = norm((def.source === 'fato' ? f : d)[def.field]); const selected = filters[k]; return selected == null || selected === '' || (Array.isArray(selected) && !selected.length) || (Array.isArray(selected) ? selected.map(String).includes(v) : v === String(selected)); });
        if (matches) products.add(norm(f.CODPROD));
      });
      totals[m] = products.size;
    });
    return {
      rows: resultRows.map(g => ({ key: g.key, label: g.label, cells: [...g.cells.values()].map(c => ({ key: c.key, label: c.label, values: c.values })) })),
      columns: [...colLabels].map(([key,label]) => ({key,label})), totals, measures, rowDimensions: rows, columnDimensions: columns,
      metadata: { acceptedFactRows: accepted, totalFactRows: fato.length, totalDimensionRows: dimensao.length, validation }
    };
  }

  function csvToObjects(text) {
    const lines = String(text).replace(/^\uFEFF/, '').split(/\r?\n/).filter(l => l.trim());
    if (!lines.length) return [];
    const parse = line => { const out=[]; let cur='', q=false; for(let i=0;i<line.length;i++){const ch=line[i]; if(ch==='"' && q && line[i+1]==='"'){cur+='"';i++;} else if(ch==='"'){q=!q;} else if(ch===',' && !q){out.push(cur);cur='';} else cur+=ch;} out.push(cur); return out; };
    const headers = parse(lines.shift()).map(h => h.trim().toUpperCase());
    return lines.map(line => { const vals=parse(line); return Object.fromEntries(headers.map((h,i)=>[h,(vals[i] ?? '').trim()])); });
  }

  root.CuboProducao = { DIMENSIONS, MEASURES, validate, run, csvToObjects };
  if (typeof module !== 'undefined' && module.exports) module.exports = root.CuboProducao;
})(typeof window !== 'undefined' ? window : globalThis);
