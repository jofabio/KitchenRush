# Histórico de alterações

## Catálogo temporário: apenas sprites próprios

- Cartola preta, óculos retangulares, tênis esportivo, gravata borboleta e relógio de pulso retirados temporariamente da loja até a produção de sprites próprios.
- Compras anteriores preservadas no save; itens indisponíveis são desequipados ao carregar. Catálogo atual: 11 opções, incluindo a roupa padrão gratuita.


[Voltar ao README](README.md)

As entradas descrevem mudanças de código e documentação. Integração Git não equivale à validação de uma build publicada.

## Refinamentos de interface e sprites

- Separação do ícone da sacola e da lista de ingredientes, preservando a exibição de todos os itens.
- Instruções da loja centralizadas em duas linhas, com ajuste de escala.
- Boné azul e óculos redondos agora usam sprites próprios: quatro direções e quatro quadros por direção, integrados ao personagem original. Os demais acessórios mantêm a implementação anterior.
- Compilação e validação visual no GameMaker pendentes.

## Personalização

- Adicionados gravata borboleta (110 moedas) e relógio de pulso (160 moedas), desenhados sobre o personagem base. Validação visual pendente.

- Adicionados boné azul (140 moedas) e cartola preta (200 moedas), desenhados sobre o personagem base com suporte às direções de movimento. Validação visual pendente.

- Adicionado tênis esportivo (180 moedas), variante azul do tênis colorido, com reaproveitamento dos sprites direcionais e das animações. Validação visual pendente.

## Organização do repositório

- Remoção do projeto alternativo e de três arquivos ZIP redundantes da raiz, preservados na branch backup/antes-limpeza.
- Projeto ativo e seus recursos mantidos integralmente.

## Documentação

- README em português com apresentação, execução e controles.
- Guias de jogabilidade, arquitetura, manutenção e testes.
- Orientações de contribuição e registro de versões.

## 2026-12-11 — Correções e melhorias (PR #18)

[Pull request #18](https://github.com/jofabio/KitchenRush/pull/18) · Merge `cef3171cd0dbb2591e4eef09f501b1de68b7d8a1`.

### Corrigido

- Mentor não é trocado durante a receita por aumento de XP; a confirmação ocorre ao concluir a missão.
- Alternativas do quiz passam a respeitar as dimensões internas das caixas.
- Histórico de perguntas passa a ser persistido, evitando repetição imediata entre ciclos quando possível.
- Sacola mostra todos os ingredientes, usando duas colunas quando necessário.
- Fichas nutricionais passam a ajustar escala, margens e altura das células conforme o conteúdo.

### Alterado

- Minigame das bebidas passou de alternância simples de A/D para desafio de ritmo com alvo e zona sorteados.
- Missões difíceis 8 e 9 receberam 60 segundos adicionais; desafio final mantém cinco minutos.
- Máscara preta substituída por óculos redondos e retangulares, com migração de compras antigas para o modelo redondo.

### Validação e recuperação

As correções foram integradas à main. Testes de compilação, execução, jogabilidade e posicionamento dos óculos permanecem pendentes de registro. O código anterior está preservado na branch backup/versao-estavel.

- Óculos retangulares reintegrados à loja (120 moedas): sprites próprios nas quatro direções, quatro quadros por direção.

- Tênis esportivo reintegrado à loja (180 moedas): sprites próprios em azul e branco, quatro direções e quatro quadros por direção.
