# Testes e qualidade

[Voltar ao README](../README.md)

## Escopo e estado

Este documento estabelece um roteiro reproduzível de testes manuais e regressão para a versão integrada no PR #18. A análise estática do código confirmou a presença das alterações, mas não comprova compilação ou funcionamento em execução. Todos os casos abaixo iniciam com status **pendente**, até serem executados e registrados pela equipe.

## Ambiente e evidências

Registrar versão do GameMaker e runtime, sistema operacional, commit testado (`git rev-parse HEAD`), resolução, usuário de teste, data e responsável. Usar conta de teste nova e, em separado, uma cópia de save antigo. Não sobrescrever dados pessoais. Guardar captura de tela ou vídeo, passos e mensagem de erro quando aplicável.

## Casos de regressão prioritários

| ID | Procedimento | Resultado esperado |
|---|---|---|
| REG-01 | Atingir 1.000, 3.000 ou 6.000 XP durante uma receita | Mentor, música e tema não mudam antes da conclusão |
| REG-02 | Concluir receita após atingir faixa de promoção | Mentor correspondente é atualizado; aviso e música coerentes |
| REG-03 | Falhar por tempo ou reprovar no final após ganho de XP | Não trocar mentor no meio da missão; recuperação funciona |
| REG-04 | Abrir questões com alternativas longas nos seis setores | Texto integral dentro da caixa, sem sobreposição |
| REG-05 | Esgotar perguntas de um setor/nível | Nenhuma repetição antes do esgotamento; novo ciclo evita repetição imediata se houver outra opção |
| REG-06 | Fechar e reabrir com histórico parcial de questões | Histórico do mesmo usuário é preservado |
| REG-07 | No minigame de bebidas, acertar a tecla dentro da zona | Progresso aumenta e próximo alvo é apresentado |
| REG-08 | Pressionar tecla errada, ambas, fora da zona ou aguardar expiração | Erro registrado; limite reinicia tentativa |
| REG-09 | Jogar bebidas nos quatro níveis | Metas, velocidade e tolerância correspondem à tabela de dificuldade |
| REG-10 | Iniciar missões 8 e 9 | Cronômetros iniciam em 4:30 e 4:15 |
| REG-11 | Coletar 3, 5, 6, 7 e 8 alimentos em missões aplicáveis | Todos os nomes aparecem na sacola, sem cortes |
| REG-12 | Remover ingrediente em receita livre | Nome e contador atualizam; preparo anterior é invalidado |
| REG-13 | Concluir cada uma das dez receitas | Ficha apresenta ingredientes, kcal, nutrientes e benefícios sem texto fora das células |
| REG-14 | Concluir desafio final com 8 ingredientes | Última linha, grupos, veredito e botão continuam legíveis |
| REG-15 | Comprar e equipar os óculos redondos | O modelo aparece na loja e no personagem, com preço correto |
| REG-16 | Caminhar com óculos nas quatro direções | Lentes alinhadas ao rosto; não aparecem na vista traseira |
| REG-17 | Carregar save que possua a máscara preta | Compra/equipamento migrados para óculos redondos |
| REG-18 | Reabrir o jogo após compra e missão concluída | XP, moedas, progresso, mentor e item permanecem |

| REG-19 | Abrir save com item temporariamente retirado equipado | Item desequipado, compra preservada e personagem visível |

## Testes funcionais adicionais

| ID | Cenário | Critério |
|---|---|---|
| FUN-01 | Criar conta, entrar, errar senha, trocar usuário | Mensagens adequadas e progresso independente |
| FUN-02 | Pular abertura pelo botão e Esc | A cozinha é aberta corretamente |
| FUN-03 | Caminhar junto a obstáculos | Sem atravessar balcões ou chef |
| FUN-04 | Interagir sem iniciar missão | Mensagem orienta falar com mentor |
| FUN-05 | Responder certo/errado no quiz | Feedback correto; acerto libera minigame |
| FUN-06 | Concluir minigames de todas as estações | Ingrediente coletado uma única vez |
| FUN-07 | Tentar finalizar receita incompleta | Bancada informa pendência |
| FUN-08 | Testar receita livre fora da faixa de kcal ou sem grupo | Rejeição com motivo |
| FUN-09 | Testar pia/fogão em ordem incorreta | Jogo orienta próxima etapa correta |
| FUN-10 | Errar e acertar sequência de montagem | Falhas e conclusão processadas sem duplicar recompensa |
| FUN-11 | Abrir loja e fechar durante missão | Cronômetro se comporta conforme regra de pausa |
| FUN-12 | Comprar item sem saldo | Compra rejeitada; saldo não fica negativo |
| FUN-13 | Alternar áudio e tela cheia | M e F11 funcionam sem travamento |
| FUN-14 | Encerrar campanha | Vídeo final e retorno ao fluxo previsto |
| FUN-15 | Reiniciar após save antigo ou arquivo inválido de teste | Recuperação ou estado inicial sem travamento |

## Teste de interface e compatibilidade

Executar em janela e tela cheia, incluindo 1280 × 720 e 1920 × 1080 se disponíveis. Verificar legibilidade, proporção, alinhamento, foco, textos com acentos, interação de teclado/mouse, contraste e sobreposição de modais. Testar a build empacotada em uma máquina sem o IDE, garantindo presença dos vídeos, fonte e áudio.

## Revisão estática

- Conferir que cada questão possui quatro alternativas e índice correto de 0 a 3.
- Verificar correspondência dos ingredientes entre os bancos e existência dos recursos referenciados.
- Comparar quantidade de missões com a quantidade de tempos.
- Analisar limites dos arrays e transições de estado.
- Conferir dados persistidos, migrações e tratamento de arquivos inválidos.
- Revisar diff e evitar incluir executáveis, saves ou arquivos pessoais desnecessários.

## Avaliação com jogadores

Para avaliação educacional e de experiência, utilizar participantes representativos do público-alvo, com consentimento e sem expor dados pessoais. Um roteiro pode combinar execução das tarefas, observação, questionário MEEGA+ ou SUS e comentários livres. Registrar instrumento, amostra, método de cálculo, resultados por dimensão e limitações. Não confundir opinião dos jogadores com teste funcional ou comprovação de aprendizagem. Este repositório não apresenta, nesta documentação, resultados empíricos verificados.

## Registro de execução

| Caso | Commit | Ambiente | Resultado | Evidência | Responsável/data |
|---|---|---|---|---|---|
| REG-01 | A preencher | A preencher | Pendente | — | — |

Estados recomendados: Pendente, Aprovado, Reprovado, Bloqueado. Ao abrir uma issue, incluir comportamento esperado, observado, reprodução, gravidade e evidência. Reexecutar o teste após a correção.

## Critério de liberação

Compilar o projeto ativo, concluir a campanha, validar os casos prioritários, registrar problemas restantes e testar o pacote final. Não publicar nova versão no itch.io apenas porque o merge foi concluído. Em caso de regressão grave, reverter o PR correspondente ou recuperar a versão estável preservada, sem apagar alterações posteriores de outros colaboradores.
