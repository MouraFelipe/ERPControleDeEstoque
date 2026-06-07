# 🧪 Suíte de Testes de Regras de Negócio e Integridade Backend

Este diretório contém a suíte de testes de integração automatizados desenvolvida em PowerShell para assegurar a consistência, integridade física, integridade referencial e auditoria das movimentações de estoque, compras e produtos do sistema **ApiControleEstoque**.

---

## 🚀 Como Executar a Suíte de Testes

### Pré-requisitos
1. **Banco de Dados**: Instância ativa do SQL Server LocalDB (`(localdb)\MSSQLLocalDB`) com o banco de dados `trabalhofinaldb` criado.
2. **Ambiente de Execução**: PowerShell 5.1 ou superior (com permissão de bypass para execução de scripts locais).
3. **Compilação do Backend**: SDK do .NET 8 instalado.

### Comando para Execução
Abra o console do PowerShell na pasta raiz do projeto e execute o comando abaixo:

```powershell
powershell -ExecutionPolicy Bypass -File .\test_business_rules.ps1
```

> [!NOTE]
> **Inicialização Automática**: O script verifica automaticamente se a API está escutando na porta `5010`. Caso contrário, inicia o servidor `dotnet run` em segundo plano e, ao final da execução, realiza a finalização do processo de forma limpa.

---

## 📐 Matriz de Casos de Teste e Cobertura

O script executa 23 cenários de teste divididos em três grandes pilares de negócio:

### 1. Movimentações de Estoque (`TC-001` a `TC-014`)
* **Saldo Mínimo e Vendas**: Bloqueio de vendas com saldo insuficiente ou chaves estrangeiras inválidas.
* **Autenticação**: Exigência de senha válida e verificação de privilégios para aprovação de movimentações.
* **Transferência e Descarte**: Validação de saldo de depósitos de origem e bloqueio de transferências redundantes para o mesmo local.
* **Imutabilidade e Rastreabilidade**: Bloqueio ativo de atualizações (`PUT`) ou deleções físicas (`DELETE`) em movimentações já salvas para atender aos requisitos de auditoria.

### 2. Compras Mestres com Entrada Automática (`TC-015` a `TC-018`)
* **Regras de Compra Mestre**: Lançamento de compras associado ao incremento automático do saldo físico no estoque.
* **Hardcode de Segurança**: Conexão explícita com o estoque ID `2` (Depósito Central Compras) conforme regras de negócio estabelecidas.
* **Nível de Acesso**: Bloqueio de lançamentos aprovados por funcionários comuns (não pertencentes ao setor "Gestor").

### 3. Produtos e Códigos de Barra (`TC-019` a `TC-023`)
* **Unicidade de Identificação**: Garantia de exclusividade para o código de barras no cadastro de produtos.
* **Consolidação de Dados**: Testes para os endpoints de saldo agrupado por estoque e histórico recente de movimentações por produto.
* **Integridade Referencial**: Impedimento de deleção física de produtos com histórico de compras ou movimentações existentes.

---

## 📈 Resultados da Execução

Os resultados consolidados da última bateria de execução estão documentados em detalhes no relatório [walkthrough.md](file:///C:/Users/ResTIC55/.gemini/antigravity/brain/65f0c3ff-03e2-459f-9a05-5d88395d53d9/walkthrough.md).

> **Aprovados**: 23 / 23 casos de teste (100% de sucesso)
