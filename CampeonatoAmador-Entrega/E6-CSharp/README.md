# Aplicação C#

Aplicação de console em C#/.NET 10 com menu principal, CRUD genérico para as 16 tabelas do esquema, execução das dez consultas e exportação de relatório PDF contendo os resultados e amostras das tabelas.

## Configuração

1. Instale o .NET 10 SDK e o SQL Server.
2. Execute `E4_DDL_SQLServer.sql` e `E5_CargaInicial.sql`.
3. Na pasta `CampeonatoAmador`, copie `appsettings.example.json` para `appsettings.json` e ajuste o servidor/credenciais.
4. Execute `dotnet run`.

O CRUD apresenta colunas do banco. Para relações, informe os IDs das chaves estrangeiras. No formulário de inclusão, `~` representa nulo; campo com valor padrão pode ser deixado em branco. Ao editar, Enter preserva o valor e `~` limpa campos anuláveis.

O PDF é salvo em `Relatorios/CampeonatoAmador.pdf`. No menu de consultas, informe a edição e a rodada desejadas. A exportação PDF usa edição 1 e rodada 1 para as consultas parametrizadas, além da data de referência configurada no código.

Dependências NuGet: Microsoft.Data.SqlClient e QuestPDF. O primeiro build precisa restaurar os pacotes NuGet.
