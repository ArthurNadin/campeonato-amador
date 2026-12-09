# E3 — Esquema relacional

Convenção: `PK` chave primária, `FK` chave estrangeira e `UQ` unicidade. Chaves substitutas são `INT IDENTITY` no SQL Server, exceto as chaves de papel `Atleta` e `Arbitro`, que também referenciam `Pessoa`.

- **Pessoa** (`pessoa_id PK`, `nome`, `sobrenome`, `data_nascimento`, `telefone`)
- **Atleta** (`atleta_id PK/FK → Pessoa.pessoa_id`, `posicao`, `pe_dominante`)
- **Arbitro** (`arbitro_id PK/FK → Pessoa.pessoa_id`, `registro`, `nivel`; `registro UQ`)
- **Campeonato** (`campeonato_id PK`, `nome UQ`, `organizacao`, `cidade`)
- **Modalidade** (`modalidade_id PK`, `nome UQ`, `qtd_jogadores`)
- **Categoria** (`categoria_id PK`, `nome UQ`, `idade_minima`, `idade_maxima`)
- **Edicao** (`edicao_id PK`, `campeonato_id FK`, `modalidade_id FK`, `categoria_id FK`, `ano`, `data_inicio`, `data_fim`, `status`; `UQ(campeonato_id, modalidade_id, categoria_id, ano)`)
- **Time** (`time_id PK`, `nome`, `cidade`, `responsavel`; `UQ(nome,cidade)`)
- **InscricaoTime** (`inscricao_id PK`, `edicao_id FK`, `time_id FK`, `grupo`; `UQ(edicao_id,time_id)`)
- **Vinculo** (`vinculo_id PK`, `atleta_id FK`, `time_id FK`, `data_inicio`, `data_fim NULL`)
- **Rodada** (`rodada_id PK`, `edicao_id FK`, `numero`, `nome`; `UQ(edicao_id,numero)`)
- **Partida** (`partida_id PK`, `edicao_id`, `rodada_id`, `mandante_id`, `visitante_id`, `arbitro_id FK NULL`, `data_hora`, `local`, `gols_mandante NULL`, `gols_visitante NULL`; FKs compostas `(edicao_id,rodada_id) → Rodada` e `(edicao_id,mandante_id/visitante_id) → InscricaoTime`; `UQ(edicao_id,partida_id)`)
- **Escalacao** (`escalacao_id PK`, `edicao_id`, `partida_id`, `atleta_id FK`, `time_id`, `titular`, `posicao`, `minuto_entrada`; FKs compostas de edição/partida e edição/inscrição; `UQ(partida_id,atleta_id)`)
- **Gol** (`gol_id PK`, `edicao_id`, `partida_id`, `time_id`, `atleta_id NOT NULL FK`, `minuto`, `gol_contra`; FKs compostas de edição/partida e edição/inscrição)
- **Cartao** (`cartao_id PK`, `edicao_id`, `partida_id`, `atleta_id FK`, `time_id`, `tipo`, `minuto`; FKs compostas de edição/partida e edição/inscrição)
- **Suspensao** (`suspensao_id PK`, `edicao_id FK`, `atleta_id FK`, `partida_origem_id NULL`, `motivo`, `partidas_pendentes`, `data_registro`; FK composta `(edicao_id,partida_origem_id) → Partida`)

## Justificativas

**Especialização de Pessoa.** `Atleta` e `Arbitro` usam PK que também é FK para Pessoa. A especialização é parcial (uma pessoa pode não ter nenhum dos papéis) e sobreposta (pode ter os dois); não há regra de disjunção nem cobertura obrigatória.

**Nome composto.** O atributo conceitual `nome` foi decomposto em `nome` e `sobrenome` para manter valores atômicos e facilitar ordenação e consultas.

**Rodada fraca e identificador substituto.** Conceitualmente, Rodada é identificada pelo número dentro da edição (`UQ(edicao_id,numero)`). O `rodada_id` artificial foi mantido como PK para uma referência estável e conveniente; a UQ preserva a identificação conceitual e impede repetição do número na edição.

**Dependências entre edição e partida.** `edicao_id` aparece em Partida e volta a aparecer em Escalacao, Gol e Cartao, embora seja inferível por `partida_id`. Isso cria dependência transitiva e é uma desnormalização deliberada, com custo de armazenamento e risco de redundância controlados pelas FKs compostas. As FKs garantem que cada evento e escalação apontem para uma partida da mesma edição e que o time referido esteja inscrito nessa edição.

**Placar oficial e eventos de gol.** O placar de `Partida` é a fonte oficial para classificação. `Gol` descreve autoria e ocorrências da súmula; eventos podem ser corrigidos ou um gol pode ser concedido administrativamente sem autor. Portanto, a classificação não soma a tabela Gol. A carga demonstrativa mantém placares e eventos coerentes e gols contra têm autor obrigatório.

**Integridade adicional.** Índice único filtrado limita um vínculo atual por atleta; trigger impede intervalos de vínculo sobrepostos. Triggers validam que atleta de escalação, gol e cartão tenha vínculo vigente com o time na data da partida e que o time participe do jogo. Um CHECK relaciona titularidade e minuto de entrada. Suspensão por acúmulo exige três amarelos na edição.

Pontos, classificação, saldo, artilharia, aproveitamento e totais de cartões são derivados por consulta, não armazenados como totais independentes.
