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
