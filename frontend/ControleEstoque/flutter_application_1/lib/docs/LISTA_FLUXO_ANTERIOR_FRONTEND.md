# Lista Para Apresentacao: Fluxo Anterior e Validacoes Ja Existentes no Frontend

Este documento resume, de forma objetiva, como o frontend do app ja funcionava antes das novas mudancas do backend nas movimentacoes de estoque.

## 1. Como Era o Fluxo Antes

Antes da nova exigencia de enviar `senhaFuncionarioAutenticador` diretamente para as rotas de movimentacao, o app ja possuia um fluxo de seguranca para registrar movimentacoes.

O fluxo era:

1. O usuario acessava a tela de nova movimentacao de estoque.
2. Escolhia o tipo de operacao:
   - Venda.
   - Descarte.
   - Transferencia.
   - Generica.
3. Selecionava o produto.
4. Selecionava o estoque.
5. No caso de transferencia, selecionava tambem o estoque de destino.
6. Informava a quantidade.
7. Preenchia uma observacao, quando necessario.
8. Ao tentar finalizar, o app abria uma tela modal de autenticacao de gestor.
9. O gestor informava e-mail e senha.
10. O frontend validava essas credenciais chamando a rota de login/autenticacao.
11. Se a autenticacao fosse aprovada, o app pegava o ID do funcionario autenticador.
12. Depois disso, o app enviava a movimentacao para a API com o ID do funcionario solicitador e o ID do funcionario autenticador.

Ou seja, antes da mudanca no backend, a senha do gestor era usada no frontend para confirmar a identidade dele antes de registrar a movimentacao, mas ela nao era enviada dentro do payload final da movimentacao.

## 2. O Que o Frontend Ja Tinha Implementado

O frontend ja tinha varias verificacoes e protecoes antes de chamar a API.

### Tela de movimentacoes

Na tela de nova movimentacao, o app ja tinha:

- Selecao do tipo de operacao.
- Selecao obrigatoria de produto.
- Selecao obrigatoria de estoque.
- Selecao de estoque de origem em transferencia.
- Selecao de estoque de destino em transferencia.
- Bloqueio para transferencia com estoque de origem igual ao estoque de destino.
- Campo de quantidade obrigatorio.
- Bloqueio para quantidade zero ou negativa.
- Campo de observacao.
- Campo de tipo de movimentacao para operacao generica.
- Validacao obrigatoria do tipo de movimentacao na operacao generica.

### Identificacao dos funcionarios

O app ja identificava:

- O funcionario solicitador com base no usuario logado.
- O funcionario autenticador por meio da autenticacao do gestor.

O solicitador era recuperado usando o e-mail salvo na sessao do app. O autenticador era obtido depois que o gestor digitava e-mail e senha no modal de autenticacao.

### Autenticacao do gestor

O app ja possuia um modal especifico para autenticacao do gestor.

Esse modal ja tinha:

- Campo de e-mail do gestor.
- Campo de senha do gestor.
- Senha mascarada com `obscureText`.
- Validacao para nao permitir senha vazia.
- Validacao para nao permitir e-mail vazio.
- Chamada para a API de autenticacao.
- Mensagem de erro caso as credenciais fossem invalidas.

### Tratamento de erros

O frontend ja possuia tratamento padrao de erros com `HandleError`.

Esse tratamento ja tentava ler mensagens retornadas pela API, principalmente pelos campos:

- `message`
- `Message`
- `msg`

Isso ajuda o app a exibir mensagens mais claras para o usuario quando o backend retorna um erro especifico.

## 3. O Que Mudou Depois

Com a mudanca do backend, nao basta mais apenas validar o gestor antes da movimentacao.

Agora o frontend tambem precisa enviar a senha do funcionario autenticador dentro do payload da movimentacao:

```json
{
  "senhaFuncionarioAutenticador": "senha123"
}
```

Essa senha deve ser enviada em:

- Venda.
- Descarte.
- Transferencia.
- Movimentacao generica.

## 4. Resumo Para o Professor

Antes da atualizacao do backend, o frontend ja fazia varias verificacoes antes de cadastrar uma movimentacao de estoque. Ele validava campos obrigatorios, bloqueava quantidade invalida, impedia transferencia para o mesmo estoque e exigia autenticacao de gestor antes de finalizar a operacao.

O que mudou foi o contrato com a API. A senha do gestor, que antes era usada apenas para autenticar o funcionario no frontend, agora tambem precisa ser enviada para o backend no corpo da requisicao da movimentacao. Assim, o backend consegue validar novamente a senha no momento exato em que a movimentacao e registrada.

Portanto, o frontend ja tinha parte importante da regra implementada. A principal adaptacao necessaria e transportar a senha digitada no modal de autenticacao ate o payload final, sem salvar essa senha no navegador ou em armazenamento local.
