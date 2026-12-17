# Arquitetura da integração

```text
Oracle / Sankhya
  ├── Consulta FATO (produção por produto/data/status)
  └── Consulta DIM (uma linha por produto, estoque agregado por CODPROD)
              │
              ▼
      HTML5 JSP (duas snk:query)
              │
              ▼
      Motor JavaScript
        ├── valida CODPROD e grão da FATO
        ├── produção: percorre FATO
        └── estoque: percorre DIM integralmente
              │
              ▼
      Tabela dinâmica / detalhamento / CSV
```

O motor não realiza JOIN físico entre linhas da FATO e estoque. O vínculo por CODPROD serve para validar cobertura e exibir detalhamento, evitando multiplicação do estoque por apontamentos de produção.


## R6 - carregamento dos assets
O JSP executa as consultas e entrega os registros em tabelas HTML ocultas. Os scripts externos `js/cubo-producao.js` e `js/tela-cubo.js` são carregados em sequência ao final do documento. O primeiro registra `window.CuboProducao`; o segundo lê as tabelas e inicializa a interface. O JSP deve ser publicado junto da pasta `js`, preservando os caminhos relativos.


R8: DIM sem filtro fixo de grupo; seletor dinamico de grupo nivel 1 derivado da DIM. O filtro seleciona CODPROD e restringe FATO e DIM em conjunto, mantendo a integridade referencial.


R9.1: o filtro STATUS_OP é client-side e afeta somente a FATO. Medidas de estoque continuam na DIM sem filtro temporal/status.
