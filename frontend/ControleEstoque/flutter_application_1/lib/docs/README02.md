# Guia de Modelos (Data Layer)

Este diretório contém as classes de dados da aplicação. Utilizamos a biblioteca `json_serializable` para automatizar a conversão entre JSON e objetos Dart.

## Comparação: Gerador vs Manual

Existem duas formas principais de lidar com JSON no Flutter. Aqui está o porquê escolhemos a **Abordagem com Gerador**:

| Característica | Abordagem com Gerador (Atual) | Abordagem Manual |
| :--- | :--- | :--- |
| **Trabalho Braçal** | Quase nenhum (automático) | Alto (escrever `fromJson` e `toJson` para tudo) |
| **Risco de Erros** | Baixíssimo (o computador não erra letras) | Alto (qualquer erro de digitação quebra o código) |
| **Organização** | Arquivos separados (`.g.dart`) | Tudo dentro de um único arquivo |
| **Manutenção** | Rápida (só mudar o campo e rodar o comando) | Lenta (mudar em 3 ou 4 lugares por classe) |
| **Complexidade** | Simples de escalar para muitos modelos | Difícil de manter em projetos grandes |

**Resumo:** A abordagem manual é ótima para entender como as coisas funcionam por baixo do pano, mas o **Gerador** é o padrão usado em empresas e projetos profissionais pela sua segurança e velocidade.

> [!TIP]
> Você pode ignorar os arquivos `.g.dart`. Eles são arquivos de suporte gerados automaticamente e não devem ser editados manualmente.

## Como Criar ou Alterar um Modelo (O Passo a Passo)

Para que a "mágica" aconteça, você só precisa seguir estes **3 passos simples**:

1.  **Defina os campos** e o **construtor** da classe (os dados que você quer).
2.  Adicione as **3 linhas de "ponte"** (o `part`, o `factory` e o `Map` com o lambda `=>`).
3.  **Rode o comando** no terminal para gerar o código.

### Exemplo de Estrutura:

```dart
part 'exemplo.g.dart'; // 🔗 Conecta ao arquivo gerado

@JsonSerializable()
class Exemplo {
  final String nome; // 🏷️ 1. Defina o campo
  
  Exemplo({required this.nome}); // 🏗️ 2. Peça no construtor

  // 🌉 3. As pontes para o código automático:
  factory Exemplo.fromJson(Map<String, dynamic> json) => _$ExemploFromJson(json);
  Map<String, dynamic> toJson() => _$ExemploToJson(this);
}
```

---

## Como atualizar os modelos?

Sempre que você adicionar, remover ou alterar um campo em qualquer arquivo `.dart` nesta pasta, você deve rodar o seguinte comando no terminal (na raiz da pasta `flutter_application_1`):

```powershell
flutter pub run build_runner build --delete-conflicting-outputs
```

## Padronização
- **Nomes Singular**: Seguindo o padrão do Backend, todos os modelos estão no singular (ex: `Produto` em vez de `Produtos`).
- **CamelCase**: No Flutter, usamos `idProduto` em vez de `id_produto`.
