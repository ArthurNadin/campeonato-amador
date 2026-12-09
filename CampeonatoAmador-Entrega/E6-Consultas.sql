USE CampeonatoAmador;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Parâmetros comuns. A data fixa torna reproduzível a janela de sete dias da carga E5.
DECLARE @EdicaoId INT=1, @RodadaNumero INT=1,
        @DataReferencia DATE='2026-12-01',
        @InicioJanela DATETIME2(0)='2026-12-01T00:00:00';

-- 1. Tema 12: classificação da edição. Partida guarda o placar oficial; jogos abertos não pontuam.
WITH Jogos AS (
 SELECT p.mandante_id time_id,p.gols_mandante gp,p.gols_visitante gc
 FROM dbo.Partida p WHERE p.edicao_id=@EdicaoId AND p.gols_mandante IS NOT NULL
 UNION ALL
 SELECT p.visitante_id,p.gols_visitante,p.gols_mandante
 FROM dbo.Partida p WHERE p.edicao_id=@EdicaoId AND p.gols_visitante IS NOT NULL
), Estatisticas AS (
 SELECT time_id,COUNT(*) J,SUM(CASE WHEN gp>gc THEN 1 ELSE 0 END) V,
  SUM(CASE WHEN gp=gc THEN 1 ELSE 0 END) E,SUM(CASE WHEN gp<gc THEN 1 ELSE 0 END) D,
  SUM(gp) GP,SUM(gc) GC,SUM(CASE WHEN gp>gc THEN 3 WHEN gp=gc THEN 1 ELSE 0 END) P
 FROM Jogos GROUP BY time_id
)
SELECT t.time_id,t.nome,COALESCE(s.P,0) P,COALESCE(s.J,0) J,COALESCE(s.V,0) V,
 COALESCE(s.E,0) E,COALESCE(s.D,0) D,COALESCE(s.GP,0) GP,COALESCE(s.GC,0) GC,
 COALESCE(s.GP,0)-COALESCE(s.GC,0) SG
FROM dbo.InscricaoTime i JOIN dbo.[Time] t ON t.time_id=i.time_id
LEFT JOIN Estatisticas s ON s.time_id=t.time_id
WHERE i.edicao_id=@EdicaoId
ORDER BY P DESC,V DESC,SG DESC,GP DESC,t.nome;
-- Resultado obtido no SQL Server (carga E5):
-- Operário 9/3/3/0/0/8/0/+8; Vila Nova 9/3/3/0/0/8/1/+7; Fênix FC 9/3/3/0/0/9/5/+4;
-- Estrela Azul 6/3/2/0/1/6/5/+1; União Central 5/3/1/2/0/5/3/+2;
-- Guarani do Norte 2/3/0/2/1/3/5/-2; Racing Piracicaba 2/3/0/2/1/2/4/-2;
-- Novatos do Vale 0/0/0/0/0/0/0/0; Bandeirantes 0/3/0/0/3/3/9/-6;
-- Juventude 0/3/0/0/3/3/9/-6; Atlético Paulista 0/3/0/0/3/2/8/-6.

-- 2. Tema 12: artilheiros, sem contar gol contra. Agrupamento pela chave da pessoa.
SELECT pe.pessoa_id,pe.nome,pe.sobrenome,COUNT(*) gols
FROM dbo.Gol g JOIN dbo.Partida p ON p.edicao_id=g.edicao_id AND p.partida_id=g.partida_id
JOIN dbo.Pessoa pe ON pe.pessoa_id=g.atleta_id
WHERE p.edicao_id=@EdicaoId AND g.gol_contra=0
GROUP BY pe.pessoa_id,pe.nome,pe.sobrenome
ORDER BY gols DESC,pe.nome,pe.sobrenome;
-- Resultado obtido no SQL Server: Gustavo Ferreira 9; Enzo Ribeiro 8; Vitor Barbosa 8;
-- Rafael Lima 6; Daniel Oliveira 5; Bruno Alves 3; Lucas Melo 3;
-- Caio Santos 2; Marcos Rocha 2; Pedro Costa 2.

-- 3. Tema 12: suspensões ainda ativas na edição.
SELECT pe.pessoa_id,pe.nome,pe.sobrenome,s.motivo,s.partidas_pendentes
FROM dbo.Suspensao s JOIN dbo.Pessoa pe ON pe.pessoa_id=s.atleta_id
WHERE s.edicao_id=@EdicaoId AND s.partidas_pendentes>0
ORDER BY pe.pessoa_id;
-- Resultado obtido no SQL Server: Rafael Lima 1; Daniel Oliveira 1; Caio Santos 1; Enzo Ribeiro 1;
-- Bruno Alves 1; Gustavo Ferreira 1; Marcos Rocha 1; Vitor Barbosa 1; Lucas Melo 1; Pedro Costa 1.

-- 4. Tema 12: aproveitamento dos mandantes em partidas com placar.
SELECT t.time_id,t.nome,COUNT(*) partidas_mandante,
 SUM(CASE WHEN p.gols_mandante>p.gols_visitante THEN 1 ELSE 0 END) vitorias,
 CAST(100.0*SUM(CASE WHEN p.gols_mandante>p.gols_visitante THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0) AS DECIMAL(5,2)) aproveitamento_pct
FROM dbo.Partida p JOIN dbo.[Time] t ON t.time_id=p.mandante_id
WHERE p.edicao_id=@EdicaoId AND p.gols_mandante IS NOT NULL
GROUP BY t.time_id,t.nome
ORDER BY aproveitamento_pct DESC,t.nome;
-- Resultado obtido no SQL Server: Vila Nova 2/2/100,00%; Estrela Azul 3/2/66,67%;
-- União Central 3/1/33,33%; Atlético Paulista 3/0/0,00%; Bandeirantes 2/0/0,00%;
-- Guarani do Norte 1/0/0,00%; Juventude 1/0/0,00%.

-- 5. Tema 12: resultados da rodada escolhida.
SELECT r.numero,p.data_hora,tm.nome mandante,p.gols_mandante,tv.nome visitante,p.gols_visitante
FROM dbo.Partida p JOIN dbo.Rodada r ON r.edicao_id=p.edicao_id AND r.rodada_id=p.rodada_id
JOIN dbo.[Time] tm ON tm.time_id=p.mandante_id
JOIN dbo.[Time] tv ON tv.time_id=p.visitante_id
WHERE p.edicao_id=@EdicaoId AND r.numero=@RodadaNumero
ORDER BY p.data_hora;
-- Resultado obtido no SQL Server: Estrela Azul 3 x 1 Bandeirantes; União Central 1 x 1 Guarani do Norte;
-- Atlético Paulista 0 x 2 Operário; Vila Nova 2 x 0 Racing Piracicaba; Juventude 1 x 3 Fênix FC.

-- 6. Grupo 1: atletas vinculados na data informada, inclusive o atleta do time sem jogos.
SELECT t.time_id,t.nome time,pe.pessoa_id atleta_id,pe.nome,pe.sobrenome,v.data_inicio,v.data_fim
FROM dbo.Vinculo v JOIN dbo.[Time] t ON t.time_id=v.time_id
JOIN dbo.Pessoa pe ON pe.pessoa_id=v.atleta_id
WHERE v.data_inicio<=@DataReferencia AND (v.data_fim IS NULL OR v.data_fim>=@DataReferencia)
ORDER BY t.time_id,pe.pessoa_id;
-- Resultado obtido no SQL Server: Estrela Azul — Rafael Lima, Felipe Souza; União Central — Daniel Oliveira, André Lima;
-- Atlético Paulista — Caio Santos, João Prado; Vila Nova — Enzo Ribeiro, Victor Nunes;
-- Juventude — Bruno Alves, Arthur Campos; Fênix FC — Gustavo Ferreira, Heitor Pires;
-- Racing Piracicaba — Marcos Rocha, Gabriel Moraes; Operário — Vitor Barbosa, Leandro Barros;
-- Guarani do Norte — Lucas Melo, Pablo Cardoso; Bandeirantes — Pedro Costa, Igor Freitas;
-- Novatos do Vale — Alex Novais.

-- 7. Grupo 2: partidas futuras sem placar nos próximos sete dias da data de referência.
SELECT p.partida_id,p.data_hora,tm.nome mandante,tv.nome visitante,p.local
FROM dbo.Partida p JOIN dbo.[Time] tm ON tm.time_id=p.mandante_id
JOIN dbo.[Time] tv ON tv.time_id=p.visitante_id
WHERE p.gols_mandante IS NULL AND p.data_hora>=@InicioJanela
 AND p.data_hora<DATEADD(day,7,@InicioJanela)
ORDER BY p.data_hora;
-- Resultado obtido no SQL Server: uma partida em 05/12/2026 às 15:00, Estrela Azul x União Central.

-- 8. Grupo 3: times inscritos que ainda não disputaram partida na edição.
SELECT t.time_id,t.nome
FROM dbo.InscricaoTime i JOIN dbo.[Time] t ON t.time_id=i.time_id
WHERE i.edicao_id=@EdicaoId AND NOT EXISTS(
 SELECT 1 FROM dbo.Partida p WHERE p.edicao_id=i.edicao_id AND (p.mandante_id=i.time_id OR p.visitante_id=i.time_id)
)
ORDER BY t.time_id;
-- Resultado obtido no SQL Server: Novatos do Vale (time 11).

-- 9. Grupo 4: partidas por árbitro; árbitros sem partidas aparecem com zero.
SELECT a.arbitro_id,pe.nome,pe.sobrenome,COUNT(p.partida_id) partidas
FROM dbo.Arbitro a JOIN dbo.Pessoa pe ON pe.pessoa_id=a.arbitro_id
LEFT JOIN dbo.Partida p ON p.arbitro_id=a.arbitro_id
GROUP BY a.arbitro_id,pe.nome,pe.sobrenome
ORDER BY partidas DESC,a.arbitro_id;
-- Resultado obtido no SQL Server: Claudio Mendes 15; Roberto Faria 15; Alexandre Borges 15;
-- Fernando Dias 15; Paulo Gomes 15; Ricardo Veras 15; Wilson Ramos 15; Celso Batista 15;
-- Edson Pinto 15; Beto Cardoso 15; Mateus Prado 0.

-- 10. Grupo 5: cartões amarelos por atleta na edição.
SELECT pe.pessoa_id atleta_id,pe.nome,pe.sobrenome,COUNT(*) amarelos
FROM dbo.Cartao c JOIN dbo.Pessoa pe ON pe.pessoa_id=c.atleta_id
WHERE c.edicao_id=@EdicaoId AND c.tipo='A'
GROUP BY pe.pessoa_id,pe.nome,pe.sobrenome
ORDER BY amarelos DESC,pe.pessoa_id;
-- Resultado obtido no SQL Server: Rafael Lima 3; Daniel Oliveira 3; Caio Santos 3; Enzo Ribeiro 3;
-- Bruno Alves 3; Gustavo Ferreira 3; Marcos Rocha 3; Vitor Barbosa 3; Lucas Melo 3; Pedro Costa 3.
GO
