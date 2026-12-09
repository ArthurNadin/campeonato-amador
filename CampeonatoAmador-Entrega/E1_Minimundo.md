# E1 - Minimundo e regras de negócio

## Minimundo

A liga amadora municipal organiza campeonatos de diferentes modalidades e categorias ao longo dos anos. Cada campeonato pode ter várias edições, e cada edição define uma temporada, uma modalidade, uma categoria e seu estado. Os responsáveis pela organização cadastram os times inscritos, montam as rodadas, agendam partidas e designam árbitros. Uma partida tem um time mandante e um visitante, ocorre em uma data e local e pode permanecer sem placar enquanto estiver agendada.

Atletas são pessoas que podem atuar por diferentes times ao longo dos anos. O sistema mantém cada vínculo com datas de início e fim para que uma súmula antiga continue associada ao time pelo qual o atleta jogou naquela partida. Cada equipe pode relacionar atletas na escalação de uma partida, indicando titularidade, posição e minuto de entrada. A súmula registra gols, inclusive gols contra, e cartões com tipo e minuto. A organização registra suspensões disciplinares e quantas partidas ainda precisam ser cumpridas. Árbitros também são pessoas e podem apitar diferentes partidas.

O sistema é utilizado pela organização da liga, por responsáveis de equipes e por quem consulta resultados. Ele responde à classificação da edição, artilharia, atletas com suspensão pendente, desempenho dos mandantes e resultados por rodada, além de consultas operacionais propostas pelo grupo. Classificação e estatísticas são derivadas dos registros de partidas e súmulas; não são armazenadas como totais independentes.

## Regras de negócio

1. Cada edição pertence a exatamente um campeonato, uma modalidade e uma categoria.
2. O ano da edição é obrigatório; não pode haver duas edições com o mesmo campeonato, modalidade, categoria e ano.
3. Um time pode participar de várias edições, e cada edição pode ter vários times inscritos.
4. Um time não pode ser inscrito duas vezes na mesma edição.
5. Cada rodada pertence a uma edição e seu número é único dentro da edição.
6. Cada partida pertence a uma edição e rodada daquela edição.
7. Mandante e visitante devem ser diferentes e ambos precisam estar inscritos na edição da partida.
8. Uma partida ainda não realizada tem os dois gols nulos. Partida realizada tem ambos informados e não negativos.
9. A mesma pessoa pode ser atleta e árbitro; cada papel guarda seus próprios atributos. A especialização é parcial e sobreposta.
10. Cada vínculo liga um atleta a um time em um intervalo de datas. Um atleta não pode ter vínculos simultâneos com times diferentes.
11. A escalação associa um atleta a uma partida e ao time em que ele estava vinculado na data do jogo. Um atleta aparece no máximo uma vez na escalação da partida.
12. Cada gol pertence a uma partida e ao time que pontuou e sempre registra um atleta autor. Em gol contra, o autor está vinculado ao adversário do time que recebeu o gol; o evento não conta para a artilharia do autor.
13. Cada cartão pertence a uma partida, atleta e time. O tipo é amarelo ou vermelho e o minuto não pode ser negativo.
14. A comissão registra suspensão após três cartões amarelos na edição ou expulsão direta. A suspensão registra motivo e partidas pendentes; após cumprir uma partida, a comissão atualiza o saldo. Apenas suspensões com partidas pendentes são consideradas ativas.
15. A classificação usa partidas com placar completo: vitória vale 3 pontos e empate vale 1. O desempate é pontos, vitórias, saldo, gols pró e nome do time. A classificação é calculada e não persistida.
16. Artilharia soma gols não contra por atleta na edição selecionada.
17. O aproveitamento mandante é vitórias do mandante divididas por partidas realizadas como mandante; partidas sem placar não entram.
18. Exclusões não devem apagar dados históricos de súmula inadvertidamente; o banco usa restrições referenciais e a aplicação deve preferir impedir exclusões de registros relacionados.

## Decisões de modelagem e normalização

`Pessoa` é o supertipo de `Atleta` e `Arbitro`, com especialização parcial e sobreposta. `InscricaoTime`, `Vinculo` e `Escalacao` são entidades associativas com atributos próprios. `Rodada` é fraca em relação a `Edicao`, identificada conceitualmente pelo número dentro da edição; o DDL também mantém `rodada_id` artificial como PK e uma UQ em `(edicao_id, numero)` para FKs simples e identidade estável.

O atributo conceitual composto `nome` é persistido em `nome` e `sobrenome`. `edicao_id` também aparece em Partida, Escalacao, Gol e Cartao junto do identificador próprio. Essa repetição é uma desnormalização controlada: permite FKs compostas que impedem que partida e eventos associem edição, rodada e inscrição incompatíveis. Ela introduz dependência transitiva em relação ao identificador da partida; foi mantida conscientemente para reforçar integridade referencial no SQL Server.

O placar oficial é persistido em `Partida`; as linhas de `Gol` descrevem autoria e eventos da súmula, incluindo gol contra. A classificação usa o placar oficial, não uma soma de eventos: a organização pode corrigir o resultado ou conceder um gol administrativo sem autoria individual. Na carga E5, eventos e placares são coerentes. Pontos, saldo, artilharia, aproveitamento e totais de cartões não são armazenados como agregados; são calculados a partir das partidas, gols e cartões.

## Ferramentas utilizadas

OpenAI ChatGPT/Codex foi usado como apoio inicial para estruturar o minimundo, SQL, C# e documentos; **brModelo Desktop** (v3.2) e **Google Antigravity** foram utilizados para modelagem e geração do diagrama conceitual nativo (`.brM3`/`.png`), revisão de consistência e testes ponta a ponta no SQL Server LocalDB e .NET 10. O grupo validou o modelo, os scripts e a aplicação antes da entrega.
