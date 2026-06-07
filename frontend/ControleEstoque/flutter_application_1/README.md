# 🐴 Golden Horse — Controle de Estoque Premium

> **Gestão de precisão para o mercado de luxo.**
> Um aplicativo Flutter moderno, responsivo e altamente seguro para controle de inventário integrado.

---

## 🚀 Visão Geral

O **Golden Horse** é uma solução de front-end desenvolvida em **Flutter** para o gerenciamento inteligente de estoques, produtos, fornecedores e compras. Projetado com uma estética refinada (tons de azul-escuro e dourado) e focada na experiência do usuário, o sistema atende desde telas mobile compactas até interfaces completas de desktop/tablet.

---

## ✨ Recursos Core

*   🔐 **Fluxo de Autenticação Seguro**: Roteamento controlado por guards do `GoRouter`, garantindo que nenhuma tela interna seja acessada sem credenciais ativas. Inclui suporte a "Lembrar-me" persistente.
*   🛒 **Compra Inteligente vs. Simples**:
    *   **Modo Simples**: Registra apenas o faturamento da aquisição.
    *   **Modo Inteligente**: Automatiza a entrada de estoque física. Exige **Autenticação em Duas Etapas de um Gestor Autorizado** via BottomSheet de segurança em tempo real.
*   🔄 **4 Tipos de Movimentações de Estoque**: Venda, Descarte, Transferência (com validação de origem $\neq$ destino) e Entrada Genérica.
*   📦 **Consulta de Estoque por Barcode**: Integração nativa com câmera via scanner para localização instantânea de itens em múltiplos estoques.
*   📊 **KPIs Dinâmicos e Busca Avançada**: Todas as listagens contam com análise agregada em tempo real (totalizadores, filtros por múltiplos critérios) e destaque de texto com *Live Highlight*.
*   🛡️ **Proteção contra Remoção Acidental**: Validação ativa de integridade referencial antes da deleção de produtos, fornecedores e funcionários, exibindo um banner de aviso caso possuam históricos vinculados.

---

## 🛠️ Tecnologias e Padrões de Projeto

*   **Linguagem & Framework**: Dart 3.x & Flutter 3.x
*   **Gerenciamento de Rotas**: `go_router` (com Shell Routes para navegação de abas fluida e integrada)
*   **Gerenciamento de Estado**: Reatividade nativa leve via `ValueNotifier` e `FutureBuilder` com atualizações disparadas através do `refreshNotifier` de controle global.
*   **Cliente HTTP**: `Dio` (com tratamento de exceções padronizado via `HandleError`)
*   **Armazenamento Local**: `shared_preferences` para estados de sessão de login.

---

## ⚙️ Configuração Inicial

### 1. Conexão com o Backend (API)

A base URL da API é configurada de forma centralizada em `lib/data/api_config.dart`.
Para conectar seu dispositivo físico na rede local, certifique-se de que a API está rodando no mesmo Wi-Fi e configure o arquivo:

```dart
class ApiConfig {
  // IP da sua máquina servidora na rede local
  static const String ip = '192.168.1.106';

  // Porta da API backend (.NET)
  static const int port = 5010;

  static String get baseUrl => 'http://$ip:$port';
}
```

### 2. Rodando o Projeto

Para executar o aplicativo em modo de desenvolvimento:

```bash
# Obter dependências do Pub
flutter pub get

# Rodar o build_runner para gerar os arquivos JSON anotados (Models)
flutter pub run build_runner build --delete-conflicting-outputs

# Executar o app
flutter run
```

---

## 🎨 Design System & Visuals

*   **Cor Primária**: `#0B1F3A` (Azul Escuro Real)
*   **Cor Secundária**: `#C5A46D` (Dourado Ateliê)
*   **Cor de Destaque**: `#101C31` (Azul de Contraste)
*   **Fundo**: `#F8FAFC` / `#FFFFFF` (Limpo e minimalista)

---
© 2026 Golden Horse S/A. Todos os direitos reservados.
