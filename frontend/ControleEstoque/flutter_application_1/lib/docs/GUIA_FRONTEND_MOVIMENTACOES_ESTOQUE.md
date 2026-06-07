# Guia de Integracao Frontend: Movimentacoes de Estoque

Este documento traduz as mudancas recentes do backend de movimentacoes de estoque para a realidade deste projeto Flutter. Ele deve ser usado junto com `README_AUDITORIA.md`, que documenta a auditoria do backend.

Data de referencia: 19/05/2026.

## 1. Contexto do Projeto Frontend

O projeto e um aplicativo Flutter de controle de estoque chamado Golden Horse. A integracao com a API esta centralizada em repositorios dentro de `lib/data/repositories`, usando `Dio` e `ApiConfig.baseUrl`.

Arquivos mais relevantes para esta mudanca:

| Area | Arquivo |
|------|---------|
| Tela de nova movimentacao | `lib/pages/movimentacoesEstoque_page/criar_movimentacao_page.dart` |
| Repository das movimentacoes | `lib/data/repositories/movimentacao_estoque_repository.dart` |
| Model da movimentacao generica | `lib/data/models/movimentacao_estoque.dart` |
| JSON gerado do model | `lib/data/models/movimentacao_estoque.g.dart` |
| Bottom sheet de autenticacao | `lib/pages/movimentacoesEstoque_page/widgets/autenticacao_gestor_bottom_sheet.dart` |
| Tratamento padrao de erro | `lib/utils/handleError.dart` |
| Configuracao da API | `lib/data/api_config.dart` |

O fluxo atual de movimentacao ja possui:

- Venda, Descarte, Transferencia e Generica.
- Validacao de produto selecionado.
- Validacao de estoque selecionado.
- Validacao de estoque destino na transferencia.
- Bloqueio de origem igual ao destino.
- Validacao de quantidade maior que zero.
- Solicitador carregado pelo e-mail salvo em `SharedPreferences`.
- Autenticacao de gestor antes de finalizar a movimentacao.
- `obscureText: true` no campo de senha do bottom sheet.

O ponto principal ainda pendente para a nova API e que a senha digitada no bottom sheet hoje e usada apenas para validar o gestor via `/api/Auth/login`. O metodo retorna somente o `idFuncionario`, mas a nova API de movimentacoes exige que a mesma senha tambem seja enviada no payload como `senhaFuncionarioAutenticador`.

## 2. Rotas Afetadas

As rotas afetadas no backend sao:

| Operacao | Rota |
|----------|------|
| Venda | `POST /api/MovimentacoesEstoque/venderProduto` |
| Descarte | `POST /api/MovimentacoesEstoque/descartarProduto` |
| Transferencia | `POST /api/MovimentacoesEstoque/transferirProduto` |
| Movimentacao generica | `POST /api/MovimentacoesEstoque` |

## 3. O Que Mudou no Backend

O backend agora valida explicitamente:

- Produto existente.
- Estoque existente.
- Estoque de origem e destino existentes na transferencia.
- Funcionario solicitador existente.
- Funcionario autenticador existente.
- Senha do funcionario autenticador.
- IDs maiores que zero.
- Tipo de movimentacao existente no POST generico.
- Saldo suficiente em venda, descarte e transferencia.

Antes, parte dessas falhas dependia de erro de chave estrangeira no banco. Agora a API retorna mensagens mais especificas antes de tentar inserir a movimentacao.

## 4. Novo Campo Obrigatorio

O frontend deve enviar este campo em venda, descarte, transferencia e movimentacao generica:

```json
{
  "senhaFuncionarioAutenticador": "senha123"
}
```

No backend, o campo foi adicionado como:

```csharp
public string SenhaFuncionarioAutenticador { get; set; } = string.Empty;
```

Como o ASP.NET Core serializa por padrao em camelCase, o nome esperado no JSON e:

```text
senhaFuncionarioAutenticador
```

## 5. Impacto no Fluxo Atual do Flutter

### 5.1 Estado atual encontrado

Em `criar_movimentacao_page.dart`, a tela chama:

- `_repository.venderProduto({...})`
- `_repository.descartarProduto({...})`
- `_repository.transferirProduto({...})`
- `_repository.createMovimentacaoGenerica(movimentacao)`

Os payloads de venda, descarte e transferencia ja enviam:

- `idProduto`
- `idEstoque` ou `idEstoqueOrigem`
- `idEstoqueDestino` na transferencia
- `quantidade`
- `idFuncionarioSolicitador`
- `idFuncionarioAutenticador`
- `observacao`

Mas ainda nao enviam:

- `senhaFuncionarioAutenticador`

Na movimentacao generica, o model `MovimentacaoEstoque` tambem ainda nao possui o campo:

- `senhaFuncionarioAutenticador`

### 5.2 Bottom sheet de autenticacao

O arquivo `autenticacao_gestor_bottom_sheet.dart` possui `emailController` e `senhaController`, mas retorna apenas:

```dart
Navigator.pop(context, gestor.idFuncionario);
```

Para atender a nova API, o fluxo precisa devolver tambem a senha digitada. Uma opcao segura e criar um pequeno objeto de resultado, por exemplo:

```dart
class AutenticacaoGestorResultado {
  final int idFuncionario;
  final String senha;

  AutenticacaoGestorResultado({
    required this.idFuncionario,
    required this.senha,
  });
}
```

Assim o bottom sheet pode retornar `AutenticacaoGestorResultado` em vez de `int`.

Importante: a senha deve permanecer apenas em memoria durante o submit. Ela nao deve ser salva em `SharedPreferences`, `localStorage`, `sessionStorage`, logs, debug prints ou models persistidos.

## 6. Models e Payloads Esperados

### 6.1 Venda e Descarte

Payload esperado para `venderProduto` e `descartarProduto`:

```dart
{
  "idProduto": idProduto,
  "idEstoque": idEstoque,
  "quantidade": quantidade,
  "idFuncionarioSolicitador": idFuncionarioSolicitador,
  "idFuncionarioAutenticador": idFuncionarioAutenticador,
  "senhaFuncionarioAutenticador": senhaFuncionarioAutenticador,
  "observacao": observacao,
}
```

### 6.2 Transferencia

Payload esperado para `transferirProduto`:

```dart
{
  "idProduto": idProduto,
  "idEstoqueOrigem": idEstoqueOrigem,
  "idEstoqueDestino": idEstoqueDestino,
  "quantidade": quantidade,
  "idFuncionarioSolicitador": idFuncionarioSolicitador,
  "idFuncionarioAutenticador": idFuncionarioAutenticador,
  "senhaFuncionarioAutenticador": senhaFuncionarioAutenticador,
  "observacao": observacao,
}
```

### 6.3 Movimentacao Generica

O model `MovimentacaoEstoque` precisa receber o novo campo:

```dart
final String? senhaFuncionarioAutenticador;
```

E o construtor deve permitir o preenchimento:

```dart
this.senhaFuncionarioAutenticador,
```

Depois disso, o arquivo gerado `movimentacao_estoque.g.dart` deve incluir:

```dart
'senhaFuncionarioAutenticador': instance.senhaFuncionarioAutenticador,
```

Recomendacao: apos alterar o model anotado com `@JsonSerializable()`, rodar:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Payload esperado para `POST /api/MovimentacoesEstoque`:

```dart
{
  "idEstoque": idEstoque,
  "idTipoMovimentacaoEstoque": idTipoMovimentacaoEstoque,
  "idFuncionarioSolicitador": idFuncionarioSolicitador,
  "idFuncionarioAutenticador": idFuncionarioAutenticador,
  "idProduto": idProduto,
  "quantidade": quantidade,
  "dataHora": dataHora,
  "observacao": observacao,
  "senhaFuncionarioAutenticador": senhaFuncionarioAutenticador,
}
```

## 7. Validacoes Que o Frontend Deve Manter

A tela `criar_movimentacao_page.dart` ja cobre boa parte das validacoes. Ainda assim, a lista final esperada e:

| Campo | Regra esperada |
|-------|----------------|
| Produto | Deve estar selecionado |
| Estoque | Deve estar selecionado |
| Estoque origem | Deve estar selecionado na transferencia |
| Estoque destino | Deve estar selecionado na transferencia |
| Origem e destino | Nao podem ser iguais |
| Quantidade | Deve ser maior que zero |
| Funcionario solicitador | Deve existir na sessao |
| Funcionario autenticador | Deve ser obtido pela autenticacao do gestor |
| Senha do autenticador | Deve ser informada |
| Tipo de movimentacao | Deve estar selecionado no POST generico |

Observacao: o frontend deve validar para melhorar a experiencia, mas o backend continua sendo a fonte final da regra.

## 8. Tratamento de Erros

O arquivo `lib/utils/handleError.dart` ja tenta extrair `message`, `Message` ou `msg` de respostas JSON. Isso esta alinhado com a nova recomendacao do backend.

Mensagens que podem chegar da API:

- `Quantidade e IDs devem ser maiores que zero.`
- `Saldo insuficiente no estoque para esta venda.`
- `Saldo insuficiente no estoque para este descarte.`
- `Saldo insuficiente no estoque de origem.`
- `Estoque de origem e destino nao podem ser iguais.`
- `Produto inexistente.`
- `Estoque inexistente.`
- `Estoque de origem inexistente.`
- `Estoque de destino inexistente.`
- `Funcionario solicitador inexistente.`
- `Funcionario autenticador inexistente.`
- `Senha do funcionario autenticador ausente ou incorreta.`
- `Tipo de movimentacao inexistente.`

Recomendacoes para a tela:

- Exibir a mensagem retornada pela API quando existir `response.data.message`.
- Evitar substituir mensagens especificas por erro generico.
- Em erro de senha, limpar somente o campo de senha do bottom sheet, mantendo a movimentacao preenchida.
- Nao registrar a senha em logs ou mensagens de erro.

## 9. Checklist de Ajuste no Projeto

| Verificacao | Status atual no projeto | Acao esperada |
|-------------|-------------------------|---------------|
| Venda envia `senhaFuncionarioAutenticador` | Pendente | Adicionar no map enviado a `venderProduto` |
| Descarte envia `senhaFuncionarioAutenticador` | Pendente | Adicionar no map enviado a `descartarProduto` |
| Transferencia envia `senhaFuncionarioAutenticador` | Pendente | Adicionar no map enviado a `transferirProduto` |
| Movimentacao generica envia senha | Pendente | Atualizar `MovimentacaoEstoque` e gerar JSON |
| Bottom sheet retorna senha | Pendente | Retornar objeto com ID e senha |
| Senha aparece mascarada | Implementado | Manter `obscureText: true` |
| Quantidade zero/negativa bloqueada | Implementado | Manter validacao |
| Origem igual ao destino bloqueada | Implementado | Manter validacao |
| Tipo generico obrigatorio | Implementado | Manter validacao |
| Erro da API exibido ao usuario | Parcialmente implementado | Conferir SnackBars e `HandleError` |
| Senha salva em armazenamento local | Nao encontrado no fluxo de movimentacao | Garantir que continue assim |

## 10. Plano Recomendado de Implementacao

1. Criar um resultado tipado para o bottom sheet de gestor.
2. Alterar `AutenticacaoGestorBottomSheet.show` para retornar `AutenticacaoGestorResultado?`.
3. Em `criar_movimentacao_page.dart`, substituir `idAutenticador` por `auth.idFuncionario` e `auth.senha`.
4. Adicionar `senhaFuncionarioAutenticador` nos payloads de venda, descarte e transferencia.
5. Adicionar `senhaFuncionarioAutenticador` no model `MovimentacaoEstoque`.
6. Rodar o `build_runner` para atualizar `movimentacao_estoque.g.dart`.
7. Conferir se `HandleError` esta exibindo a mensagem clara retornada pelo backend.
8. Testar manualmente os cenarios de sucesso, senha incorreta, saldo insuficiente e origem igual ao destino.

## 11. Exemplos de Payload

### Venda

```json
{
  "idProduto": 1,
  "idEstoque": 2,
  "quantidade": 5,
  "idFuncionarioSolicitador": 3,
  "idFuncionarioAutenticador": 4,
  "senhaFuncionarioAutenticador": "senha123",
  "observacao": "Venda no balcao"
}
```

### Descarte

```json
{
  "idProduto": 1,
  "idEstoque": 2,
  "quantidade": 1,
  "idFuncionarioSolicitador": 3,
  "idFuncionarioAutenticador": 4,
  "senhaFuncionarioAutenticador": "senha123",
  "observacao": "Produto avariado"
}
```

### Transferencia

```json
{
  "idProduto": 1,
  "idEstoqueOrigem": 2,
  "idEstoqueDestino": 5,
  "quantidade": 10,
  "idFuncionarioSolicitador": 3,
  "idFuncionarioAutenticador": 4,
  "senhaFuncionarioAutenticador": "senha123",
  "observacao": "Reposicao interna"
}
```

## 12. Pontos de Atencao

- O backend ainda nao possui regra de funcionario autenticador inativo ou bloqueado, porque o modelo atual de funcionarios nao possui campo de status.
- O app possui tela de login com opcao de lembrar credenciais. Esse comportamento e separado da senha do autenticador da movimentacao. A senha do autenticador da movimentacao nao deve ser persistida.
- O fluxo de compras possui outro bottom sheet de autenticacao dentro de `criar_compra_page.dart`. A mudanca descrita neste documento vale diretamente para movimentacoes de estoque. Compras so precisam ser revisadas se o backend de compras passar a exigir senha do autenticador no payload.

## 13. Conclusao

A principal mudanca para o frontend e transportar a senha do funcionario autenticador do bottom sheet ate o payload das rotas de movimentacao, sem persistir esse valor. A tela de movimentacao ja tem boa parte das validacoes funcionais, mas precisa atualizar o contrato enviado para a API.

Depois dessa adequacao, o frontend deve conseguir aproveitar as mensagens especificas do backend e manter o formulario preenchido quando houver erro de saldo, entidade inexistente ou senha incorreta.
