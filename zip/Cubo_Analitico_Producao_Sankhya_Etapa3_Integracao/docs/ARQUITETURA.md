# Arquitetura da integração

- A camada de apresentação é um Gadget HTML5 próprio.
- O JSP usa duas tags `snk:query`, uma para a fato e outra para a dimensão.
- As consultas rodam no contexto de acesso do Sankhya; não há conexão JDBC criada pelo browser.
- O motor JavaScript recebe os resultados como tabelas HTML ocultas e normaliza os registros.
- A FATO tem grão produto + data + status da OP.
- A DIM tem grão de uma linha por produto e contém o snapshot de estoque.
- Medidas de estoque são agregadas por produto e não podem ser analisadas por dimensões temporais/status da FATO, para não multiplicar saldos.

## Limite da primeira integração
A consulta carrega o ano corrente até o mês atual, com todos os grupos. A parametrização de ano/mês/grupo no prompt do Gadget será adicionada depois da primeira homologação do mecanismo `snk:query` no ambiente real.
