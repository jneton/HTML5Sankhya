/*
 AUDITORIA DA COMPOSICAO FINANCEIRA - PAINEL GESTAO COMERCIAL v6.1.52 R9
 Empresa 1 | Competencia inicial: dezembro/2026 (parametros editaveis)
 Baseado nas regras encontradas no JSP R9:
 - Grupo 1: TOPs comerciais 1000,1001,1005,1007,9000,9001; itens do grupo
   de produtos 40000000, excluindo a arvore 40209000; ajuste por qtd conferida.
 - Grupos 3, 4 e 5: somente informativos; grupo 5 em movimento D.
 - Grupos 3/4/5: itens elegiveis da arvore 40000000, excluindo 40209000.
 IMPORTANTE:
 - Executar cada SELECT separadamente no DBExplorer/SQL.
 - Parametros Oracle: :P_DATA_INI = DATE '2026-12-01'
                      :P_DATA_FIM = DATE '2027-01-01' (limite exclusivo)
 - O SQL nao altera dados.
 - A consulta nao aplica filtros de representante, cliente, UF, gerencia,
   tipologia ou SKU; primeiro audita o recorte geral exibido na captura.
*/

--------------------------------------------------------------------------------
-- CONSULTA 1 - RESUMO POR GRUPO / TOP
-- Confrontar com os subtotais e cartoes da Composicao Financeira.
--------------------------------------------------------------------------------
WITH
parametros AS (
    SELECT DATE '2026-12-01' AS dt_ini,
           DATE '2027-01-01' AS dt_fim,
           1 AS codemp
      FROM dual
),
grupos_incluidos AS (
    SELECT g.codgrupoprod
      FROM sankhya.tgfgru g
     START WITH g.codgrupoprod = 40000000
   CONNECT BY NOCYCLE PRIOR g.codgrupoprod = g.codgrupai
),
grupos_excluidos AS (
    SELECT g.codgrupoprod
      FROM sankhya.tgfgru g
     START WITH g.codgrupoprod = 40209000
   CONNECT BY NOCYCLE PRIOR g.codgrupoprod = g.codgrupai
),
grupos_elegiveis AS (
    SELECT codgrupoprod FROM grupos_incluidos
    MINUS
    SELECT codgrupoprod FROM grupos_excluidos
),
cabecalhos AS (
    SELECT c.nunota, c.dtneg, c.codtipoper, c.dhtipoper, c.tipmov,
           c.statusnota, c.codparc, c.codvend, c.vlrnota, c.vlrsubst,
           t.ad_grupo, t.descroper
      FROM sankhya.tgfcab c
      JOIN sankhya.tgftop t
        ON t.codtipoper = c.codtipoper
       AND t.dhalter = c.dhtipoper
      CROSS JOIN parametros p
     WHERE c.codemp = p.codemp
       AND c.dtneg >= p.dt_ini
       AND c.dtneg <  p.dt_fim
       AND c.statusnota IN ('A','P','L')
       AND (
            (c.tipmov = 'P'
             AND ((t.ad_grupo = 1 AND c.codtipoper IN (1000,1001,1005,1007,9000,9001))
                   OR t.ad_grupo IN (3,4)))
            OR (c.tipmov = 'D' AND t.ad_grupo = 5)
       )
),
itens_por_produto AS (
    /* Replica a granularidade NUNOTA + CODPROD + PENDENTE da Q43. */
    SELECT i.nunota, i.codprod, i.pendente,
           SUM(i.qtdneg) qtdneg,
           SUM(i.qtdentregue) qtdentregue,
           SUM(i.qtdconferida) qtdconferida,
           SUM(NVL(i.vlrtot,0)-NVL(i.vlrdesc,0)-NVL(i.vlrdescrat,0)) valor_bruto_liq,
           SUM(NVL(i.vlrsubst,0)) valor_st,
           SUM(NVL(i.vlricms,0)) valor_icms,
           SUM(NVL(i.vlrdesc,0)+NVL(i.vlrdescrat,0)) valor_desconto
      FROM sankhya.tgfite i
     GROUP BY i.nunota, i.codprod, i.pendente
),
itens_calculados AS (
    SELECT c.nunota, c.ad_grupo, c.tipmov, c.codtipoper,
           i.codprod, i.qtdneg, i.qtdentregue, i.qtdconferida,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN i.valor_bruto_liq / NULLIF(i.qtdneg,0) * i.qtdentregue
             ELSE i.valor_bruto_liq
           END vlc,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN i.valor_st / NULLIF(i.qtdneg,0) * i.qtdentregue
             ELSE i.valor_st
           END st,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN i.valor_icms / NULLIF(i.qtdneg,0) * i.qtdentregue
             ELSE i.valor_icms
           END icms,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN i.valor_desconto / NULLIF(i.qtdneg,0) * i.qtdentregue
             ELSE i.valor_desconto
           END descontos,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN i.qtdentregue
             ELSE i.qtdneg
           END quantidade
      FROM cabecalhos c
      JOIN itens_por_produto i ON i.nunota = c.nunota
      JOIN sankhya.tgfpro pr ON pr.codprod = i.codprod
     WHERE EXISTS (SELECT 1 FROM grupos_elegiveis ge
                    WHERE ge.codgrupoprod = pr.codgrupoprod)
),
itens_elegiveis AS (
    SELECT *
      FROM itens_calculados
),
por_documento AS (
    SELECT c.nunota, TRUNC(c.dtneg) dtneg, c.tipmov, c.ad_grupo,
           c.codtipoper, c.descroper, c.statusnota, c.codparc, c.codvend,
           c.vlrnota, c.vlrsubst,
           COUNT(DISTINCT i.codprod) skus,
           SUM(NVL(i.quantidade,0)) quantidade,
           SUM(NVL(i.vlc,0)) vlc,
           SUM(NVL(i.st,0)) st,
           SUM(NVL(i.icms,0)) icms,
           SUM(NVL(i.descontos,0)) descontos
      FROM cabecalhos c
      LEFT JOIN itens_elegiveis i ON i.nunota = c.nunota
     GROUP BY c.nunota, TRUNC(c.dtneg), c.tipmov, c.ad_grupo,
              c.codtipoper, c.descroper, c.statusnota, c.codparc,
              c.codvend, c.vlrnota, c.vlrsubst
)
SELECT ad_grupo grupo,
       CASE ad_grupo
         WHEN 1 THEN 'PEDIDOS'
         WHEN 3 THEN 'INVESTIMENTO'
         WHEN 4 THEN 'PEQ DEFEITOS'
         WHEN 5 THEN 'DEVOLUCAO'
       END descricao_grupo,
       tipmov,
       codtipoper,
       descroper operacao,
       COUNT(DISTINCT nunota) documentos,
       SUM(quantidade) quantidade,
       ROUND(SUM(vlc),2) vendas_ou_devolucao_sem_st,
       ROUND(SUM(st),2) st_itens,
       ROUND(SUM(vlc+st),2) total_com_st,
       ROUND(SUM(icms),2) icms_itens,
       ROUND(SUM(descontos),2) descontos_itens,
       ROUND(SUM(vlrnota),2) valor_nota_cabecalho,
       ROUND(SUM(vlrsubst),2) st_cabecalho
  FROM por_documento
 GROUP BY ad_grupo, tipmov, codtipoper, descroper
 ORDER BY ad_grupo, codtipoper;

--------------------------------------------------------------------------------
-- CONSULTA 2 - DOCUMENTOS INDIVIDUAIS
-- Localizar NUNOTA que compoe cada total e comparar cabecalho x itens.
--------------------------------------------------------------------------------
WITH
parametros AS (
    SELECT DATE '2026-12-01' dt_ini, DATE '2027-01-01' dt_fim, 1 codemp FROM dual
),
grupos_incluidos AS (
    SELECT g.codgrupoprod FROM sankhya.tgfgru g
     START WITH g.codgrupoprod = 40000000
   CONNECT BY NOCYCLE PRIOR g.codgrupoprod = g.codgrupai
),
grupos_excluidos AS (
    SELECT g.codgrupoprod FROM sankhya.tgfgru g
     START WITH g.codgrupoprod = 40209000
   CONNECT BY NOCYCLE PRIOR g.codgrupoprod = g.codgrupai
),
grupos_elegiveis AS (
    SELECT codgrupoprod FROM grupos_incluidos
    MINUS SELECT codgrupoprod FROM grupos_excluidos
),
cabecalhos AS (
    SELECT c.nunota, c.dtneg, c.codtipoper, c.dhtipoper, c.tipmov,
           c.statusnota, c.codparc, p.nomeparc, c.codvend, v.apelido,
           c.vlrnota, c.vlrsubst, t.ad_grupo, t.descroper
      FROM sankhya.tgfcab c
      JOIN sankhya.tgftop t
        ON t.codtipoper = c.codtipoper AND t.dhalter = c.dhtipoper
      LEFT JOIN sankhya.tgfpar p ON p.codparc = c.codparc
      LEFT JOIN sankhya.tgfven v ON v.codvend = c.codvend
      CROSS JOIN parametros prm
     WHERE c.codemp = prm.codemp
       AND c.dtneg >= prm.dt_ini AND c.dtneg < prm.dt_fim
       AND c.statusnota IN ('A','P','L')
       AND ((c.tipmov = 'P' AND
             ((t.ad_grupo = 1 AND c.codtipoper IN (1000,1001,1005,1007,9000,9001))
               OR t.ad_grupo IN (3,4)))
            OR (c.tipmov = 'D' AND t.ad_grupo = 5))
),
itens_base AS (
    SELECT c.nunota, c.ad_grupo, c.tipmov, i.sequencia, i.codprod,
           pr.descrprod, pr.codgrupoprod,
           i.qtdneg, i.qtdentregue, i.qtdconferida,
           NVL(i.vlrtot,0) vlrtot,
           NVL(i.vlrdesc,0) vlrdesc,
           NVL(i.vlrdescrat,0) vlrdescrat,
           NVL(i.vlrsubst,0) vlrsubst,
           NVL(i.vlricms,0) vlricms,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN (NVL(i.vlrtot,0)-NVL(i.vlrdesc,0)-NVL(i.vlrdescrat,0))
                    / NULLIF(i.qtdneg,0) * i.qtdentregue
             ELSE NVL(i.vlrtot,0)-NVL(i.vlrdesc,0)-NVL(i.vlrdescrat,0)
           END vlc_calculado,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN NVL(i.vlrsubst,0)/NULLIF(i.qtdneg,0)*i.qtdentregue
             ELSE NVL(i.vlrsubst,0)
           END st_calculado,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN NVL(i.vlricms,0)/NULLIF(i.qtdneg,0)*i.qtdentregue
             ELSE NVL(i.vlricms,0)
           END icms_calculado,
           CASE
             WHEN c.ad_grupo = 1 AND i.qtdconferida > 0
               THEN (NVL(i.vlrdesc,0)+NVL(i.vlrdescrat,0))
                    / NULLIF(i.qtdneg,0)*i.qtdentregue
             ELSE NVL(i.vlrdesc,0)+NVL(i.vlrdescrat,0)
           END desconto_calculado
      FROM cabecalhos c
      JOIN sankhya.tgfite i ON i.nunota = c.nunota
      JOIN sankhya.tgfpro pr ON pr.codprod = i.codprod
     WHERE EXISTS (SELECT 1 FROM grupos_elegiveis ge
                    WHERE ge.codgrupoprod = pr.codgrupoprod)
)
SELECT c.nunota,
       TRUNC(c.dtneg) dtneg,
       c.tipmov,
       c.ad_grupo grupo,
       c.codtipoper,
       c.descroper,
       c.statusnota,
       c.codparc,
       c.nomeparc cliente,
       c.codvend,
       c.apelido representante,
       COUNT(i.sequencia) itens_elegiveis,
       SUM(NVL(i.qtdneg,0)) qtd_negociada,
       SUM(NVL(i.qtdentregue,0)) qtd_entregue,
       SUM(NVL(i.qtdconferida,0)) qtd_conferida,
       ROUND(SUM(NVL(i.vlc_calculado,0)),2) vlc_itens,
       ROUND(SUM(NVL(i.st_calculado,0)),2) st_itens,
       ROUND(SUM(NVL(i.icms_calculado,0)),2) icms_itens,
       ROUND(SUM(NVL(i.desconto_calculado,0)),2) descontos_itens,
       ROUND(c.vlrnota,2) vlrnota_cabecalho,
       ROUND(c.vlrsubst,2) vlrst_cabecalho
  FROM cabecalhos c
  LEFT JOIN itens_base i ON i.nunota = c.nunota
 GROUP BY c.nunota, TRUNC(c.dtneg), c.tipmov, c.ad_grupo,
          c.codtipoper, c.descroper, c.statusnota, c.codparc,
          c.nomeparc, c.codvend, c.apelido, c.vlrnota, c.vlrsubst
 ORDER BY c.ad_grupo, c.codtipoper, c.nunota;
