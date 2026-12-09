# Resumo dos Entregáveis (E1 a E7) — Tema 12: Campeonato Amador

Este documento sintetiza o conteúdo de cada entrega do projeto final da disciplina de **Banco de Dados e Linguagem de Programação I**, relacionando os requisitos atendidos e os respectivos arquivos da pasta de entrega.

---

## E1 — Minimundo e Regras de Negócio
- **Arquivo:** `E1_Minimundo.md`
- **O que contém:**
  - Descrição textual do minimundo controlado pela liga amadora municipal (campeonatos, modalidades, categorias, edições, times, inscrições, vínculos históricos de atletas, rodadas, partidas com mandante/visitante, árbitros, escalações, gols, cartões e suspensões) e dos perfis de uso.
  - **18 regras de negócio numeradas**, que fundamentam todas as chaves, restrições `CHECK`, `UNIQUE`, chaves estrangeiras compostas e triggers do banco.
  - Justificativas das decisões de modelagem e normalização (especialização parcial e sobreposta de `Pessoa`, atributo composto `nome`, entidade fraca `Rodada`, desnormalização controlada de `edicao_id` para integridade referencial composta e não persistência da classificação/totais derivados).
  - Registro das ferramentas utilizadas no desenvolvimento (incluindo ferramentas de IA e brModelo Desktop).

---

## E2 — Modelo Conceitual (MER Estendido)
- **Arquivos:** `E2_ModeloConceitual.brM3` (nativo do brModelo Desktop) e `E2_ModeloConceitual.png` (imagem para documentação)
- **O que contém:**
  - Diagrama Entidade-Relacionamento Estendido completo na convenção de cardinalidades `(mín, máx)` de **Heuser**, contemplando **16 entidades** (13 entidades e 3 entidades associativas):
    - **Especialização parcial e compartilhada (sobreposta):** `Pessoa` especializada em `Atleta` e `Arbitro` (dois triângulos marcados com `p`).
    - **Atributo composto:** `Pessoa.nome` decomposto em `primeiro_nome` e `sobrenome` (além de atributos identificadores e opcionais).
    - **Entidade fraca:** `Rodada` vinculada a `Edicao` pelo relacionamento identificador `divide` (linha dupla) e identificador parcial `numero`.
    - **Entidades associativas:** `InscricaoTime` (`Edicao` × `Time`, relacionando-se também com `Partida`, `Escalacao`, `Gol` e `Cartao`), `Vinculo` (`Atleta` × `Time`) e `Escalacao` (`Atleta` × `Partida`, relacionando-se também com `InscricaoTime`).
    - **Dois papéis da mesma entidade:** `InscricaoTime` conectada a `Partida` nos papéis `mandante` e `visitante`.

---

## E3 — Mapeamento para o Modelo Lógico
- **Arquivo:** `E3_ModeloLogico.md`
- **O que contém:**
  - Esquema relacional completo das **16 tabelas** (`Pessoa`, `Atleta`, `Arbitro`, `Campeonato`, `Modalidade`, `Categoria`, `Edicao`, `Time`, `InscricaoTime`, `Vinculo`, `Rodada`, `Partida`, `Escalacao`, `Gol`, `Cartao`, `Suspensao`), com todas as **chaves primárias (`PK`)**, **chaves estrangeiras (`FK`)** e **restrições de unicidade (`UQ`)** assinaladas.
  - Justificativas técnicas de mapeamento: herança com PK=FK em `Atleta` e `Arbitro`, decomposição do atributo composto `nome` em `nome` e `sobrenome`, `UQ(edicao_id, numero)` preservando a identidade conceitual da entidade fraca `Rodada`, FKs compostas com `edicao_id` e cálculo dinâmico de classificação/estatísticas sem armazenar dados derivados.

---

## E4 — Script DDL (SQL Server)
- **Arquivo:** `E4_DDL_SQLServer.sql`
- **O que contém:**
  - Criação do banco `CampeonatoAmador` e das **16 tabelas** em SQL Server, executando do zero sem erros.
  - Tipagem adequada e restrições declarativas: `PRIMARY KEY`, `FOREIGN KEY` (incluindo FKs compostas como `(edicao_id, rodada_id)` e `(edicao_id, mandante_id/visitante_id)`), `NOT NULL`, `UNIQUE` e `CHECK` (como `CK_Partida_Times`, `CK_Partida_Placar`, `CK_Escalacao_TitularEntrada`, `CK_Cartao_Tipo`, `CK_Edicao_Status`, `CK_Categoria_Idades`).
  - Índices de apoio e índice único filtrado `UX_Vinculo_Atual` (garantindo no máximo um vínculo em aberto por atleta).
  - **5 triggers de integridade de negócio:** bloqueio de vínculos sobrepostos (`TR_Vinculo_SemSobreposicao`), validação de vínculo vigente na data da partida para escalação, gol e cartão, e validação de acúmulo de três cartões amarelos para suspensão.

---

## E5 — Carga de Dados Inicial
- **Arquivo:** `E5_CargaInicial.sql`
- **O que contém:**
  - Povoamento completo de todas as 16 tabelas com dados plausíveis, atendendo aos mínimos exigidos (`>= 10` linhas nas tabelas principais e `>= 20` nas associativas — ex.: `Pessoa` = 32, `Atleta` = 21, `Arbitro` = 11, `InscricaoTime` = 101, `Vinculo` = 31, `Partida` = 151, `Escalacao` = 600, `Gol` = 445, `Cartao` = 300, `Suspensao` = 10).
  - Cobertura dos **casos de borda** do tema: partida futura em aberto sem placar (`gols_mandante`/`gols_visitante` nulos), time inscrito sem partidas disputadas (`Novatos do Vale`), árbitro sem partidas apitadas (`Mateus Prado`), atleta sem escalação (`Alex Novais`) e registro de gol contra.

---

## E6 — Consultas SQL, Aplicação C# (CRUD + Relatórios PDF)
- **Arquivos:** `E6-Consultas.sql`, `E6-CSharp/CampeonatoAmador/` (`Program.cs`, `CampeonatoAmador.csproj`, `appsettings.json`, `appsettings.example.json`) e `E6-CSharp/CampeonatoAmador/Relatorios/CampeonatoAmador.pdf`
- **O que contém:**
  - **10 consultas SQL** documentadas em `E6-Consultas.sql` (com a pergunta em comentário acima e o resultado obtido no SQL Server abaixo):
    - **5 do tema:** classificação da edição, artilheiros (sem gol contra), suspensões ativas, aproveitamento como mandante e resultados por rodada.
    - **5 propostas pelo grupo:** elencos vigentes na data, partidas futuras sem placar nos próximos 7 dias, times inscritos sem partidas, partidas por árbitro e cartões amarelos por atleta na edição.
  - **Aplicação console em C# (.NET 10 + `Microsoft.Data.SqlClient` + `QuestPDF`):**
    - Menu principal integrando CRUD completo (listar, incluir, editar, excluir) para todas as 16 tabelas, execução interativa das 10 consultas e geração automática do relatório PDF (`CampeonatoAmador.pdf`) com os resultados das consultas e os dados das tabelas.

---

## E7 — Demonstração de Integridade
- **Arquivos:** `E7_Integridade.sql` e `E7_Registro_Execucao.md`
- **O que contém:**
  - **3 comandos `INSERT` propositalmente inválidos** executados com `TRY/CATCH` no SQL Server para capturar `ERROR_NUMBER()` e `ERROR_MESSAGE()` reais:
    1. **Integridade referencial:** tentativa de inscrever edição inexistente (`FK_InscricaoTime_Edicao` — erro `547`).
    2. **Integridade de chave:** tentativa de inserir modalidade com nome duplicado (`UQ_Modalidade_Nome` — erro `2627`).
    3. **Integridade de domínio:** tentativa de cadastrar categoria com idade mínima negativa (`CK_Categoria_Idades` — erro `547`).
  - Registro completo das mensagens exatas retornadas pelo **SQL Server 2025 (LocalDB)** em `E7_Registro_Execucao.md`.
