# Decisões de Arquitetura: Uso de string.Empty

Esta documentação explica o motivo técnico por trás da padronização do uso de `string.Empty` para inicialização de propriedades no projeto **ApiControleEstoque**.

## 1. O Problema: Nullable Reference Types (CS8618)

Com o recurso de *Nullable Reference Types* ativado no .NET, o compilador exige que propriedades de referência (como `string`) não nulas sejam inicializadas. Caso contrário, o aviso `CS8618` é gerado, indicando que a propriedade pode ser nula ao sair do construtor.

## 2. A Solução: string.Empty

Optamos por inicializar todas as propriedades de string obrigatórias com `string.Empty` em vez de permitir o valor `null`.

### Por que não deixar como null?

*   **Evita NullReferenceException:** Ao garantir que a string nunca seja nula, podemos chamar métodos como `.ToUpper()`, `.Trim()` ou verificar o `.Length` sem o risco de quebrar a aplicação com um erro de referência nula.
*   **Semântica de Domínio:** No nosso sistema de estoque, um nome ou descrição "vazia" é um estado de erro capturável pela validação, enquanto um valor "nulo" pode causar comportamentos inesperados em diferentes camadas (banco de dados, serialização JSON, front-end).
*   **Consistência na API:** Quando a API retorna um objeto, é mais seguro para o front-end receber `""` do que `null`, facilitando a renderização de componentes sem verificações extras de existência.

## 3. Exemplo Prático

```csharp
// Forma correta utilizada no projeto
public string Descricao { get; set; } = string.Empty;

// Isso evita que precisemos fazer:
// if (objeto.Descricao != null) { ... }
```

## 4. Conclusão

O uso de `string.Empty` é uma prática de **Programação Defensiva** que visa aumentar a estabilidade do código, reduzir bugs em produção e satisfazer as exigências de segurança do compilador moderno do C#.
