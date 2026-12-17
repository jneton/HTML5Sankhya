# Plano de homologação — Etapa 1

Executar as duas consultas no ambiente de homologação, usando os mesmos parâmetros do dashboard atual.

## Cenário A — total mensal
1. Executar a consulta original do dashboard para `:ANO`, `:MES`, `:GRUPO`.
2. Somar `TOTAL_MES` da consulta original.
3. Somar `QTD_PRODUZIDA` da nova fato.
4. Os valores devem coincidir.

## Cenário B — total por produto
Comparar, por `CODPROD`, a soma da nova fato com `TOTAL_MES` da consulta original.

## Cenário C — total por status
Somar `QTD_PRODUZIDA` agrupando por `STATUS_OP`.
A soma de todos os status deve ser igual ao total geral da fato.

## Cenário D — estoque
Comparar `ESTOQUE_DEMAIS_LOCAIS` e `ESTOQUE_LOCAL_2030000` por produto com os valores da consulta original.
Não somar os estoques a partir da fato diária.

## Cenário E — dimensões
Conferir amostras de:
- hierarquia de grupo (níveis 1 a 4);
- linha;
- setor;
- tipologia;
- produto;
- status da OP.

## Critério de aprovação
Não iniciar a interface do cubo até que os totais dos cenários A, B, C e D estejam conciliados.
