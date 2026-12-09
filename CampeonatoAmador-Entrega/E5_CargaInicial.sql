USE CampeonatoAmador;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
SET NOCOUNT ON;

SET IDENTITY_INSERT dbo.Campeonato ON;
INSERT dbo.Campeonato(campeonato_id,nome,organizacao,cidade) VALUES
(1,N'Copa Municipal',N'Liga Amadora Municipal',N'Piracicaba'),
(2,N'Torneio da Primavera',N'Liga Amadora Municipal',N'Piracicaba'),
(3,N'Copa dos Bairros',N'Liga Amadora Municipal',N'Piracicaba'),
(4,N'Taça Integração',N'Liga Amadora Municipal',N'Piracicaba'),
(5,N'Liga Regional',N'Liga Amadora Municipal',N'Piracicaba'),
(6,N'Torneio de Inverno',N'Liga Amadora Municipal',N'Piracicaba'),
(7,N'Copa da Amizade',N'Liga Amadora Municipal',N'Piracicaba'),
(8,N'Taça Cidade',N'Liga Amadora Municipal',N'Piracicaba'),
(9,N'Campeonato de Verão',N'Liga Amadora Municipal',N'Piracicaba'),
(10,N'Copa das Comunidades',N'Liga Amadora Municipal',N'Piracicaba');
SET IDENTITY_INSERT dbo.Campeonato OFF;

SET IDENTITY_INSERT dbo.Modalidade ON;
INSERT dbo.Modalidade(modalidade_id,nome,qtd_jogadores) VALUES
(1,N'Futebol de campo',11),(2,N'Futebol society',7),(3,N'Futsal',5),(4,N'Futebol sete',7),(5,N'Futebol de areia',5),
(6,N'Basquete',5),(7,N'Voleibol',6),(8,N'Handebol',7),(9,N'Rugby sevens',7),(10,N'Futebol cinco',5);
SET IDENTITY_INSERT dbo.Modalidade OFF;

SET IDENTITY_INSERT dbo.Categoria ON;
INSERT dbo.Categoria(categoria_id,nome,idade_minima,idade_maxima) VALUES
(1,N'Adulto',18,45),(2,N'Sub-20',16,20),(3,N'Sub-18',15,18),(4,N'Sub-16',13,16),(5,N'Sub-14',11,14),
(6,N'Sub-12',9,12),(7,N'Veterano 35+',35,60),(8,N'Feminino adulto',16,50),(9,N'Misto adulto',16,60),(10,N'Livre',14,70);
SET IDENTITY_INSERT dbo.Categoria OFF;

SET IDENTITY_INSERT dbo.[Time] ON;
INSERT dbo.[Time](time_id,nome,cidade,responsavel) VALUES
(1,N'Estrela Azul',N'Piracicaba',N'Rafael Lima'),(2,N'União Central',N'Piracicaba',N'Caio Santos'),
(3,N'Atlético Paulista',N'Piracicaba',N'Bruno Alves'),(4,N'Vila Nova',N'Piracicaba',N'Marcos Rocha'),
(5,N'Juventude',N'Piracicaba',N'Lucas Melo'),(6,N'Fênix FC',N'Piracicaba',N'Pedro Costa'),
(7,N'Racing Piracicaba',N'Piracicaba',N'Felipe Souza'),(8,N'Operário',N'Piracicaba',N'André Lima'),
(9,N'Guarani do Norte',N'Piracicaba',N'João Prado'),(10,N'Bandeirantes',N'Piracicaba',N'Victor Nunes'),
(11,N'Novatos do Vale',N'Piracicaba',N'Atleta sem jogos');
SET IDENTITY_INSERT dbo.[Time] OFF;

SET IDENTITY_INSERT dbo.Pessoa ON;
INSERT dbo.Pessoa(pessoa_id,nome,sobrenome,data_nascimento,telefone) VALUES
(1,N'Rafael',N'Lima','1992-02-14',N'19990000001'),(2,N'Daniel',N'Oliveira','1991-07-03',N'19990000002'),
(3,N'Caio',N'Santos','1993-11-21',N'19990000003'),(4,N'Enzo',N'Ribeiro','1990-05-18',N'19990000004'),
(5,N'Bruno',N'Alves','1992-09-12',N'19990000005'),(6,N'Gustavo',N'Ferreira','1991-01-30',N'19990000006'),
(7,N'Marcos',N'Rocha','1993-04-08',N'19990000007'),(8,N'Vitor',N'Barbosa','1990-08-22',N'19990000008'),
(9,N'Lucas',N'Melo','1992-06-16',N'19990000009'),(10,N'Pedro',N'Costa','1993-12-01',N'19990000010'),
(11,N'Felipe',N'Souza','1991-03-09',N'19990000011'),(12,N'André',N'Lima','1990-10-27',N'19990000012'),
(13,N'João',N'Prado','1993-07-19',N'19990000013'),(14,N'Victor',N'Nunes','1992-02-05',N'19990000014'),
(15,N'Arthur',N'Campos','1991-12-11',N'19990000015'),(16,N'Heitor',N'Pires','1990-08-17',N'19990000016'),
(17,N'Gabriel',N'Moraes','1993-05-25',N'19990000017'),(18,N'Leandro',N'Barros','1992-03-31',N'19990000018'),
(19,N'Pablo',N'Cardoso','1991-09-06',N'19990000019'),(20,N'Igor',N'Freitas','1990-01-12',N'19990000020'),
(21,N'Claudio',N'Mendes','1972-02-01',N'19990000021'),(22,N'Roberto',N'Faria','1975-04-02',N'19990000022'),
(23,N'Alexandre',N'Borges','1970-06-03',N'19990000023'),(24,N'Fernando',N'Dias','1978-08-04',N'19990000024'),
(25,N'Paulo',N'Gomes','1974-10-05',N'19990000025'),(26,N'Ricardo',N'Veras','1976-12-06',N'19990000026'),
(27,N'Wilson',N'Ramos','1973-03-07',N'19990000027'),(28,N'Celso',N'Batista','1971-05-08',N'19990000028'),
(29,N'Edson',N'Pinto','1977-07-09',N'19990000029'),(30,N'Beto',N'Cardoso','1979-09-10',N'19990000030'),
(31,N'Mateus',N'Prado','1980-01-15',N'19990000031'),(32,N'Alex',N'Novais','1992-06-10',N'19990000032');
SET IDENTITY_INSERT dbo.Pessoa OFF;
INSERT dbo.Atleta(atleta_id,posicao,pe_dominante)
SELECT v.id,CASE WHEN v.id%4=1 THEN N'Goleiro' WHEN v.id%4=2 THEN N'Defensor' WHEN v.id%4=3 THEN N'Meio-campo' ELSE N'Atacante' END,CASE WHEN v.id%2=0 THEN 'D' ELSE 'E' END
FROM (VALUES(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15),(16),(17),(18),(19),(20),(32)) v(id);
INSERT dbo.Arbitro(arbitro_id,registro,nivel)
SELECT v.id,CONCAT(N'ARB-',FORMAT(v.id-20,'00')),CASE WHEN v.id%2=0 THEN N'Estadual' ELSE N'Municipal' END
FROM (VALUES(21),(22),(23),(24),(25),(26),(27),(28),(29),(30),(31)) v(id);

SET IDENTITY_INSERT dbo.Edicao ON;
INSERT dbo.Edicao(edicao_id,campeonato_id,modalidade_id,categoria_id,ano,data_inicio,data_fim,status)
SELECT v.id,v.id,1,1,2027-v.id,DATEFROMPARTS(2027-v.id,3,1),DATEFROMPARTS(2027-v.id,12,31),CASE WHEN v.id=1 THEN N'Em andamento' ELSE N'Encerrada' END
FROM (VALUES(1),(2),(3),(4),(5),(6),(7),(8),(9),(10)) v(id);
SET IDENTITY_INSERT dbo.Edicao OFF;

INSERT dbo.InscricaoTime(edicao_id,time_id,grupo)
SELECT e.edicao_id,t.time_id,CASE WHEN t.time_id<=5 THEN N'A' ELSE N'B' END
FROM dbo.Edicao e CROSS JOIN dbo.[Time] t
WHERE t.time_id<=10;
-- Só os dez times históricos entram nas edições geradas em lote; o 11º participa apenas da edição 1.
INSERT dbo.InscricaoTime(edicao_id,time_id,grupo) VALUES(1,11,N'C');

INSERT dbo.Vinculo(atleta_id,time_id,data_inicio,data_fim)
SELECT a.atleta_id,CASE WHEN a.atleta_id<=10 THEN CASE WHEN a.atleta_id=10 THEN 1 ELSE a.atleta_id+1 END ELSE a.atleta_id-10 END,'2015-01-01','2016-12-31'
FROM dbo.Atleta a WHERE a.atleta_id<=10;
INSERT dbo.Vinculo(atleta_id,time_id,data_inicio,data_fim)
SELECT a.atleta_id,CASE WHEN a.atleta_id<=10 THEN a.atleta_id ELSE a.atleta_id-10 END,'2017-01-01',NULL
FROM dbo.Atleta a WHERE a.atleta_id BETWEEN 1 AND 20;
INSERT dbo.Vinculo(atleta_id,time_id,data_inicio,data_fim) VALUES(32,11,'2017-01-01',NULL);

SET IDENTITY_INSERT dbo.Rodada ON;
INSERT dbo.Rodada(rodada_id,edicao_id,numero,nome)
SELECT (e.edicao_id-1)*3+v.numero,e.edicao_id,v.numero,CONCAT(N'Rodada ',v.numero)
FROM dbo.Edicao e CROSS APPLY(VALUES(1),(2),(3)) v(numero);
SET IDENTITY_INSERT dbo.Rodada OFF;
SET IDENTITY_INSERT dbo.Rodada ON;
INSERT dbo.Rodada(rodada_id,edicao_id,numero,nome) VALUES(31,1,4,N'Rodada 4');
SET IDENTITY_INSERT dbo.Rodada OFF;

DECLARE @ed INT=1, @jogo INT, @mandante INT, @visitante INT, @ano INT, @gm INT, @gv INT, @rodada INT, @par INT;
WHILE @ed<=10
BEGIN
 SET @jogo=1;
 WHILE @jogo<=15
 BEGIN
  SET @rodada=((@jogo-1)/5)+1;
  SET @par=((@jogo-1)%5)+1;
  SET @mandante=CASE @rodada WHEN 1 THEN @par WHEN 2 THEN CASE @par WHEN 1 THEN 1 WHEN 2 THEN 10 WHEN 3 THEN 2 WHEN 4 THEN 3 ELSE 4 END ELSE CASE @par WHEN 1 THEN 1 WHEN 2 THEN 9 WHEN 3 THEN 10 WHEN 4 THEN 2 ELSE 3 END END;
  SET @visitante=CASE @rodada WHEN 1 THEN 11-@par WHEN 2 THEN CASE @par WHEN 1 THEN 9 WHEN 2 THEN 8 WHEN 3 THEN 7 WHEN 4 THEN 6 ELSE 5 END ELSE CASE @par WHEN 1 THEN 8 WHEN 2 THEN 7 WHEN 3 THEN 6 WHEN 4 THEN 5 ELSE 4 END END;
  SET @ano=2027-@ed;
  SET @gm=CASE WHEN @ed=1 AND @rodada=1 THEN CASE @par WHEN 1 THEN 3 WHEN 2 THEN 1 WHEN 3 THEN 0 WHEN 4 THEN 2 ELSE 1 END ELSE (@ed+@jogo)%4 END;
  SET @gv=CASE WHEN @ed=1 AND @rodada=1 THEN CASE @par WHEN 1 THEN 1 WHEN 2 THEN 1 WHEN 3 THEN 2 WHEN 4 THEN 0 ELSE 3 END ELSE (@ed+2*@jogo)%4 END;
  INSERT dbo.Partida(edicao_id,rodada_id,mandante_id,visitante_id,arbitro_id,data_hora,local,gols_mandante,gols_visitante)
  VALUES(@ed,(@ed-1)*3+@rodada,@mandante,@visitante,20+((@jogo+@ed-2)%10)+1,DATEFROMPARTS(@ano,4,@jogo+1),N'Estádio Municipal',@gm,@gv);
  SET @jogo+=1;
 END
 SET @ed+=1;
END;

-- Casos de borda: partida futura sem placar, time inscrito sem jogos, árbitro sem partidas e atleta sem escalação.
INSERT dbo.Partida(edicao_id,rodada_id,mandante_id,visitante_id,arbitro_id,data_hora,local,gols_mandante,gols_visitante)
VALUES(1,31,1,2,NULL,'2026-12-05T15:00:00',N'Estádio Municipal',NULL,NULL);

-- Duas escalações por time em cada partida, com vínculo vigente na data do jogo.
INSERT dbo.Escalacao(edicao_id,partida_id,atleta_id,time_id,titular,posicao,minuto_entrada)
SELECT p.edicao_id,p.partida_id,a.atleta_id,v.time_id,1,a.posicao,NULL
FROM dbo.Partida p
CROSS APPLY(VALUES(p.mandante_id),(p.visitante_id)) sides(time_id)
JOIN dbo.Vinculo v ON v.time_id=sides.time_id AND v.data_inicio<=CONVERT(date,p.data_hora) AND (v.data_fim IS NULL OR v.data_fim>=CONVERT(date,p.data_hora))
JOIN dbo.Atleta a ON a.atleta_id=v.atleta_id
WHERE p.gols_mandante IS NOT NULL;

-- Eventos de gol derivados do placar; inclui um gol contra de exemplo.
DECLARE @p INT=1, @maxp INT=(SELECT MAX(partida_id) FROM dbo.Partida WHERE gols_mandante IS NOT NULL), @lado INT, @n INT, @limite INT, @time INT, @autor INT;
WHILE @p<=@maxp
BEGIN
 SET @lado=1;
 WHILE @lado<=2
 BEGIN
  SELECT @time=CASE WHEN @lado=1 THEN mandante_id ELSE visitante_id END,
   @limite=CASE WHEN @lado=1 THEN gols_mandante ELSE gols_visitante END FROM dbo.Partida WHERE partida_id=@p;
  SET @n=1;
  WHILE @n<=@limite
  BEGIN
   SET @autor=CASE WHEN @p=1 AND @lado=2 AND @n=@limite THEN 1 ELSE @time END;
   INSERT dbo.Gol(edicao_id,partida_id,time_id,atleta_id,minuto,gol_contra)
   SELECT edicao_id,partida_id,@time,@autor,10*@n,CASE WHEN @autor=1 AND @p=1 AND @lado=2 AND @n=@limite THEN 1 ELSE 0 END
   FROM dbo.Partida WHERE partida_id=@p;
   SET @n+=1;
  END
  SET @lado+=1;
 END
 SET @p+=1;
END;

INSERT dbo.Cartao(edicao_id,partida_id,atleta_id,time_id,tipo,minuto)
SELECT p.edicao_id,p.partida_id,p.mandante_id,p.mandante_id,'A',25 FROM dbo.Partida p WHERE p.gols_mandante IS NOT NULL
UNION ALL
SELECT p.edicao_id,p.partida_id,p.visitante_id,p.visitante_id,'A',47 FROM dbo.Partida p WHERE p.gols_visitante IS NOT NULL;

INSERT dbo.Suspensao(edicao_id,atleta_id,partida_origem_id,motivo,partidas_pendentes,data_registro)
SELECT 1,a.atleta_id,NULL,N'Três cartões amarelos na edição',1,'2026-05-01'
FROM dbo.Atleta a WHERE a.atleta_id BETWEEN 1 AND 10;
GO
