# Controle de Estoque - FrontEnd

Este é o repositório da interface do usuário para o sistema de Controle de Estoque, desenvolvido em Flutter. O projeto utiliza uma arquitetura moderna focada em performance e reutilização de código.

## 🛠 Arquitetura de Navegação: MainWrapper & Shell

Este projeto utiliza uma abordagem de **Shell Navigation** utilizando o pacote `GoRouter`. 

### O Conceito de Shell (Casca)
O `MainWrapper` atua como a moldura persistente do aplicativo. Ele contém os elementos de interface que são comuns a todas as telas principais:
- **AppBar**: Título da página e notificações.
- **Drawer**: Menu lateral para configurações e tabelas de apoio.
- **NavigationBar**: Menu inferior para alternar entre as funcionalidades principais.

---

### StatefulShellRoute
Diferente das rotas comuns, o `StatefulShellRoute`:
- **Mantém o Estado**: Se você preencher um filtro na tela de Produtos e alternar para a Home, ao voltar para Produtos, o filtro continuará lá.
- **Scroll Independente**: Cada aba mantém sua própria posição de rolagem.
- **Performance**: Reduz o trabalho do Flutter ao não precisar recriar elementos globais a cada troca de aba.

---

### FloatingActionButton Dinâmico
Para manter o código limpo, o botão flutuante principal é gerenciado pelo `MainWrapper`:
- Ele verifica `navigationShell.currentIndex`.
- Se o índice for `1` (Produtos), ele exibe o botão de Adicionar Produto.
- Caso contrário, ele se oculta automaticamente.

---

## 🎨 Identidade Visual
O sistema utiliza uma paleta de cores **Corporate Blue & White**:
- **Principal**: `#0066FF` (Azul Royal)
- **Fundo**: `#F4F7FA` (Cinza Azulado Leve)
- **Contraste**: `#0F172A` (Azul Marinho Navy)

---

## 🏗 Como expandir o projeto
1. **Adicionar novas telas**: Adicione um novo `StatefulShellBranch` no `app_router.dart`.
2. **Novos Repositórios**: Devem ser criados em `lib/data/repositories/` utilizando o cliente `Dio`.
3. **Novos Modelos**: Devem ser criados em `lib/data/models/` com suporte a `fromJson`.

---

> [!NOTE]
> Este projeto foi desenvolvido seguindo as melhores práticas ensinadas no curso **Mais Pra Ti**.
