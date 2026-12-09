USE CampeonatoAmador;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Cada bloco executa a violação dentro de TRY/CATCH e devolve ERROR_NUMBER/ERROR_MESSAGE.
-- Copie os três resultados reais do seu SQL Server para o documento E7 da turma.

-- 1) Integridade referencial: edição inexistente na inscrição.
BEGIN TRY
 INSERT INTO dbo.InscricaoTime(edicao_id,time_id,grupo) VALUES (999999,1,'X');
END TRY BEGIN CATCH
 SELECT N'Referencial' tipo_violacao,ERROR_NUMBER() numero_erro,ERROR_MESSAGE() mensagem_exata;
END CATCH;
GO

-- 2) Chave: repetição do nome único da modalidade.
BEGIN TRY
 INSERT INTO dbo.Modalidade(nome,qtd_jogadores) VALUES ('Futebol de campo',11);
END TRY BEGIN CATCH
 SELECT N'Chave' tipo_violacao,ERROR_NUMBER() numero_erro,ERROR_MESSAGE() mensagem_exata;
END CATCH;
GO

-- 3) Domínio: limite de idade mínimo negativo.
BEGIN TRY
 INSERT INTO dbo.Categoria(nome,idade_minima,idade_maxima) VALUES (N'Inválida',-1,18);
END TRY BEGIN CATCH
 SELECT N'Domínio' tipo_violacao,ERROR_NUMBER() numero_erro,ERROR_MESSAGE() mensagem_exata;
END CATCH;
GO
