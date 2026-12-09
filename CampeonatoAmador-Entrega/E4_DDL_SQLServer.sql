/*
 E4 — Decisão sobre a classificação (Tema 12): a tabela de classificação não é
 armazenada. Pontos, vitórias, empates, derrotas, gols pró/contra e saldo são
 derivados dos placares oficiais em Partida, usando apenas jogos com placar.
 O placar de Partida é a fonte oficial; Gol guarda autoria e eventos da súmula.
 A separação permite registrar gol contra e correções administrativas sem
 transformar eventos em uma segunda fonte para o resultado oficial.
 */
IF DB_ID(N'CampeonatoAmador') IS NULL CREATE DATABASE CampeonatoAmador;
GO
USE CampeonatoAmador;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.Pessoa(
 pessoa_id INT IDENTITY(1,1) CONSTRAINT PK_Pessoa PRIMARY KEY,
 nome NVARCHAR(60) NOT NULL,
 sobrenome NVARCHAR(80) NOT NULL,
 data_nascimento DATE NULL,
 telefone NVARCHAR(24) NULL
);
CREATE TABLE dbo.Atleta(
 atleta_id INT CONSTRAINT PK_Atleta PRIMARY KEY,
 posicao NVARCHAR(20) NULL,
 pe_dominante CHAR(1) NULL,
 CONSTRAINT FK_Atleta_Pessoa FOREIGN KEY(atleta_id) REFERENCES dbo.Pessoa(pessoa_id),
 CONSTRAINT CK_Atleta_Pe CHECK(pe_dominante IS NULL OR pe_dominante IN ('D','E','A'))
);
CREATE TABLE dbo.Arbitro(
 arbitro_id INT CONSTRAINT PK_Arbitro PRIMARY KEY,
 registro NVARCHAR(30) NOT NULL,
 nivel NVARCHAR(30) NOT NULL,
 CONSTRAINT FK_Arbitro_Pessoa FOREIGN KEY(arbitro_id) REFERENCES dbo.Pessoa(pessoa_id),
 CONSTRAINT UQ_Arbitro_Registro UNIQUE(registro)
);
CREATE TABLE dbo.Campeonato(
 campeonato_id INT IDENTITY(1,1) CONSTRAINT PK_Campeonato PRIMARY KEY,
 nome NVARCHAR(120) NOT NULL CONSTRAINT UQ_Campeonato_Nome UNIQUE,
 organizacao NVARCHAR(120) NOT NULL,
 cidade NVARCHAR(80) NOT NULL
);
CREATE TABLE dbo.Modalidade(
 modalidade_id INT IDENTITY(1,1) CONSTRAINT PK_Modalidade PRIMARY KEY,
 nome NVARCHAR(60) NOT NULL CONSTRAINT UQ_Modalidade_Nome UNIQUE,
 qtd_jogadores TINYINT NOT NULL,
 CONSTRAINT CK_Modalidade_Qtd CHECK(qtd_jogadores BETWEEN 1 AND 30)
);
CREATE TABLE dbo.Categoria(
 categoria_id INT IDENTITY(1,1) CONSTRAINT PK_Categoria PRIMARY KEY,
 nome NVARCHAR(60) NOT NULL CONSTRAINT UQ_Categoria_Nome UNIQUE,
 idade_minima SMALLINT NOT NULL,
 idade_maxima SMALLINT NOT NULL,
 CONSTRAINT CK_Categoria_Idades CHECK(idade_minima >= 0 AND idade_maxima >= idade_minima AND idade_maxima <= 100)
);
CREATE TABLE dbo.Edicao(
 edicao_id INT IDENTITY(1,1) CONSTRAINT PK_Edicao PRIMARY KEY,
 campeonato_id INT NOT NULL,
 modalidade_id INT NOT NULL,
 categoria_id INT NOT NULL,
 ano SMALLINT NOT NULL,
 data_inicio DATE NOT NULL,
 data_fim DATE NULL,
 status NVARCHAR(12) NOT NULL CONSTRAINT DF_Edicao_Status DEFAULT N'Planejada',
 CONSTRAINT FK_Edicao_Campeonato FOREIGN KEY(campeonato_id) REFERENCES dbo.Campeonato(campeonato_id),
 CONSTRAINT FK_Edicao_Modalidade FOREIGN KEY(modalidade_id) REFERENCES dbo.Modalidade(modalidade_id),
 CONSTRAINT FK_Edicao_Categoria FOREIGN KEY(categoria_id) REFERENCES dbo.Categoria(categoria_id),
 CONSTRAINT UQ_Edicao_Ano UNIQUE(campeonato_id,modalidade_id,categoria_id,ano),
 CONSTRAINT CK_Edicao_Datas CHECK(data_fim IS NULL OR data_fim>=data_inicio),
 CONSTRAINT CK_Edicao_Status CHECK(status IN(N'Planejada',N'Em andamento',N'Encerrada'))
);
CREATE TABLE dbo.[Time](
 time_id INT IDENTITY(1,1) CONSTRAINT PK_Time PRIMARY KEY,
 nome NVARCHAR(100) NOT NULL,
 cidade NVARCHAR(80) NOT NULL,
 responsavel NVARCHAR(120) NULL,
 CONSTRAINT UQ_Time_Nome_Cidade UNIQUE(nome,cidade)
);
CREATE TABLE dbo.InscricaoTime(
 inscricao_id INT IDENTITY(1,1) CONSTRAINT PK_InscricaoTime PRIMARY KEY,
 edicao_id INT NOT NULL,
 time_id INT NOT NULL,
 grupo NVARCHAR(10) NULL,
 CONSTRAINT FK_InscricaoTime_Edicao FOREIGN KEY(edicao_id) REFERENCES dbo.Edicao(edicao_id),
 CONSTRAINT FK_InscricaoTime_Time FOREIGN KEY(time_id) REFERENCES dbo.[Time](time_id),
 CONSTRAINT UQ_InscricaoTime_EdicaoTime UNIQUE(edicao_id,time_id)
);
CREATE TABLE dbo.Vinculo(
 vinculo_id INT IDENTITY(1,1) CONSTRAINT PK_Vinculo PRIMARY KEY,
 atleta_id INT NOT NULL,
 time_id INT NOT NULL,
 data_inicio DATE NOT NULL,
 data_fim DATE NULL,
 CONSTRAINT FK_Vinculo_Atleta FOREIGN KEY(atleta_id) REFERENCES dbo.Atleta(atleta_id),
 CONSTRAINT FK_Vinculo_Time FOREIGN KEY(time_id) REFERENCES dbo.[Time](time_id),
 CONSTRAINT CK_Vinculo_Datas CHECK(data_fim IS NULL OR data_fim>=data_inicio)
);
CREATE UNIQUE INDEX UX_Vinculo_Atual ON dbo.Vinculo(atleta_id) WHERE data_fim IS NULL;
CREATE TABLE dbo.Rodada(
 rodada_id INT IDENTITY(1,1) CONSTRAINT PK_Rodada PRIMARY KEY,
 edicao_id INT NOT NULL,
 numero SMALLINT NOT NULL,
 nome NVARCHAR(60) NOT NULL,
 CONSTRAINT FK_Rodada_Edicao FOREIGN KEY(edicao_id) REFERENCES dbo.Edicao(edicao_id),
 CONSTRAINT UQ_Rodada_Numero UNIQUE(edicao_id,numero),
 CONSTRAINT UQ_Rodada_EdicaoId UNIQUE(edicao_id,rodada_id),
 CONSTRAINT CK_Rodada_Numero CHECK(numero>0)
);
CREATE TABLE dbo.Partida(
 partida_id INT IDENTITY(1,1) CONSTRAINT PK_Partida PRIMARY KEY,
 edicao_id INT NOT NULL,
 rodada_id INT NOT NULL,
 mandante_id INT NOT NULL,
 visitante_id INT NOT NULL,
 arbitro_id INT NULL,
 data_hora DATETIME2(0) NOT NULL,
 local NVARCHAR(120) NULL,
 gols_mandante TINYINT NULL,
 gols_visitante TINYINT NULL,
 CONSTRAINT FK_Partida_Rodada FOREIGN KEY(edicao_id,rodada_id) REFERENCES dbo.Rodada(edicao_id,rodada_id),
 CONSTRAINT FK_Partida_Mandante FOREIGN KEY(edicao_id,mandante_id) REFERENCES dbo.InscricaoTime(edicao_id,time_id),
 CONSTRAINT FK_Partida_Visitante FOREIGN KEY(edicao_id,visitante_id) REFERENCES dbo.InscricaoTime(edicao_id,time_id),
 CONSTRAINT FK_Partida_Arbitro FOREIGN KEY(arbitro_id) REFERENCES dbo.Arbitro(arbitro_id),
 CONSTRAINT UQ_Partida_EdicaoId UNIQUE(edicao_id,partida_id),
 CONSTRAINT CK_Partida_Times CHECK(mandante_id<>visitante_id),
 CONSTRAINT CK_Partida_Placar CHECK((gols_mandante IS NULL AND gols_visitante IS NULL) OR (gols_mandante IS NOT NULL AND gols_visitante IS NOT NULL))
);
CREATE TABLE dbo.Escalacao(
 escalacao_id INT IDENTITY(1,1) CONSTRAINT PK_Escalacao PRIMARY KEY,
 edicao_id INT NOT NULL,
 partida_id INT NOT NULL,
 atleta_id INT NOT NULL,
 time_id INT NOT NULL,
 titular BIT NOT NULL,
 posicao NVARCHAR(20) NULL,
 minuto_entrada TINYINT NULL,
 CONSTRAINT FK_Escalacao_Partida FOREIGN KEY(edicao_id,partida_id) REFERENCES dbo.Partida(edicao_id,partida_id),
 CONSTRAINT FK_Escalacao_Inscricao FOREIGN KEY(edicao_id,time_id) REFERENCES dbo.InscricaoTime(edicao_id,time_id),
 CONSTRAINT FK_Escalacao_Atleta FOREIGN KEY(atleta_id) REFERENCES dbo.Atleta(atleta_id),
 CONSTRAINT UQ_Escalacao_AtletaPartida UNIQUE(partida_id,atleta_id),
 CONSTRAINT CK_Escalacao_Minuto CHECK(minuto_entrada IS NULL OR minuto_entrada<=120),
 CONSTRAINT CK_Escalacao_TitularEntrada CHECK((titular=1 AND minuto_entrada IS NULL) OR (titular=0 AND minuto_entrada IS NOT NULL))
);
CREATE TABLE dbo.Gol(
 gol_id INT IDENTITY(1,1) CONSTRAINT PK_Gol PRIMARY KEY,
 edicao_id INT NOT NULL,
 partida_id INT NOT NULL,
 time_id INT NOT NULL,
 atleta_id INT NOT NULL,
 minuto SMALLINT NOT NULL,
 gol_contra BIT NOT NULL CONSTRAINT DF_Gol_Contra DEFAULT 0,
 CONSTRAINT FK_Gol_Partida FOREIGN KEY(edicao_id,partida_id) REFERENCES dbo.Partida(edicao_id,partida_id),
 CONSTRAINT FK_Gol_Inscricao FOREIGN KEY(edicao_id,time_id) REFERENCES dbo.InscricaoTime(edicao_id,time_id),
 CONSTRAINT FK_Gol_Atleta FOREIGN KEY(atleta_id) REFERENCES dbo.Atleta(atleta_id),
 CONSTRAINT CK_Gol_Minuto CHECK(minuto BETWEEN 0 AND 150)
);
CREATE TABLE dbo.Cartao(
 cartao_id INT IDENTITY(1,1) CONSTRAINT PK_Cartao PRIMARY KEY,
 edicao_id INT NOT NULL,
 partida_id INT NOT NULL,
 atleta_id INT NOT NULL,
 time_id INT NOT NULL,
 tipo CHAR(1) NOT NULL,
 minuto SMALLINT NOT NULL,
 CONSTRAINT FK_Cartao_Partida FOREIGN KEY(edicao_id,partida_id) REFERENCES dbo.Partida(edicao_id,partida_id),
 CONSTRAINT FK_Cartao_Inscricao FOREIGN KEY(edicao_id,time_id) REFERENCES dbo.InscricaoTime(edicao_id,time_id),
 CONSTRAINT FK_Cartao_Atleta FOREIGN KEY(atleta_id) REFERENCES dbo.Atleta(atleta_id),
 CONSTRAINT CK_Cartao_Tipo CHECK(tipo IN('A','V')),
 CONSTRAINT CK_Cartao_Minuto CHECK(minuto BETWEEN 0 AND 150)
);
CREATE TABLE dbo.Suspensao(
 suspensao_id INT IDENTITY(1,1) CONSTRAINT PK_Suspensao PRIMARY KEY,
 edicao_id INT NOT NULL,
 atleta_id INT NOT NULL,
 partida_origem_id INT NULL,
 motivo NVARCHAR(120) NOT NULL,
 partidas_pendentes TINYINT NOT NULL,
 data_registro DATE NOT NULL,
 CONSTRAINT FK_Suspensao_Edicao FOREIGN KEY(edicao_id) REFERENCES dbo.Edicao(edicao_id),
 CONSTRAINT FK_Suspensao_Atleta FOREIGN KEY(atleta_id) REFERENCES dbo.Atleta(atleta_id),
 CONSTRAINT FK_Suspensao_Partida FOREIGN KEY(edicao_id,partida_origem_id) REFERENCES dbo.Partida(edicao_id,partida_id),
 CONSTRAINT CK_Suspensao_Pendentes CHECK(partidas_pendentes<=20)
);

CREATE INDEX IX_Partida_EdicaoData ON dbo.Partida(edicao_id,data_hora);
CREATE INDEX IX_Gol_Partida ON dbo.Gol(partida_id);
CREATE INDEX IX_Cartao_AtletaTipo ON dbo.Cartao(atleta_id,tipo);

GO
CREATE TRIGGER dbo.TR_Vinculo_SemSobreposicao ON dbo.Vinculo AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(
  SELECT 1 FROM inserted i JOIN dbo.Vinculo v ON v.atleta_id=i.atleta_id AND v.vinculo_id<>i.vinculo_id
  WHERE i.data_inicio<=COALESCE(v.data_fim,'9999-12-31') AND v.data_inicio<=COALESCE(i.data_fim,'9999-12-31')
 )
 BEGIN
  ROLLBACK TRANSACTION;
  THROW 51001,'Um atleta nao pode possuir vinculos simultaneos.',1;
 END
END;
GO
CREATE TRIGGER dbo.TR_Escalacao_ValidarVinculo ON dbo.Escalacao AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(
  SELECT 1 FROM inserted i JOIN dbo.Partida p ON p.partida_id=i.partida_id
  WHERE i.time_id NOT IN(p.mandante_id,p.visitante_id)
   OR NOT EXISTS(SELECT 1 FROM dbo.Vinculo v WHERE v.atleta_id=i.atleta_id AND v.time_id=i.time_id
   AND v.data_inicio<=CONVERT(date,p.data_hora) AND (v.data_fim IS NULL OR v.data_fim>=CONVERT(date,p.data_hora)))
 )
 BEGIN
  ROLLBACK TRANSACTION;
  THROW 51002,'Atleta sem vinculo valido com o time na data da partida.',1;
 END
END;
GO
CREATE TRIGGER dbo.TR_Gol_ValidarTimePartida ON dbo.Gol AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(
  SELECT 1 FROM inserted i JOIN dbo.Partida p ON p.partida_id=i.partida_id
  WHERE i.time_id NOT IN(p.mandante_id,p.visitante_id)
   OR NOT EXISTS(SELECT 1 FROM dbo.Vinculo v
      WHERE v.atleta_id=i.atleta_id
       AND v.time_id=CASE WHEN i.gol_contra=1 AND i.time_id=p.mandante_id THEN p.visitante_id
                          WHEN i.gol_contra=1 THEN p.mandante_id ELSE i.time_id END
       AND v.data_inicio<=CONVERT(date,p.data_hora)
       AND (v.data_fim IS NULL OR v.data_fim>=CONVERT(date,p.data_hora)))
 )
 BEGIN ROLLBACK TRANSACTION; THROW 51003,'Autor do gol sem vinculo valido com o time na data da partida.',1; END
END;
GO
CREATE TRIGGER dbo.TR_Cartao_ValidarTimePartida ON dbo.Cartao AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(
  SELECT 1 FROM inserted i JOIN dbo.Partida p ON p.partida_id=i.partida_id
  WHERE i.time_id NOT IN(p.mandante_id,p.visitante_id)
   OR NOT EXISTS(SELECT 1 FROM dbo.Vinculo v
      WHERE v.atleta_id=i.atleta_id AND v.time_id=i.time_id
       AND v.data_inicio<=CONVERT(date,p.data_hora)
       AND (v.data_fim IS NULL OR v.data_fim>=CONVERT(date,p.data_hora)))
 )
 BEGIN ROLLBACK TRANSACTION; THROW 51004,'Atleta do cartao sem vinculo valido com o time na data da partida.',1; END
END;
GO
CREATE TRIGGER dbo.TR_Suspensao_ValidarAmarelos ON dbo.Suspensao AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(
  SELECT 1 FROM inserted i
  WHERE i.motivo=N'Três cartões amarelos na edição'
   AND (SELECT COUNT(*) FROM dbo.Cartao c
        WHERE c.edicao_id=i.edicao_id AND c.atleta_id=i.atleta_id AND c.tipo='A')<3
 )
 BEGIN ROLLBACK TRANSACTION; THROW 51005,'Suspensao por acumulacao exige tres cartoes amarelos na edicao.',1; END
END;
GO
