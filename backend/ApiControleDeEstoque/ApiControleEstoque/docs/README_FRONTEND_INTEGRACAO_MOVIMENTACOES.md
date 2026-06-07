# Guia Para o Frontend: Mudancas Nas Movimentacoes de Estoque

Este documento explica o que mudou no backend das movimentacoes de estoque e o que o frontend precisa revisar para continuar integrado corretamente.

Rotas afetadas:

- `POST /api/MovimentacoesEstoque/venderProduto`
- `POST /api/MovimentacoesEstoque/descartarProduto`
- `POST /api/MovimentacoesEstoque/transferirProduto`
- `POST /api/MovimentacoesEstoque`

---

## 1. Resumo Das Mudancas No Backend

O backend passou a validar explicitamente:

- produto existente;
- estoque existente;
- estoque de origem e destino existentes na transferencia;
- funcionario solicitador existente;
- funcionario autenticador existente;
- senha do funcionario autenticador;
- IDs maiores que zero;
- tipo de movimentacao existente no `Post` generico;
- saldo suficiente em venda, descarte e transferencia.

Antes, algumas dessas falhas dependiam apenas da FK do banco. Agora a API retorna mensagens mais especificas antes de tentar inserir a movimentacao.

---

## 2. Novo Campo Obrigatorio Para Venda, Descarte e Transferencia

O frontend agora precisa enviar:

```ts
senhaFuncionarioAutenticador: string
```

Em C# o campo foi criado como:

```csharp
public string SenhaFuncionarioAutenticador { get; set; } = string.Empty;
```

Em JSON, por padrao do ASP.NET Core, o frontend deve enviar em camelCase:

```json
{
  "senhaFuncionarioAutenticador": "senha123"
}
```

---

## 3. Models Que O Frontend Deve Atualizar

### 3.1 Venda e Descarte

Modelo esperado para `venderProduto` e `descartarProduto`:

```ts
type MovimentacaoProdutoRequest = {
  idProduto: number;
  idEstoque: number;
  quantidade: number;
  idFuncionarioSolicitador: number;
  idFuncionarioAutenticador: number;
  senhaFuncionarioAutenticador: string;
  observacao?: string;
};
```

### 3.2 Transferencia

Modelo esperado para `transferirProduto`:

```ts
type TransferenciaEstoqueRequest = {
  idProduto: number;
  idEstoqueOrigem: number;
  idEstoqueDestino: number;
  quantidade: number;
  idFuncionarioSolicitador: number;
  idFuncionarioAutenticador: number;
  senhaFuncionarioAutenticador: string;
  observacao?: string;
};
```

### 3.3 Movimentacao Generica

Modelo esperado para `POST /api/MovimentacoesEstoque`:

```ts
type MovimentacaoEstoqueRequest = {
  idEstoque: number;
  idTipoMovimentacaoEstoque: number;
  idFuncionarioSolicitador: number;
  idFuncionarioAutenticador: number;
  idProduto: number;
  quantidade: number;
  dataHora: string;
  observacao: string;
  senhaFuncionarioAutenticador: string;
};
```

---

## 4. Validacoes Que O Frontend Deve Fazer Antes Do Submit

Antes de chamar a API, o frontend deve validar:

| Campo | Regra |
|-------|-------|
| Produto | Deve estar selecionado |
| Estoque | Deve estar selecionado |
| Estoque origem | Deve estar selecionado na transferencia |
| Estoque destino | Deve estar selecionado na transferencia |
| Origem e destino | Nao podem ser iguais |
| Quantidade | Deve ser maior que zero |
| Funcionario solicitador | Deve estar selecionado |
| Funcionario autenticador | Deve estar selecionado |
| Senha do autenticador | Deve ser informada |
| Tipo de movimentacao | Deve estar selecionado no `Post` generico |

Observacao: mesmo com validacao no frontend, o backend continua sendo a fonte final da regra. O frontend deve validar para melhorar experiencia; o backend valida para garantir seguranca.

---

## 5. Tratamento Das Novas Mensagens De Erro

O backend pode retornar `400 Bad Request` com mensagens como:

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

Recomendacao para o frontend:

- Exibir a mensagem retornada pela API quando existir `response.data.message`.
- Evitar mostrar erro generico quando a API ja devolveu uma mensagem clara.
- Em erro de senha, limpar somente o campo de senha e manter o restante do formulario preenchido.

---

## 6. Telas Que Precisam Ser Revisadas

O frontend deve procurar e revisar qualquer tela, modal, service ou formulario relacionado a:

- venda de produto;
- descarte de produto;
- transferencia de estoque;
- cadastro manual/generico de movimentacao;
- selecao de funcionario autenticador;
- login ou confirmacao de senha;
- services/clients que chamam `MovimentacoesEstoque`.

Pontos especificos:

- Adicionar input de senha do autenticador onde ainda nao existir.
- Garantir que a senha nao seja exibida em texto comum.
- Garantir que a senha nao seja persistida em localStorage/sessionStorage.
- Garantir que a senha seja descartada apos sucesso ou erro.
- Atualizar interfaces/types/models usados pelo service HTTP.
- Atualizar payload enviado nas chamadas `POST`.

---

## 7. Checklist Para Validar No Frontend

| Verificacao | Status esperado |
|-------------|-----------------|
| Venda envia `senhaFuncionarioAutenticador` | Deve enviar |
| Descarte envia `senhaFuncionarioAutenticador` | Deve enviar |
| Transferencia envia `senhaFuncionarioAutenticador` | Deve enviar |
| Movimentacao generica envia senha, se usada | Deve enviar |
| Form bloqueia quantidade zero ou negativa | Deve bloquear |
| Form bloqueia IDs vazios | Deve bloquear |
| Transferencia bloqueia origem igual ao destino | Deve bloquear |
| Erro de saldo insuficiente aparece para usuario | Deve aparecer |
| Erro de senha incorreta aparece para usuario | Deve aparecer |
| Erro de entidade inexistente aparece para usuario | Deve aparecer |
| Senha nao fica salva no navegador | Nao deve salvar |

---

## 8. Exemplo De Payloads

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

---

## 9. O Que Ainda Depende De Regra De Negocio

O backend ainda nao possui regra para funcionario autenticador inativo ou bloqueado, porque o modelo atual de `Funcionarios` nao possui campo de status.

Se essa regra for criada depois, o frontend provavelmente precisara:

- bloquear selecao de funcionario inativo;
- exibir status do funcionario;
- tratar nova mensagem de erro da API;
- talvez filtrar apenas autenticadores ativos na lista.

---

## 10. Conclusao

O frontend pode usar o `README_AUDITORIA.md` como referencia tecnica do backend, mas este arquivo deve ser o guia principal de integracao.

A principal mudanca para o frontend e enviar e validar `senhaFuncionarioAutenticador` nas movimentacoes sensiveis. A segunda mudanca e tratar mensagens de erro mais especificas retornadas pelo backend.
