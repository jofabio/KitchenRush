# Contribuindo com Mestres do Sabor

[Voltar ao README](README.md)

## Fluxo de trabalho

1. Atualize a main local com o Git antes de iniciar.
2. Crie uma branch específica para a tarefa.
3. Abra o projeto ativo no GameMaker e faça alterações pequenas e coerentes.
4. Execute o roteiro de [testes](docs/TESTES.md) relacionado à alteração.
5. Revise o diff, faça commit e push.
6. Abra um pull request para main e descreva os testes e limitações.
7. Após revisão, integre a mudança. Evite alterar a main diretamente.

```bash
git switch main
git pull --ff-only origin main
git switch -c fix/nome-da-correcao
# Edite e teste os arquivos.
git status
git diff
git add caminho/do/arquivo
git commit -m "fix: descreve a correcao"
git push -u origin fix/nome-da-correcao
```

## Convenções sugeridas

- Branches: feat/, fix/, docs/, refactor/ e backup/.
- Commits: feat (funcionalidade), fix (correção), docs (documentação), test (testes), refactor (estrutura) ou balance (ajuste de dificuldade).
- Preserve o estilo do GML existente, use nomes claros e comentários para regras complexas.
- Separe lógica de entrada/estado (Step), configuração/funções (Create) e desenho (Draw GUI).
- Não renomeie recursos YY/PNG manualmente sem atualizar referências. Prefira o IDE para importar recursos.
- Não inclua credenciais, arquivos de login, saves de jogadores nem dados identificáveis de participantes.
- Não inclua recursos de terceiros sem autorização/licença adequada. Registre créditos.

## Modelo de pull request

- Objetivo e problema resolvido.
- Arquivos e mecânicas afetados.
- Passos para testar.
- Resultado dos testes, capturas e limitações.
- Impacto sobre saves e conteúdo existente.
- Estratégia de reversão.

## Publicação

Após aprovação, atualize a main local, abra o YYP correto, gere o pacote para o alvo de distribuição escolhido no GameMaker e teste-o fora do IDE. Atualize a página do itch.io, descrevendo as mudanças e instruções de instalação. Guarde o identificador do commit utilizado para a build.

## Recuperação

A branch [backup/versao-estavel](https://github.com/jofabio/KitchenRush/tree/backup/versao-estavel) preserva a main anterior ao PR #18. Para corrigir um merge problemático compartilhado, prefira um commit de reversão em nova branch e outro PR, em vez de reset ou force push. O backup de código não inclui automaticamente os dados locais dos jogadores.
