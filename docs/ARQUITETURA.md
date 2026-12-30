# Arquitetura e manutenção

[Voltar ao README](../README.md)

## Visão geral

O jogo utiliza GameMaker e GML em uma arquitetura orientada a objetos e eventos da engine. O estado central da campanha reside no objeto da cozinha. Os bancos de conteúdo são arrays de structs GML; não há dependência de servidor ou banco de dados externo na implementação examinada.

```mermaid
flowchart TD
    M[rm_menu / obj_menu] --> I[rm_intro / obj_intro]
    I --> C[rm_cozinha / obj_cozinha]
    C --> Q[Quiz da estação]
    Q -->|Acerto e confirmação| G[Minigame de coleta]
    G --> S[Sacola]
    S --> P[Validação e preparo quando exigido]
    P --> B[Montagem na bancada]
    B --> F[Ficha nutricional e recompensas]
    F -->|Próxima missão| C
    F -->|Fim da campanha| I
    C -->|Retorno ao menu| M
    M -.-> U[(usuarios.json)]
    C -.-> D[(save_usuario.json)]
```

## Separação de responsabilidades

```mermaid
flowchart TD
    A["obj_cozinha"] --> B["Create: conteúdo, funções e estado inicial"]
    A --> C["Step: entrada, transições e regras"]
    A --> D["Draw GUI: HUD, quizzes e loja"]
    A --> E["Clean Up: liberação de recursos"]
    B --> F["Bancos de structs GML"]
    C --> G["Persistência local"]
```

O diagrama representa responsabilidades dos eventos, não serviços independentes. A concentração de lógica na cozinha é uma oportunidade de refatoração incremental futura, preservando o comportamento e os saves.

## Estrutura do repositório

```text
KitchenRush/
├── README.md
├── docs/
├── CONTRIBUTING.md
├── CHANGELOG.md
└── projeto_game_educativo/
    └── projeto_game_educativo/
        ├── projeto_game_educativo.yyp
        ├── objects/
        │   ├── obj_menu/
        │   ├── obj_intro/
        │   └── obj_cozinha/
        ├── rooms/
        ├── sprites/
        ├── sounds/
        └── datafiles/
```

O arquivo YYP é o ponto de entrada para edição pelo IDE. Recursos YY e seus arquivos de imagem/áudio devem permanecer associados e versionados. A pasta datafiles contém a fonte Liberation Mono e os vídeos de abertura e encerramento.

## Objetos e eventos

| Objeto | Evento | Responsabilidade |
|---|---|---|
| obj_menu | Create | Configuração do menu, funções de conta local e login |
| obj_menu | Step | Navegação, confirmação, login, troca de usuário |
| obj_menu | Draw GUI (Draw_64) | Interface de menu |
| obj_intro | Create / Step / Draw GUI / Other | Reprodução, apresentação e encerramento de vídeo |
| obj_cozinha | Create | Estado inicial, bancos, regras, funções e configuração |
| obj_cozinha | Step | Entrada, movimento, colisões, cronômetro, transições e minigames |
| obj_cozinha | Draw GUI | Cenário, personagem, HUD, sacola, loja, quizzes e ficha nutricional |
| obj_cozinha | Clean Up | Liberação da fonte criada dinamicamente |

Arquivos principais: [Create](../projeto_game_educativo/projeto_game_educativo/objects/obj_cozinha/Create_0.gml), [Step](../projeto_game_educativo/projeto_game_educativo/objects/obj_cozinha/Step_0.gml) e [Draw GUI](../projeto_game_educativo/projeto_game_educativo/objects/obj_cozinha/Draw_64.gml).

A GUI usa coordenadas virtuais de 1280 × 720, com transformação de posições lógicas por `ui_map_x` e `ui_map_y`. Não altere os limites lógicos de colisão apenas para reposicionar elementos visuais.

## Modelo de dados

### Ingredientes

```gml
{ nome: "Arroz", setor: 2, kcal: 130, grupos: ["carboidrato"] }
```

`banco_ingredientes` fornece nome, setor (0–5), energia e grupos. `info_nutricional` fornece dados de apresentação, como nutrientes e benefícios. O nome deve coincidir exatamente entre os bancos, inclusive acentos quando utilizados. A sacola é um array de nomes, não de structs.

### Perguntas

```gml
{ estacao: 0, nivel: "facil",
  pergunta: "Exemplo de pergunta?",
  opcoes: ["A", "B", "C", "D"],
  correta: 0, explicacao: "Justificativa da resposta." }
```

Exemplo estrutural, não uma pergunta do banco. `correta` é indexado a partir de zero. Os níveis cadastrados são facil, medio e dificil; final utiliza dificil. `sortear_pergunta` consulta `perguntas_usadas` e `perguntas_ultimas` e persiste o histórico. Como o save armazena índices do array, inserir ou reordenar perguntas pode alterar a identidade das questões em saves existentes. Uma evolução recomendada é migrar para IDs estáveis.

### Missões

Cada struct de `missoes` contém nome, nivel, preparo, quantidade, livre, ingredientes, requisitos, kcal_min, kcal_max, bonus e dica. O desafio final também define quantidade_min. `limites_tempo_missoes` é um array paralelo em segundos; mantenha sua ordem e tamanho consistentes com a campanha.

## Funções-chave

| Função | Papel |
|---|---|
| buscar_alimento / coletar_ingrediente | Consultar banco e atualizar inventário |
| sortear_pergunta | Selecionar questões elegíveis sem repetição no ciclo |
| avaliar_prato | Validar quantidade, energia, grupos e regras especiais |
| abrir_estacao / iniciar_escolha_ingrediente | Selecionar alimento e iniciar quiz |
| iniciar_minigame_setor / finalizar_ingrediente | Gerenciar desafio de coleta e conceder XP |
| proxima_etapa_preparo / abrir_preparo | Determinar e iniciar pia ou fogão |
| iniciar_montagem | Preparar desafio de memória na bancada |
| limpar_estado_missao / falhar_missao_tempo | Limpar estado transitório e tratar falhas |
| reprovar_desafio_final / avancar_treino_final | Gerenciar recuperação após reprovação |
| ganhar_xp / atualizar_cargo | Atualizar progressão |
| atualizar_mentor_apos_missao | Confirmar troca de mentor ao finalizar a missão |
| carregar_economia / salvar_economia | Persistir e restaurar estado |
| item_comprar / item_equipar | Administrar loja e equipamento |
| desenhar_personagem | Renderizar skin ou acessório e sobreposição de óculos |
| montar_ficha_nutricional | Capturar conteúdo do prato antes de limpar a sacola |

## Persistência e segurança

O menu mantém contas em `usuarios.json`, com nome, sal e hash de senha. O progresso fica em `save_<usuario>.json` (ou save_convidado.json ao testar sem login), no armazenamento local gerenciado pelo GameMaker. A estrutura inclui XP, moedas, missão, nível confirmado do mentor, histórico de questões, estado de recuperação do final, itens comprados/equipados e versão da campanha.

O login é local, não um serviço de autenticação de produção. Não há proteção contra adulteração manual dos saves ou sincronização entre dispositivos. Não reutilize senhas importantes. Não versione arquivos de contas ou progresso pessoal. Faça cópias desses arquivos antes de testar migrações.

## Como evoluir o projeto

### Adicionar ingrediente

1. Cadastrar o alimento no banco com setor, kcal e grupos.
2. Cadastrar informação nutricional correspondente.
3. Revisar o acesso na estação e a compatibilidade com pia/fogão.
4. Validar a receita e a exibição na sacola/ficha.

### Adicionar pergunta

1. Escolher estação e nível.
2. Criar quatro alternativas, indicar o índice correto e escrever explicação.
3. Revisar conteúdo e ortografia.
4. Preservar a ordem dos registros existentes ou planejar migração do histórico.
5. Testar textos longos e esgotamento de ciclo.

### Adicionar missão

Atualizar `missoes`, os tempos paralelos, as regras de progressão e recuperação do final quando aplicável. Verificar se a receita possui uma combinação possível de ingredientes e se todos os minigames cabem no tempo. Alterações de índices requerem análise da migração de campanha.

### Balancear minigames

Os arrays de metas, velocidades, zonas e períodos são centralizados no Create. As regras temporais e os controles ficam no Step, enquanto a apresentação está no Draw GUI. Alterar os três de forma coerente e testar os quatro níveis.

### Adicionar cosmético

Cadastrar ID estável, nome, categoria, preço e recursos para as quatro direções em `itens_loja`. Sprites convencionais usam 64 × 64, origem inferior central e quatro quadros. Os óculos redondos e o boné azul utilizam sprites próprios; validar alinhamento frontal/lateral e prévia. O catálogo contém apenas recursos com sprites próprios. Preservar IDs comprados ou implementar migração.

## Limitações técnicas

A cozinha concentra muitas responsabilidades em um objeto; futuras refatorações podem separar conteúdo, regras e renderização em scripts menores. A compatibilidade de runtime, exportação, posicionamento dos óculos, ajustes de interface e equilíbrio de dificuldade devem ser confirmados no GameMaker. O projeto alternativo e os arquivos ZIP antigos foram removidos da árvore atual; podem ser recuperados na branch backup/antes-limpeza.
