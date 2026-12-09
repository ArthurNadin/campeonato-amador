# E7 — Registro de execução no SQL Server

Resultados reais obtidos ao executar `E7_Integridade.sql` contra **Microsoft SQL Server 2025 (17.0.4025.3 - Express Edition / LocalDB)** após a execução limpa de `E4_DDL_SQLServer.sql` e `E5_CargaInicial.sql`.

| Caso | Violação esperada | Número real retornado | Mensagem exata retornada |
|---|---|---:|---|
| 1 | FK: inscrição para edição inexistente (`FK_InscricaoTime_Edicao`) | `547` | `The INSERT statement conflicted with the FOREIGN KEY constraint "FK_InscricaoTime_Edicao". The conflict occurred in database "CampeonatoAmador", table "dbo.Edicao", column 'edicao_id'.` |
| 2 | UQ: modalidade com nome repetido (`UQ_Modalidade_Nome`) | `2627` | `Violation of UNIQUE KEY constraint 'UQ_Modalidade_Nome'. Cannot insert duplicate key in object 'dbo.Modalidade'. The duplicate key value is (Futebol de campo).` |
| 3 | CHECK: idade mínima negativa (`CK_Categoria_Idades`) | `547` | `The INSERT statement conflicted with the CHECK constraint "CK_Categoria_Idades". The conflict occurred in database "CampeonatoAmador", table "dbo.Categoria".` |
