# Relatorio de Auditoria: Movimentacoes de Estoque

Este documento registra o que foi verificado e implementado no backend para atender ao plano de testes das movimentacoes de estoque.

Rotas analisadas:

- `POST /api/MovimentacoesEstoque/venderProduto`
- `POST /api/MovimentacoesEstoque/descartarProduto`
- `POST /api/MovimentacoesEstoque/transferirProduto`
- `POST /api/MovimentacoesEstoque`

Arquivos alterados nesta etapa:

- `Models/Pesquisas.cs`
- `Models/MovimentacoesEstoque.cs`
- `Repository/AuthRepository.cs`
- `Repository/MovimentacoesEstoqueRepository.cs`
- `Controllers/MovimentacoesEstoqueController.cs`

---

## 1. O Que Ja Existia Antes

| Verificacao | Status | Local |
|-------------|--------|-------|
| Saldo antes da venda | Ja existia | `MovimentacoesEstoqueRepository.VenderOuDescartarAsync` |
| Saldo antes do descarte | Ja existia | `MovimentacoesEstoqueRepository.VenderOuDescartarAsync` |
| Saldo antes da transferencia | Ja existia | `MovimentacoesEstoqueRepository.TransferirAsync` |
| Bloqueio de origem igual ao destino | Ja existia | `TransferirAsync` retorna `-3` |
| Transacao na transferencia | Ja existia | `BeginTransaction`, `CommitAsync`, `RollbackAsync` |
| Rollback em erro SQL na transferencia | Ja existia | `catch` com `RollbackAsync` |

---

## 2. O Que Foi Implementado Agora

| Verificacao | Status atual | Local |
|-------------|--------------|-------|
| Campo `SenhaFuncionarioAutenticador` em venda/descarte | Implementado | `MovimentacaoProdutoRequest` |
| Campo `SenhaFuncionarioAutenticador` em transferencia | Implementado | `TransferenciaEstoqueRequest` |
| Campo `SenhaFuncionarioAutenticador` no `Post` generico | Implementado | `MovimentacoesEstoque` |
| Validacao de senha por ID do funcionario | Implementado | `AuthRepository.ValidarSenhaFuncionarioAsync` |
| Validacao explicita de produto existente | Implementado | `ValidarEntidadesMovimentacaoAsync` |
| Validacao explicita de estoque existente | Implementado | `ValidarEntidadesMovimentacaoAsync` |
| Validacao explicita de estoque destino existente | Implementado | `ValidarEntidadesMovimentacaoAsync` |
| Validacao explicita de funcionario solicitador | Implementado | `ValidarEntidadesMovimentacaoAsync` |
| Validacao explicita de funcionario autenticador | Implementado | `ValidarEntidadesMovimentacaoAsync` |
| Validacao de tipo de movimentacao no `Post` generico | Implementado | `CreateMovimentacaoAsync` |
| Validacao de IDs de funcionarios maiores que zero | Implementado | `CreateMovimentacaoAsync`, `VenderOuDescartarAsync`, `TransferirAsync` |
| Mensagens especificas no controller | Implementado | `MovimentacoesEstoqueController` |
| Fallback para erro de FK | Implementado | Retorno `-11` no repository |

---

## 3. Codigos de Retorno Usados

| Codigo | Significado |
|--------|-------------|
| `1` | Sucesso |
| `-1` | Quantidade ou IDs invalidos |
| `-2` | Saldo insuficiente |
| `-3` | Estoque de origem e destino iguais |
| `-4` | Produto inexistente |
| `-5` | Estoque inexistente ou estoque origem inexistente |
| `-6` | Estoque destino inexistente |
| `-7` | Funcionario solicitador inexistente |
| `-8` | Funcionario autenticador inexistente |
| `-9` | Senha do funcionario autenticador ausente ou incorreta |
| `-10` | Tipo de movimentacao inexistente |
| `-11` | Violacao de relacionamento/FK nao prevista pela validacao explicita |
| `-12` | Funcionario autenticador nao e Gestor |

---

## 4. Status Por Metodo

### `VenderProduto`

Implementado:

- Valida quantidade e IDs maiores que zero.
- Valida produto existente.
- Valida estoque existente.
- Valida funcionario solicitador existente.
- Valida funcionario autenticador existente.
- Valida senha do funcionario autenticador.
- Valida que o funcionario autenticador e Gestor.
- Valida saldo antes de registrar a venda.
- Retorna mensagens especificas para cada falha.

Ainda nao implementado:

- Regra de funcionario autenticador inativo/bloqueado.

---

### `DescartarProduto`

Implementado:

- Usa as mesmas validacoes de venda.
- Valida saldo antes do descarte.
- Retorna mensagem especifica para saldo insuficiente no descarte.

Ainda nao implementado:

- Regra de funcionario autenticador inativo/bloqueado.

---

### `TransferirProduto`

Implementado:

- Valida quantidade e IDs maiores que zero.
- Bloqueia transferencia para o mesmo estoque.
- Valida produto existente.
- Valida estoque de origem existente.
- Valida estoque de destino existente.
- Valida funcionario solicitador existente.
- Valida funcionario autenticador existente.
- Valida senha do funcionario autenticador.
- Valida que o funcionario autenticador e Gestor.
- Valida saldo no estoque de origem.
- Mantem saida e entrada dentro da mesma transacao.
- Faz rollback em caso de erro.

Ainda nao implementado:

- Teste automatizado simulando falha entre a saida e a entrada.
- Regra de funcionario autenticador inativo/bloqueado.

---

### `Post` de Movimentacao Generica

Implementado:

- Valida `IdEstoque > 0`.
- Valida `IdProduto > 0`.
- Valida `IdTipoMovimentacaoEstoque > 0`.
- Valida `IdFuncionarioSolicitador > 0`.
- Valida `IdFuncionarioAutenticador > 0`.
- Valida quantidade maior que zero.
- Valida existencia de produto, estoque, tipo de movimentacao e funcionarios.
- Valida senha do funcionario autenticador.
- Valida que o funcionario autenticador e Gestor.
- Valida saldo antes de saida ou descarte.
- Mantem fallback para erro de FK.

Ainda nao implementado:

- Regra de funcionario autenticador inativo/bloqueado.

---

## 5. Matriz Dos Casos De Teste

| Caso | Cenario | Status apos implementacao |
|------|---------|---------------------------|
| TC-001 | Venda com saldo suficiente | Implementado |
| TC-002 | Venda com saldo insuficiente | Implementado |
| TC-003 | Venda com quantidade igual ao saldo | Implementado |
| TC-004 | Venda com quantidade zero ou negativa | Implementado |
| TC-005 | Transferencia com saldo insuficiente | Implementado |
| TC-006 | Venda de produto inexistente | Implementado com validacao explicita |
| TC-007 | Transferencia de produto inexistente | Implementado com validacao explicita |
| TC-008 | Venda com funcionario solicitador inexistente | Implementado com validacao explicita |
| TC-009 | Venda com funcionario autenticador inexistente | Implementado com validacao explicita |
| TC-010 | Venda com ambos funcionarios inexistentes | Implementado com validacao explicita |
| TC-011 | Venda em estoque inexistente | Implementado com validacao explicita |
| TC-012 | Transferencia de estoque origem inexistente | Implementado com validacao explicita |
| TC-013 | Transferencia para estoque destino inexistente | Implementado com validacao explicita |
| TC-014 | Transferencia para mesmo estoque | Implementado |
| TC-015 | Venda com senha correta do autenticador | Implementado |
| TC-016 | Venda com senha incorreta do autenticador | Implementado |
| TC-017 | Venda sem informar senha | Implementado |
| TC-018 | Autenticador inativo/bloqueado | Nao implementado; campo/regra nao existe no modelo atual |
| TC-019 | Venda com ID de produto zero ou negativo | Implementado |
| TC-020 | Venda com ID de estoque zero ou negativo | Implementado |
| TC-021 | Venda com ID de funcionario zero ou negativo | Implementado |
| TC-022 | Transferencia sem sucesso parcial | Implementado estruturalmente por transacao |
| TC-023 | Falha no meio da transferencia | Estrutura implementada; falta teste automatizado de simulacao de falha |
| TC-024 | Descarte com saldo suficiente | Implementado |
| TC-025 | Descarte com saldo insuficiente | Implementado |

---

## 6. O Que Nao Foi Implementado

Ainda faltam apenas pontos que dependem de decisao de regra de negocio ou testes automatizados:

1. Funcionario autenticador inativo/bloqueado.
   - Motivo: a tabela/modelo `Funcionarios` nao possui campo de status, ativo, bloqueado ou similar.

2. Teste automatizado de rollback com falha no meio da transferencia.
   - Motivo: o backend ja possui transacao e rollback, mas nao existe projeto de testes automatizados configurado neste repositorio.

3. Validacao de saldo no `Post` generico.
   - Motivo: o `Post` generico aceita qualquer tipo de movimentacao. Para aplicar saldo nele, precisa definir quais tipos sao saida/descarte e se a rota generica deve continuar existindo para operacoes sensiveis.

4. Senha com hash seguro.
   - Motivo: o `AuthRepository` ainda compara senha em texto puro, seguindo o padrao ja existente no projeto. Para producao, recomenda-se BCrypt ou outro mecanismo de hash.

---

## 7. Conclusao

As validacoes principais do plano foram implementadas no backend: produto, estoque, funcionarios, senha do autenticador, IDs positivos, mensagens especificas e fallback de FK.

O backend agora esta aderente aos casos de teste funcionais de venda, descarte e transferencia, com excecao das regras ainda nao definidas no modelo atual: autenticador inativo/bloqueado, teste automatizado de falha transacional e politica de saldo para o `Post` generico.
