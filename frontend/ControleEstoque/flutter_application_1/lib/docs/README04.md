# Resolução: Atualização de Estado Global (Global Refresh)

Este documento explica a implementação da estratégia de atualização automática da interface ao navegar entre telas, resolvendo o problema de "dados estagnados" ao retornar para listagens após operações de Create, Update ou Delete (CRUD).

## 🚩 O Problema
Ao utilizar o `StatefulShellRoute` do GoRouter, as abas da `BottomNavigationBar` (branches) mantêm seu estado preservado na memória. Isso significa que, se você sair da tela de **Produtos**, cadastrar um novo item e voltar, a lista de produtos não "sabe" que precisa buscar os dados novamente no servidor, exibindo informações desatualizadas.

---

## 🛠 A Solução: Notificador Global (`refreshNotifier`)

Implementamos um mecanismo de "Sinalização Global" extremamente simples e eficiente utilizando o `ValueNotifier` do Flutter.

### 1. O Notificador (`MainWrapper.dart`)
Criamos uma variável global chamada `refreshNotifier`. Ela funciona como um contador: sempre que o número aumenta, o App entende que precisa se reconstruir.

```dart
final refreshNotifier = ValueNotifier<int>(0);
```

### 2. O Escutador (Shell)
No `MainWrapper`, envolvemos o corpo da aplicação com um `ValueListenableBuilder`. Ele "escuta" o contador e, sempre que ele muda, reconstrói o `KeyedSubtree` que contém a navegação.

```dart
ValueListenableBuilder(
  valueListenable: refreshNotifier,
  builder: (context, refreshValue, _) {
    return KeyedSubtree(
      key: ValueKey(refreshValue), // Força a reconstrução completa das abas
      child: widget.navigationShell,
    );
  },
)
```

---

## 🚀 Como usar no dia a dia

Sempre que você realizar uma ação que altere dados no banco de dados (Salvar, Editar ou Deletar), você só precisa incrementar o contador antes de navegar de volta.

### Exemplo: Deletando um Produto
```dart
onPressed: () async {
  await _repository.deleteProduto(id);
  
  // 1. Notifica o sistema que os dados mudaram
  refreshNotifier.value++; 
  
  // 2. Navega para onde quiser (go ou pop)
  if (context.mounted) context.go("/produtos");
}
```

### Vantagens desta abordagem:
- **Simplicidade**: Uma única linha de código (`refreshNotifier.value++`) resolve o problema em qualquer tela.
- **Independência de Rota**: Funciona tanto com `context.go()` quanto com `context.pop()`.
- **Performance**: Apenas as abas do shell são reconstruídas, mantendo a estrutura global do app (AppBar, Drawer, BottomBar) intacta.
- **Zero Boilerplate**: Não precisa de Providers complexos, Streams ou herança de estado manual.

---

> [!TIP]
> Use esta técnica sempre que precisar que uma tela de listagem (que usa `FutureBuilder`) recarregue seus dados automaticamente após uma ação do usuário em outra tela da Navbar.

---

## 🆚 Diferença Crucial: Navbar vs Menu Lateral (Drawer)

É muito importante entender que **nem todas as telas do sistema precisam do `refreshNotifier`**. O comportamento da navegação muda dependendo de ONDE a tela base está.

### 1. Telas da Navbar (Produtos, Compras, Resumo, etc.)
Essas telas ficam "presas" dentro do `StatefulNavigationShell`. 
- **O Problema:** O GoRouter guarda essas telas num cache super agressivo. Voltar para elas com `pop()` ou `go()` **NÃO** roda o `build` de novo. Elas ficam "congeladas" para manter a performance.
- **A Solução:** Usamos o `refreshNotifier.value++` para **destruir o cache** e forçar a aba a se recriar do zero.

### 2. Telas do Menu Lateral / Drawer (Funcionários, Fornecedores, Tipos de Estoque)
Essas telas são rotas normais (Standard Routes) que abrem por cima do aplicativo inteiro.
- **Como funcionam:** Elas não sofrem com o cache do `StatefulNavigationShell`. 
- **A Solução:** Para atualizar a lista após criar ou editar algo, usamos a tática clássica do Flutter com `await` e `setState`:

**Exemplo na Lista chamando a edição/criação:**
```dart
onPressed: () async {
  // O await faz o Flutter "esperar" você fechar a tela da frente
  await context.push('/funcionarios/novo'); 
  
  // Quando a tela da frente fecha com o pop(), essa linha roda!
  if (mounted) setState(() {}); 
}
```

**Exemplo salvando e voltando:**
```dart
// Tela de Edição/Criação
onPressed: () async {
  await _repository.salvar(dados);
  // Fecha a tela atual de forma segura, acionando o setState() da tela anterior
  if (mounted) context.pop(); 
}
```

## ⚠️ Perigos na Navegação: `go` vs `pop`

- **O perigo do `go()` fora da Navbar:** Se você usar `context.go('/funcionarios')` após salvar, ele apagará toda a pilha de telas do celular. Se o usuário apertar o botão físico de "Voltar" do celular na tela de Funcionários, **o aplicativo irá fechar**, pois não haverá tela raiz para voltar.
- **O perigo do `push()` para voltar:** Nunca use `context.push('/lista')` para "voltar" após salvar algo. Isso cria um loop infinito de telas (Lista -> Editar -> Lista Nova -> Editar), consumindo a memória do celular e quebrando o botão de voltar.
- **A Regra de Ouro:** Para voltar, use **SEMPRE `context.pop()`** (ou `Navigator.pop(context)`). Apenas se estiver navegando entre as abas da Navbar é que o `go()` se faz necessário.
