# Sprint 3 — FastPass do estudante

A refatoração cobre inscrição gratuita por dia e turno, notificação do resultado e validação de entrada pela catraca FastPass.

| Método | Complexidade antes | Complexidade depois | ABC antes | ABC depois | Mudança |
| --- | ---: | ---: | ---: | ---: | --- |
| `InscricoesFastpassController#create` | 6 | 5 | 26,65 | 16,76 | Validação do turno informado e gravação sob o bloqueio usado na confirmação do sorteio. |
| `NotificarResultadosFastpass.executar` | 7 | 3 | 32,80 | 15,26 | Seleção de resultados concluídos, mensagem e gravação idempotente com responsabilidades separadas. |
| `ValidarEntrada#executar` | 8 | 4 | 28,18 | 10,63 | Verificações de bloqueio separadas da liberação e da cobrança transacional. |
| `ValidarEntrada#impedimento_fastpass` | 8 | 7 | 21,77 | 13,75 | Verificação de elegibilidade separada da comparação do horário com a faixa sorteada. |

A tabela usa uma estimativa local baseada na árvore sintática do Prism. A complexidade soma um às decisões e o ABC usa a norma das contagens de atribuições, chamadas e condições. Os valores são preliminares. O Saikuro falhou ao carregar `rdoc/usage` e o Windows bloqueou extensões nativas ao executar o RubyCritic e o RuboCop.

## Verificação

- Os arquivos Ruby alterados passaram na checagem de sintaxe. O RDoc 6.14.0 gerou a documentação dos métodos adicionados.
- As features Cucumber existentes incluem inscrição repetida, notificação antecipada e sem duplicação, limites da faixa, saldo insuficiente e acesso comum após derrota no sorteio.
- O RSpec ganhou um cenário para impedir a publicação de um resultado quando o turno ainda está aberto. A execução do RSpec e do Cucumber ficou bloqueada porque o Bundler não reconheceu a instalação de `haml-rails` 3.1.0 no ambiente local. A cobertura acima de 90% segue pendente de medição.

Com o bundle instalado, rode `COVERAGE=1 bundle exec rspec` (no PowerShell, use `$env:COVERAGE = "1"` antes do comando) e confira a cobertura por arquivo no relatório do SimpleCov. As features do escopo podem ser executadas com:

```text
bundle exec cucumber features/inscricao_unica_fastpass.feature features/notificacao_sorteio_fastpass.feature features/validacao_fastpass.feature
```
