# Golden Horse - Controle de Estoque Premium

## Sistema de Gestão de Estoque para Mercado de Luxo

---

## Sobre o Projeto

Aplicativo mobile/desktop desenvolvido em **Flutter** com **Material Design 3** para gestão de estoque da marca **Golden Horse**. O sistema consome uma API REST (.NET) e oferece funcionalidades completas de cadastro, movimentação, compras e relatórios, com design sofisticado nas cores azul marinho e dourado.

**Tecnologias:** Flutter, Dart, GoRouter, Dio, json_serializable, mobile_scanner, fl_chart, PDF printing, SharedPreferences

---

## Divisão da Apresentação (Grupo de 4 Pessoas)

### Membro 1 — Líder (Visão Geral, Arquitetura, Autenticação, Dashboard e Relatórios)

> Fala a maior parte, abre e conduz a apresentação.

**O que apresentar:**

1. **Introdução ao projeto** — O que é o sistema, qual problema resolve, público-alvo (mercado de luxo)
2. **Tecnologias utilizadas** — Flutter, Dio, GoRouter, JSON serialization, Material 3
3. **Arquitetura do sistema** — Como o app se divide em camadas (Presentation/Pages, Data/Repositories, Models), fluxo de navegação com GoRouter, como o estado é gerenciado (FutureBuilder + ValueNotifier)
4. **Autenticação e segurança** — Tela de login, "Remember Me" com SharedPreferences, guarda de rotas (redirecionamento para `/login` se não autenticado), troca de senha com medidor de força
5. **Dashboard (Home)** — Cards de KPI (total produtos, estoque baixo, fornecedores, compras ativas), atalhos rápidos, últimas compras, pull-to-refresh
6. **Sistema de relatórios** — Geração de PDF, exportação CSV, cópia para área de transferência, filtros por período, visualização adaptável (tabela no desktop / cards no mobile)

---

### Membro 2 — Produtos e Locais de Estoque

**O que apresentar:**

1. **Módulo de Produtos** — CRUD completo, listagem com busca por consulta geral ou ID, visualização em lista/grid, ordenação (A-Z, Z-A, ID), destaque amarelo nos resultados da pesquisa, KPI de totais
2. **Detalhes do Produto** — Resumo de estoque por localização, movimentações recentes, exibição de código de barras, geração de PDF individual
3. **Cadastro e edição de Produtos** — Formulário com campos de descrição e código de barras
4. **Módulo de Locais de Estoque** — CRUD de locais de armazenamento, busca e ordenação
5. **Detalhes do Estoque** — Produtos armazenados por local com quantidades, movimentações recentes, KPIs (produtos únicos, total de peças), PDF por local
6. **Localizador por Código de Barras** — Consulta global: busca produto pelo código de barras e mostra em quais locais ele está e em qual quantidade
7. **Leitor de Código de Barras** — Componente com câmera integrada usando `mobile_scanner`

---

### Membro 3 — Movimentações e Compras

**O que apresentar:**

1. **Módulo de Movimentações de Estoque** — Visão geral, KPIs (total, entradas, saídas), busca, ordenação
2. **Os 4 tipos de movimentação:**
   - **Venda** — Remove do estoque
   - **Descarte** — Remove do estoque
   - **Transferência** — Move entre locais (com validação de origem ≠ destino)
   - **Genérica** — Entrada/saída configurável pelo tipo de movimentação
3. **Autenticação de dois fatores para gestor** — Operações sensíveis (compra inteligente, movimentações não triviais) exigem senha do gerente via bottom sheet
4. **Cores nos cards** — Verde (entrada), Vermelho (saída), Roxo (transferência)
5. **Módulo de Compras** — CRUD, busca, ordenação, KPIs
6. **Modo Simples vs. Smart Mode:**
   - **Simples:** Apenas registro de compra (faturamento)
   - **Smart:** Compra + entrada automática no estoque (exige autenticação do gestor)
7. **Seletores** — Busca de produto e fornecedor via bottom sheet
8. **Detalhes da Compra** — Informações completas, PDF

---

### Membro 4 — Cadastros Auxiliares e Navegação

**O que apresentar:**

1. **Módulo de Fornecedores** — CRUD com CNPJ e nome, busca por CNPJ ou ID, detalhes com compras relacionadas
2. **Módulo de Funcionários** — CRUD com nome, setor, email e senha, busca por ID/nome/setor/email, detalhes com histórico de movimentações
3. **Módulo de Tipos de Estoque** — CRUD para categorizar locais de armazenamento, verificação de integridade referencial (impede exclusão se houver movimentações vinculadas)
4. **Módulo de Tipos de Movimentação** — CRUD para categorizar movimentações, verificação de integridade referencial
5. **Estrutura de Navegação** — Bottom navigation bar com 5 abas (Home, Produtos, Movimentações, Compras, Perfil), Drawer lateral com acesso a Fornecedores, Estoques, Funcionários, Tipos de Estoque, Tipos de Movimentação e Logout
6. **Tela de Perfil** — Exibição de dados do usuário logado, troca de senha, logout
7. **Splash Screen** — Animação inicial com logotipo, redirecionamento automático baseado no estado de autenticação

---

## Roteiro Sugerido para Apresentação

| Ordem | Membro | Duração | Tema |
|-------|--------|---------|------|
| 1º | **Líder (M1)** | ~5min | Introdução, tecnologias, arquitetura, autenticação, dashboard, relatórios |
| 2º | **Membro 2** | ~4min | Produtos e Locais de Estoque |
| 3º | **Membro 3** | ~4min | Movimentações e Compras |
| 4º | **Membro 4** | ~3min | Cadastros auxiliares e navegação |
| 5º | **Líder (M1)** | ~2min | Encerramento, considerações finais, perguntas |

**Dica:** Cada membro deve abrir o app e mostrar na prática as telas enquanto explica. O líder pode ir alternando os slides de apoio.
