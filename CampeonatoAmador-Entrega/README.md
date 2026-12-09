# Entrega do Projeto - Tema 12: Campeonato amador

Este pacote consolida as entregas E1-E7 em torno de um esquema SQL Server e uma aplicação de console em C#. O ZIP original do projeto Django permanece separado e não está incluído neste pacote; este material não altera o repositório ou o ZIP de origem.

## Arquivos

- `E1_Minimundo.md`: escopo e regras de negócio numeradas.
- `E2_ModeloConceitual.png`: imagem resumida do MER.
- `E2_ModeloConceitual.mmd`: fonte Mermaid editável com as entidades, atributos e cardinalidades detalhadas.
- `E2_Cardinalidades_Heuser.md`: pares (mínimo,máximo) no padrão de Heuser, especialização e papéis mandante/visitante.
- `E3_ModeloLogico.md`: esquema relacional com PKs e FKs.
- `E4_DDL_SQLServer.sql`: criação do banco, tabelas, chaves, índices e restrições.
- `E5_CargaInicial.sql`: dados plausíveis para consultas e demonstração.
- `E6_Consultas.sql`: cinco perguntas do tema e cinco perguntas adicionais.
- `E7_Integridade.sql`: três inserções propositalmente inválidas para demonstrar as mensagens do SQL Server.
- `E7_Registro_Execucao.md`: tabela para colar os números e textos exatos retornados pelo SQL Server.
- `E6-CSharp/CampeonatoAmador/`: aplicação C# de console para CRUD, consultas e exportação PDF.

## Ordem de uso

1. Execute `E4_DDL_SQLServer.sql` no SQL Server.
2. Execute `E5_CargaInicial.sql`.
3. Abra `E6-CSharp/CampeonatoAmador/appsettings.example.json`, ajuste a conexão e salve como `appsettings.json`.
4. Execute `dotnet run` a partir da pasta do projeto C#.
5. Execute `E7_Integridade.sql` em uma sessão separada e cole os três números e mensagens efetivamente apresentados pelo SQL Server no registro da entrega.

O diagrama PNG e sua fonte Mermaid acompanham o quadro Heuser, mas não são um arquivo nativo `.brM3` do brModelo. O PDF incluído é uma amostra calculada com os dados E5; para obter o relatório diretamente do banco, execute a aplicação e escolha “Gerar relatório PDF”. E7 precisa ser executado no SQL Server da disciplina para registrar mensagens reais; resultados simulados não substituem essa captura.

Os comentários após cada consulta em E6 mostram os resultados de referência calculados a partir do seed revisado; confirme-os executando as consultas no SQL Server.

## Decisões de modelagem

- O SGBD escolhido é SQL Server; a aplicação usa ADO.NET.
- Uma pessoa pode ser atleta, árbitro, ambos ou nenhum papel: especialização parcial e sobreposta.
- A classificação é calculada pelas partidas com placar, não é armazenada e usa o placar oficial de `Partida`. `Gol` descreve autoria e eventos da súmula; a organização pode corrigir o placar ou conceder gol administrativo sem autoria individual. A carga E5 mantém placares e gols coerentes.
- `edicao_id` se repete em Partida, Escalacao, Gol e Cartao para permitir FKs compostas de consistência. A redundância e a dependência transitiva resultante estão justificadas em E1/E3.
- Rodada é conceitualmente fraca, identificada por `(edicao_id, numero)`. `rodada_id` é uma PK substituta e a restrição única preserva a chave conceitual.
- O atributo composto `Pessoa.nome` é armazenado como `nome` e `sobrenome`.
- Suspensão ativa é controlada pela tabela `Suspensao`, em vez de inferida apenas pelo número histórico de cartões.
- A escalação e os vínculos preservam os dados históricos das partidas.
- OpenAI ChatGPT/Codex foi usado como apoio para revisar o modelo, preparar SQL, C#, documentação e amostras; o grupo deve revisar e validar as entregas.
- A carga E5 usa futebol de campo e categoria adulta nas partidas demonstrativas, com atletas adultos. Inclui uma partida futura sem placar, um time sem partidas, um árbitro sem partidas e um atleta sem escalação.
- Para a amostra pequena, cada time tem dois atletas vinculados e as escalações demonstrativas usam esses dois nomes; não representam uma lista completa de 11 jogadores de uma partida oficial.

## Limitação desta entrega

O C# foi compilado com sucesso. Não havia instância SQL Server acessível nesta sessão; por isso, execute E4, E5 e E7 no ambiente do grupo para conferir a carga, capturar as mensagens de integridade e confirmar a conexão integrada. O relatório PDF é uma amostra calculada a partir da carga E5; a aplicação gera a versão conectada ao banco.
