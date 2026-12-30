# Mestres do Sabor 🍳

> Explorando ingredientes, descobrindo conhecimentos.

Jogo educativo de culinária e nutrição desenvolvido em **GameMaker**, com programação em **GML (GameMaker Language)**. O jogador assume o papel de um aprendiz de cozinha, responde a desafios nutricionais, prepara ingredientes e evolui até o cargo de chef de cozinha.

**Equipe:** Pixelizados. O projeto também é conhecido pelo nome original do repositório, KitchenRush.

**Jogue:** [Mestres do Sabor no itch.io](https://jofabio.itch.io/mestres-do-sabor) · **Código:** [GitHub](https://github.com/jofabio/KitchenRush)

## Visão técnica

| Tecnologia | Aplicação |
| --- | --- |
| GameMaker | Engine, recursos e exportação |
| GML | Regras, eventos, interface e jogabilidade |
| JSON local | Contas e progresso |
| Git / GitHub | Versionamento e revisão de mudanças |

```mermaid
flowchart LR
    A["Missão e mentor"] --> B["Estação e quiz"]
    B --> C["Minigame"]
    C --> D["Inventário"]
    D --> E["Preparo quando exigido"]
    E --> F["Montagem e validação"]
    F --> G["Feedback e progressão"]
    G --> A
```

A implementação utiliza objetos e eventos da engine, com regras de campanha, bancos de conteúdo e persistência local. Veja a [arquitetura detalhada](docs/ARQUITETURA.md) e o [roteiro de testes](docs/TESTES.md).

## Objetivo educacional

Integrar aprendizagem sobre alimentos, grupos alimentares, energia e preparo de receitas a uma experiência de jogo baseada em missões. O feedback das perguntas e as fichas nutricionais permitem revisar os conhecimentos mobilizados durante a partida. Os valores energéticos são referências internas do jogo; não constituem prescrição nutricional.

## Funcionalidades

- Campanha de dez missões, com dificuldade progressiva e cronômetro.
- Banco de 120 perguntas distribuídas em seis estações e três níveis de dificuldade; 25 ingredientes cadastrados.
- Seis minigames de coleta, desafios de pia e fogão e montagem de pratos.
- Receitas guiadas e livres, avaliação de composição alimentar e metas energéticas.
- Progressão por XP, quatro mentores, moedas, loja de roupas e acessórios.
- Ficha nutricional ao concluir receitas, com ingredientes, calorias, nutrientes e benefícios.
- Login e progresso locais por jogador; histórico persistente das perguntas.
- Animações, música temática, efeitos sonoros e vídeos de abertura e encerramento.

## Como executar

### Jogar a versão distribuída

Acesse a [página do jogo no itch.io](https://jofabio.itch.io/mestres-do-sabor), consulte as instruções de instalação e baixe a versão disponível. A publicação pode não conter os commits mais recentes deste repositório.

### Executar pelo GameMaker

1. Instale o [GameMaker](https://gamemaker.io/) e um runtime compatível com o projeto.
2. Clone o repositório com Git:

```bash
git clone https://github.com/jofabio/KitchenRush.git
cd KitchenRush
```

3. Abra o arquivo [projeto_game_educativo.yyp](projeto_game_educativo/projeto_game_educativo/projeto_game_educativo.yyp) no GameMaker.
4. Selecione um alvo de execução disponível e execute pelo botão Run (F5).
5. Crie uma conta local ou entre com uma conta já criada.

Para atualizar uma cópia local sem alterações pendentes:

```bash
git checkout main
git pull origin main
```

O projeto ativo fica em `projeto_game_educativo/projeto_game_educativo/`. O projeto antigo e os ZIPs redundantes foram retirados da versão atual; permanecem recuperáveis na [branch de backup anterior à limpeza](https://github.com/jofabio/KitchenRush/tree/backup/antes-limpeza).

## Controles

| Comando | Ação |
|---|---|
| WASD / setas | Movimentação |
| E | Interagir com chef, estação e bancada |
| 1–4 | Responder ao quiz |
| Enter | Confirmar feedback e navegar na loja |
| R | Remover ingrediente nas receitas livres |
| L | Abrir/fechar a loja quando disponível |
| M | Ativar/desativar áudio |
| F11 | Alternar tela cheia na cozinha |
| Esc | Pular vídeo, cancelar determinadas telas ou sair da loja |
| F1 | Alternar modo de login ou trocar de usuário no menu |

Os minigames têm controles próprios, descritos no [guia de jogo](docs/JOGABILIDADE.md).

## Fluxo de jogo

1. Fale com o mentor para iniciar a missão.
2. Visite as estações, responda às perguntas e conclua os minigames.
3. Confira os ingredientes coletados na sacola.
4. Quando necessário, higienize os alimentos na pia e prepare-os no fogão.
5. Valide e monte a receita na bancada.
6. Consulte a ficha nutricional, receba XP e moedas e avance para a próxima missão.

## Documentação

| Documento | Conteúdo |
|---|---|
| [Jogabilidade](docs/JOGABILIDADE.md) | Missões, minigames, progressão e economia |
| [Arquitetura e manutenção](docs/ARQUITETURA.md) | Estrutura de pastas, eventos GML, dados e extensão do código |
| [Testes e qualidade](docs/TESTES.md) | Cenários de regressão e roteiro de validação |
| [Contribuição](CONTRIBUTING.md) | Fluxo Git, revisão e publicação |
| [Histórico de alterações](CHANGELOG.md) | Melhorias recentes integradas à main |

## Estado do projeto

A integração das oito melhorias recentes foi registrada no [PR #18](https://github.com/jofabio/KitchenRush/pull/18). A versão anterior permanece em [backup/versao-estavel](https://github.com/jofabio/KitchenRush/tree/backup/versao-estavel). A revisão documental é baseada no código-fonte; compilação e testes de execução da versão integrada ainda precisam ser registrados.

## Portfólio e demonstração

Para conhecer o produto, comece pela [versão distribuída no itch.io](https://jofabio.itch.io/mestres-do-sabor). Para avaliar a implementação, consulte os eventos de [criação](projeto_game_educativo/projeto_game_educativo/objects/obj_cozinha/Create_0.gml), [atualização](projeto_game_educativo/projeto_game_educativo/objects/obj_cozinha/Step_0.gml) e [renderização da interface](projeto_game_educativo/projeto_game_educativo/objects/obj_cozinha/Draw_64.gml).

O projeto demonstra integração de regras de gameplay, gerenciamento de estados, persistência, feedback ao jogador e colaboração em equipe. A documentação não atribui contribuições individuais sem confirmação dos autores.

## Créditos e licenciamento

Projeto da equipe Pixelizados. A autoria individual e a origem dos recursos audiovisuais devem ser complementadas pela equipe. Não há licença geral identificada na raiz do repositório; a disponibilidade pública do código não equivale a uma licença de redistribuição. A fonte Liberation Mono possui seu próprio [arquivo de licença](projeto_game_educativo/projeto_game_educativo/datafiles/LiberationMono-LICENSE.txt).

