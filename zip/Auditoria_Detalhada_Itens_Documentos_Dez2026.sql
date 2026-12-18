/*
 AUDITORIA DETALHADA DE ITENS - DOCUMENTOS SUSPEITOS
 Painel Gestao Comercial v6.1.52 R9 | Empresa 1 | Dezembro/2026
 Documentos identificados na primeira extração:
 239623 (TOP 1000), 236738 (TOP 1000), 239236 (TOP 1004),
 240723 (TOP 1200) e quatro documentos TOP 1009 (comodato) a identificar.

 Executar cada SELECT separadamente.
 Consulta somente leitura. Não altera dados.
 A regra de situação do JSP R9 é STATUSNOTA IN ('A','P','L'); portanto,
 mantém A, P e L. Na planilha recebida havia 13 A e 103 L.
*/

/* -------------------------------------------------------------------------
   CONSULTA 1 - ITENS DOS QUATRO DOCUMENTOS SINALIZADOS
   Exibe todos os itens, não apenas os elegíveis da composição, para permitir
   conferir grupo de produto, valores originais e descontos.
   ------------------------------------------------------------------------- */
SELECT
    c.nunota,
    TRUNC(c.dtneg) AS dtneg,
    c.codemp,
    c.codtipoper,
    t.descroper,
    t.ad_grupo,
    c.tipmov,
    c.statusnota,
    c.codparc,
    p.nomeparc AS cliente,
    i.sequencia,
    i.codprod,
    pr.descrprod,
    pr.codgrupoprod,
    gp.descrgrupoprod,
    i.qtdneg,
    i.qtdentregue,
    i.qtdconferida,
    i.vlrtot,
    i.vlrdesc,
    i.vlrdescrat,
    (NVL(i.vlrdesc,0) + NVL(i.vlrdescrat,0)) AS desconto_total_item,
    (NVL(i.vlrtot,0) - NVL(i.vlrdesc,0) - NVL(i.vlrdescrat,0)) AS valor_liquido_item,
    i.vlrsubst,
    i.vlricms
FROM sankhya.tgfcab c
JOIN sankhya.tgftop t
  ON t.codtipoper = c.codtipoper
 AND t.dhalter = c.dhtipoper
JOIN sankhya.tgfite i
  ON i.nunota = c.nunota
LEFT JOIN sankhya.tgfpar p
  ON p.codparc = c.codparc
LEFT JOIN sankhya.tgfpro pr
  ON pr.codprod = i.codprod
LEFT JOIN sankhya.tgfgru gp
  ON gp.codgrupoprod = pr.codgrupoprod
WHERE c.codemp = 1
  AND c.dtneg >= DATE '2026-12-01'
  AND c.dtneg <  DATE '2027-01-01'
  AND c.statusnota IN ('A','P','L')
  AND c.nunota IN (239623,236738,239236,240723)
ORDER BY c.nunota, i.sequencia;

/* -------------------------------------------------------------------------
   CONSULTA 2 - RESUMO DOS MESMOS DOCUMENTOS
   Confronta soma dos itens com valores do cabeçalho.
   ------------------------------------------------------------------------- */
SELECT
    c.nunota,
    TRUNC(c.dtneg) AS dtneg,
    c.codtipoper,
    t.descroper,
    t.ad_grupo,
    c.tipmov,
    c.statusnota,
    c.codparc,
    p.nomeparc AS cliente,
    COUNT(i.sequencia) AS quantidade_linhas,
    SUM(NVL(i.qtdneg,0)) AS qtd_negociada,
    SUM(NVL(i.qtdentregue,0)) AS qtd_entregue,
    SUM(NVL(i.qtdconferida,0)) AS qtd_conferida,
    ROUND(SUM(NVL(i.vlrtot,0)),2) AS soma_vlrtot_itens,
    ROUND(SUM(NVL(i.vlrdesc,0)),2) AS soma_vlrdesc,
    ROUND(SUM(NVL(i.vlrdescrat,0)),2) AS soma_vlrdescrat,
    ROUND(SUM(NVL(i.vlrdesc,0)+NVL(i.vlrdescrat,0)),2) AS soma_descontos,
    ROUND(SUM(NVL(i.vlrtot,0)-NVL(i.vlrdesc,0)-NVL(i.vlrdescrat,0)),2) AS liquido_itens,
    ROUND(SUM(NVL(i.vlrsubst,0)),2) AS st_itens,
    ROUND(SUM(NVL(i.vlricms,0)),2) AS icms_itens,
    ROUND(c.vlrnota,2) AS vlrnota_cabecalho,
    ROUND(c.vlrsubst,2) AS vlrst_cabecalho
FROM sankhya.tgfcab c
JOIN sankhya.tgftop t
  ON t.codtipoper = c.codtipoper
 AND t.dhalter = c.dhtipoper
JOIN sankhya.tgfite i
  ON i.nunota = c.nunota
LEFT JOIN sankhya.tgfpar p
  ON p.codparc = c.codparc
WHERE c.codemp = 1
  AND c.dtneg >= DATE '2026-12-01'
  AND c.dtneg <  DATE '2027-01-01'
  AND c.statusnota IN ('A','P','L')
  AND c.nunota IN (239623,236738,239236,240723)
GROUP BY c.nunota, TRUNC(c.dtneg), c.codtipoper, t.descroper,
         t.ad_grupo, c.tipmov, c.statusnota, c.codparc, p.nomeparc,
         c.vlrnota, c.vlrsubst
ORDER BY c.nunota;

/* -------------------------------------------------------------------------
   CONSULTA 3 - DOCUMENTOS TOP 1009 (COMODATO)
   Identifica as quatro NUNOTAs citadas na primeira planilha e permite
   verificar os itens e grupos de produtos que não entraram na composição.
   ------------------------------------------------------------------------- */
SELECT
    c.nunota,
    TRUNC(c.dtneg) AS dtneg,
    c.statusnota,
    c.codparc,
    p.nomeparc AS cliente,
    COUNT(i.sequencia) AS linhas_itens,
    ROUND(SUM(NVL(i.vlrtot,0)),2) AS soma_vlrtot_itens,
    ROUND(SUM(NVL(i.vlrdesc,0)+NVL(i.vlrdescrat,0)),2) AS soma_descontos,
    ROUND(SUM(NVL(i.vlrtot,0)-NVL(i.vlrdesc,0)-NVL(i.vlrdescrat,0)),2) AS liquido_itens,
    ROUND(c.vlrnota,2) AS vlrnota_cabecalho,
    ROUND(c.vlrsubst,2) AS vlrst_cabecalho
FROM sankhya.tgfcab c
JOIN sankhya.tgftop t
  ON t.codtipoper = c.codtipoper
 AND t.dhalter = c.dhtipoper
LEFT JOIN sankhya.tgfite i
  ON i.nunota = c.nunota
LEFT JOIN sankhya.tgfpar p
  ON p.codparc = c.codparc
WHERE c.codemp = 1
  AND c.dtneg >= DATE '2026-12-01'
  AND c.dtneg <  DATE '2027-01-01'
  AND c.statusnota IN ('A','P','L')
  AND c.codtipoper = 1009
GROUP BY c.nunota, TRUNC(c.dtneg), c.statusnota, c.codparc,
         p.nomeparc, c.vlrnota, c.vlrsubst
ORDER BY c.nunota;
