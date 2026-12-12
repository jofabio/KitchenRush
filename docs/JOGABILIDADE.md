# Guia de jogabilidade

[Voltar ao README](../README.md)

## Campanha

O jogador começa como estagiário e recebe receitas do mentor. Cada missão exige coletar ingredientes, passar pelos desafios correspondentes e finalizar o prato na bancada. Nas receitas livres, o jogador escolhe alimentos respeitando quantidade, grupos e energia. A missão final é uma avaliação mais exigente.

| Nº | Receita | Nível | Ingredientes | Tempo | Preparo adicional | XP de conclusão |
|---:|---|---|---:|---:|---|---:|
| 1 | Refeição equilibrada | Fácil | 3 | 5:00 | Fogão | 150 |
| 2 | Café da manhã nutritivo | Fácil | 3 | 4:45 | — | 200 |
| 3 | Almoço saudável | Médio | 3 | 4:30 | Pia | 250 |
| 4 | Lanche energético | Médio | 5 | 4:15 | — | 300 |
| 5 | Prato do Chef | Médio | 4 | 4:00 | — | 400 |
| 6 | Café tropical | Médio | 6 | 3:45 | — | 450 |
| 7 | Prato da horta | Médio | 5 | 4:00 | — | 475 |
| 8 | Almoço colorido | Difícil | 5 | 4:30 | Pia e fogão | 500 |
| 9 | Desafio das calorias | Difícil | 6 | 4:15 | Pia e fogão | 600 |
| 10 | O grande desafio do Chef | Final | 7–8 | 5:00 | Pia e fogão | 800 |

### Regras das receitas

- Missões 1–7: ingredientes definidos previamente. A receita é aprovada quando todos são coletados e a quantidade corresponde à missão.
- Missão 8: cinco ingredientes, 320–550 kcal, com proteína, carboidrato, vegetal e bebida.
- Missão 9: seis ingredientes, 450–650 kcal e os mesmos quatro grupos obrigatórios.
- Missão 10: sete ou oito ingredientes, 450–650 kcal, pelo menos dois vegetais, participação das seis estações e presença dos grupos proteína, carboidrato, vegetal, fruta, laticínio e bebida.
- A sacola não admite ingredientes duplicados. Nas missões livres, R permite remover um ingrediente; mudanças na composição invalidam a conclusão prévia de pia e fogão.
- O relógio limita o tempo da missão. Na loja e em determinados modais o tempo é pausado conforme o estado do jogo. Ao esgotar o tempo, a receita precisa ser reiniciada.

## Estações e minigames

| Estação | ID | Desafio | Controle |
|---|---:|---|---|
| Frutas | 0 | Acertar os números apresentados | 0–9 |
| Verduras | 1 | Cortar no ponto indicado | Espaço na zona verde |
| Grãos | 2 | Atingir o ponto de cozimento | Espaço |
| Proteínas | 3 | Manter a temperatura ideal | Setas cima/baixo |
| Laticínios | 4 | Dosar a quantidade | Segurar e soltar Espaço |
| Bebidas | 5 | Acertar tecla e ritmo da mistura | A ou D, na zona verde |

Para coletar um ingrediente, o jogador primeiro responde a uma questão da estação e depois conclui seu minigame. O limite de erros por tentativa é 3 no fácil, 2 no médio e 1 no difícil e final; ao atingir o limite, o minigame é reiniciado sem remover os alimentos anteriormente coletados. O tempo global continua conforme a lógica de pausa do jogo.

### Bebidas: mistura no ritmo

A cada batida, uma tecla A/D e uma zona de acerto são sorteadas. O marcador avança automaticamente; errar a tecla, pressionar fora da zona ou deixar o prazo expirar conta como falha.

| Parâmetro | Fácil | Médio | Difícil | Final |
|---|---:|---:|---:|---:|
| Acertos | 8 | 10 | 12 | 14 |
| Período máximo da batida (s) | 1,40 | 1,20 | 1,05 | 0,90 |
| Largura da zona (%) | 36 | 30 | 26 | 22 |

### Preparo e montagem

- Pia: higienizar os ingredientes solicitados, movimentando-se no desafio com WASD/setas e usando E para virar o alimento.
- Fogão: selecionar ingredientes com esquerda/direita e usar E no momento indicado; a ordem de preparo considera grãos, proteínas e hortaliças.
- Bancada: validar a receita e memorizar/reproduzir uma sequência de setas. A quantidade de comandos aumenta de 4 para 5, 6 e 7 conforme a dificuldade.
- Ficha nutricional: consultar a composição do prato e fechar com Enter, Espaço, E ou Esc.

## Banco de perguntas

Há 120 questões de múltipla escolha, cada uma com quatro alternativas, índice da resposta correta e explicação. O desafio final utiliza questões difíceis. O sorteio filtra a estação e a dificuldade, evita repetir perguntas no mesmo ciclo e preserva o histórico entre sessões. Quando o grupo é esgotado, ele é liberado para um novo sorteio, evitando repetir imediatamente a última pergunta quando há outra opção.

| Estação | Fácil | Médio | Difícil | Total |
|---|---:|---:|---:|---:|
| Frutas | 5 | 8 | 7 | 20 |
| Verduras | 5 | 7 | 7 | 19 |
| Grãos | 5 | 8 | 9 | 22 |
| Proteínas | 5 | 8 | 8 | 21 |
| Laticínios | 5 | 7 | 7 | 19 |
| Bebidas | 5 | 7 | 7 | 19 |
| Total | 30 | 45 | 45 | 120 |

A ordem das alternativas não é embaralhada pelo sorteio atual.

## Progressão e mentores

| Cargo | XP mínimo | Mentor |
|---|---:|---|
| Estagiário | 0 | Chef |
| Assistente de cozinha | 1.000 | Gennaro |
| Cozinheiro | 3.000 | Hiro |
| Chef de cozinha | 6.000 | Sofia |

Cada ingrediente concede 100 XP, com possibilidade de bônus nas frutas. A conclusão da missão concede o bônus da tabela da campanha. O cargo acompanha o XP, enquanto a troca de mentor, música e tema da cozinha é confirmada ao concluir a missão.

Um erro no quiz do desafio final reprova o jogador, reduz o cargo e encaminha para missões de reforço até recuperar a condição exigida para voltar ao desafio.

## Economia e personalização

As recompensas-base por missão são 40, 80, 120 e 250 moedas nos níveis fácil, médio, difícil e final. O bônus de rapidez depende da fração de tempo restante, multiplicada pela recompensa-base e arredondada em múltiplos de cinco.

Na loja (L), use esquerda/direita ou A/D para categorias, cima/baixo ou W/S para itens e Enter/Espaço para comprar, equipar ou retirar. A roupa ocupa um espaço próprio, mas a implementação atual exibe um único acessório por vez entre chapéu, óculos e acessórios, substituindo visualmente a skin quando utiliza sprite completo.

| Categoria | Opções (preço em moedas) |
|---|---|
| Roupas | Padrão (0), Cozinheiro (100), Urbano (150), Oriental (200), Acadêmico (250), Lendário (400) |
| Chapéus | Gorro de Natal (120), Fone de ouvido (120), Boné azul (140), Cartola preta (200) |
| Óculos | Redondos (90), Retangulares (120) |
| Acessórios | Tênis colorido (150), Tênis esportivo (180), Gravata borboleta (110), Relógio de pulso (160) |

As compras, os itens equipados, o XP, as moedas e o avanço da campanha são armazenados localmente. Não há sincronização online implementada.

## Aprendizagem e avaliação

O jogo trabalha reconhecimento de alimentos, grupos alimentares, energia, higiene e tomada de decisão na montagem de pratos. A ficha nutricional sintetiza os alimentos efetivamente escolhidos. Os valores e classificações são simplificados para a mecânica do jogo e devem ser revisados por responsáveis pelo conteúdo antes de utilização como material nutricional formal.
