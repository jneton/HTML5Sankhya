# Cubo Analítico de Produção — Etapa 1

## Objetivo
Preparar a camada de dados de um cubo analítico independente do Cubo nativo do Sankhya.
O Sankhya/Oracle permanece como origem dos dados. A interface e o mecanismo de análise serão próprios.

## Conteúdo
- `01_FATO_PRODUCAO.sql`: fato normalizado de produção.
- `02_DIM_PRODUTO_ESTOQUE.sql`: cadastro/hierarquia de produto e fotografia do estoque atual.
- `03_DICIONARIO_E_REGRAS.md`: grão, campos, medidas e regras de agregação.
- `04_PLANO_HOMOLOGACAO.md`: validações antes da interface.

## Decisão de modelagem
A consulta original do dashboard apresentava a produção em colunas fixas `Q01` a `Q31`.
Isso é adequado para um relatório mensal, mas limita a análise multidimensional.
A nova fato retorna a data real da produção em uma coluna (`DATA_PRODUCAO`), com ano,
mês, dia e dia da semana derivados dessa data.

### Grão da fato
Uma linha por `CODPROD + DATA_PRODUCAO + STATUS_OP`.
A quantidade é agregada no Oracle nesse grão, permitindo somar por período, grupo,
linha, setor, tipologia, produto e status sem pivotar dias em colunas.

### Estoque separado
O estoque é uma fotografia atual por produto, retornada em consulta separada.
Não deve ser somado diretamente sobre as linhas da fato diária, pois isso repetiria
o saldo do produto para cada data/status com produção.
A camada de aplicação deverá agregar estoque a partir do conjunto de produtos distintos
após aplicar os filtros de produto, nunca a partir da repetição nas linhas da fato.

## Regras preservadas da consulta original
- Somente produtos com estrutura em `TPRLMP` (`CODPRODPA`).
- Classificação da linha por prefixo do grupo: 401=ACO; 402=APD, exceto 40209=SHW; 403=ALU; demais=OUT.
- Ajuste de quantidade dividido por 5 para os `IDIPROC` 96912, 96913, 96914, 96915, 96916, 96917, 97036 e 97037.
- Data de produção baseada em `TRUNC(TPRAPO.AD_DHINICIO)`.
- Setores 12 e 16 mantêm a nomenclatura especial da consulta original.
- Grupo filtrado pelo prefixo de dois dígitos; `00` representa todos.
- Estoque separado entre locais diferentes de 2030000 e local 2030000.

## Campos da fato
- Tempo: `DATA_PRODUCAO`, `ANO`, `MES_NUMERO`, `MES`, `DIA`, `DIA_SEMANA`.
- Hierarquia: `GRUPO_NIVEL_1` a `GRUPO_NIVEL_4` e respectivas descrições.
- Produto: `CODPROD`, `REFERENCIA`, `DESCPRODUTO`, `CODTIPOLOGIA`, `DESCTIPOLOGIA`, `ATIVO`.
- Produção: `LINHA`, `COD_SETOR_PRODUCAO`, `DESC_SET_PRODUCAO`, `STATUS_OP`, `QTD_PRODUZIDA`.

## Medidas e agregações
- `QTD_PRODUZIDA`: SUM.
- Contagem de produtos: COUNT DISTINCT CODPROD.
- Contagem de dias produtivos: COUNT DISTINCT DATA_PRODUCAO, com filtro de quantidade positiva se a regra desejada for "dia com produção".
- Estoques: consultar `02_DIM_PRODUTO_ESTOQUE.sql` e agregar uma vez por CODPROD após filtros.

## Pontos que precisam de homologação
1. Comparar o total mensal de `QTD_PRODUZIDA` com `TOTAL_MES` da consulta original, para os mesmos parâmetros.
2. Comparar totais por produto e mês.
3. Verificar se a separação por `STATUS_OP` preserva o total geral.
4. Comparar estoques por produto com a consulta original.
5. Confirmar se os grupos raiz/folha são classificados corretamente pela hierarquia existente.

## Limitações assumidas nesta etapa
- Não foi possível executar as consultas contra o Oracle do ambiente do cliente.
- As expressões `SANKHYA.OPTION_LABEL` e os campos `AD_*` foram preservados da consulta de origem; sua disponibilidade depende do ambiente.
- A camada de interface, arrastar/soltar, gráficos, exportação e visões salvas será desenvolvida somente após a validação dos dados.
