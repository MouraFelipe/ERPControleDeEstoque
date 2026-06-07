import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:flutter_application_1/navigation/main_wrapper.dart';
import 'package:flutter_application_1/pages/auth/alterar_senha.dart';
import 'package:flutter_application_1/pages/auth/login_page.dart';
import 'package:flutter_application_1/pages/compras_page/compra_detalhe_page.dart';
import 'package:flutter_application_1/pages/compras_page/compras_page.dart';
import 'package:flutter_application_1/pages/compras_page/criar_compra_page.dart';
import 'package:flutter_application_1/pages/compras_page/editar_compra_page.dart';
import 'package:flutter_application_1/pages/fornecedores_page/editar_fornecedor_page.dart';
import 'package:flutter_application_1/pages/fornecedores_page/detalhes_fornecedor_page.dart';
import 'package:flutter_application_1/pages/fornecedores_page/fornecedores_page.dart';
import 'package:flutter_application_1/pages/fornecedores_page/criar_fornecedor_page.dart';
import 'package:flutter_application_1/pages/funcionarios_page/criar_funcionario_page.dart';
import 'package:flutter_application_1/pages/funcionarios_page/editar_funcionario_page.dart';
import 'package:flutter_application_1/pages/funcionarios_page/funcionario_detalhes.dart';
import 'package:flutter_application_1/pages/home_page/home_page.dart';
import 'package:flutter_application_1/pages/estoque_page/consulta_produto_estoque_page.dart';
import 'package:flutter_application_1/pages/estoque_page/criar_estoque_page.dart';
import 'package:flutter_application_1/pages/estoque_page/editar_estoque_page.dart';
import 'package:flutter_application_1/pages/estoque_page/estoque_detalhes.dart';
import 'package:flutter_application_1/pages/estoque_page/estoque_page.dart';
import 'package:flutter_application_1/pages/reports/report_page.dart';
import 'package:flutter_application_1/pages/movimentacoesEstoque_page/detalhes_movimentacao_page.dart';
import 'package:flutter_application_1/pages/movimentacoesEstoque_page/criar_movimentacao_page.dart';
import 'package:flutter_application_1/pages/movimentacoesEstoque_page/movimentacoes_estoque_page.dart';
import 'package:flutter_application_1/pages/perfil_page/perfil_page.dart';
import 'package:flutter_application_1/pages/produtos_page/criar_produto_page.dart';
import 'package:flutter_application_1/pages/produtos_page/editar_produto_page.dart';
import 'package:flutter_application_1/pages/produtos_page/produtos_page.dart';
import 'package:flutter_application_1/pages/produtos_page/detalhes_produto_page.dart';
import 'package:flutter_application_1/pages/funcionarios_page/funcionarios_page.dart';
import 'package:flutter_application_1/pages/splash_page/splash_page.dart';
import 'package:flutter_application_1/pages/tiposEstoque/editar_tipo_estoque.dart';
import 'package:flutter_application_1/pages/tiposEstoque/detalhes_tipo_estoque.dart';
import 'package:flutter_application_1/pages/tiposEstoque/tipos_estoque.dart';
import 'package:flutter_application_1/pages/tiposEstoque/criar_tipo_estoque.dart';
import 'package:flutter_application_1/pages/tiposMovimentacaoEstoque_page/editar_tipo_movimentacao.dart';
import 'package:flutter_application_1/pages/tiposMovimentacaoEstoque_page/detalhes_tipo_movimentacao.dart';
import 'package:flutter_application_1/pages/tiposMovimentacaoEstoque_page/tipos_movimentacao_estoque.dart';
import 'package:flutter_application_1/pages/tiposMovimentacaoEstoque_page/criar_tipo_movimentacao.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final bool loggedIn = await AuthRepository.checkAuth();
    final bool isSplash = state.matchedLocation == '/splash';
    final bool isLoggingIn = state.matchedLocation == '/login';

    if (isSplash) return null;

    if (!loggedIn && !isLoggingIn) {
      return '/login';
    }
    if (loggedIn && isLoggingIn) {
      return '/home';
    }
    return null;
  },
  navigatorKey: _rootNavigatorKey,
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/', redirect: (_, __) => '/splash'),

    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainWrapper(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/produtos',
              builder: (context, state) => const ProdutosPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/movimentacoesEstoque',
              builder: (context, state) => const MovimentacaoEstoquePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/compras',
              builder: (context, state) => const ComprasPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/perfil',
              builder: (context, state) => const PerfilPage(),
            ),
          ],
        ),
      ],
    ),

    GoRoute(
      path: '/auth/alterarSenha',
      builder: (context, state) => const AlterarSenhaPage(),
    ),

    GoRoute(
      path: '/produtos/detalhes/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return DetalhesProdutoPage(idProduto: id);
      },
    ),

    GoRoute(
      path: '/produtos/editar/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EditarProdutoPage(idProduto: id);
      },
    ),

    GoRoute(
      path: '/produtos/cadastrarProduto',
      builder: (context, state) => const CriarNovoProduto(),
    ),
    GoRoute(
      path: '/compra/novaCompra',
      builder: (context, state) => const CriarCompraPage(),
    ),
    GoRoute(
      path: '/compras/detalhes/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return DetalhesCompraPage(idCompra: id);
      },
    ),
    GoRoute(
      path: '/compras/editar/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EditarCompraPage(idCompra: id);
      },
    ),
    GoRoute(
      path: '/compras/relatorio',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ReportPage(title: extra?['title'] ?? 'Relatório Compras', items: extra?['items'] as List<dynamic>?);
      },
    ),
    GoRoute(
      path: '/fornecedores',
      builder: (context, state) => const FornecedoresPage(),
    ),

    GoRoute(
      path: '/fornecedores/novo',
      builder: (context, state) => const CriarFornecedorPage(),
    ),
    GoRoute(
      path: '/fornecedores/editar/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EditarFornecedorPage(idFornecedor: id);
      },
    ),
    GoRoute(
      path: '/fornecedores/detalhes/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return DetalhesFornecedorPage(idFornecedor: id);
      },
    ),

    GoRoute(
      path: '/funcionarios',
      builder: (context, state) => const FuncionariosPage(),
    ),

    GoRoute(
      path: '/funcionarios/novo',
      builder: (context, state) => const CriarFuncionarioPage(),
    ),

    GoRoute(
      path: '/funcionario/editar/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EditarFuncionarioPage(idFuncionario: id);
      },
    ),
    GoRoute(
      path: '/funcionarios/detalhes/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return DetalhesFuncionarioPage(idFuncionario: id);
      },
    ),
    GoRoute(
      path: '/tiposMovimentacaoEstoque',
      builder: (context, state) => const TiposMovimentacaoEstoque(),
    ),
    GoRoute(
      path: '/tiposMovimentacaoEstoque/detalhes/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return DetalhesTipoMovimentacaoPage(idTipo: id);
      },
    ),
    GoRoute(
      path: '/tiposMovimentacaoEstoque/editar/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EditarTipoMovimentacaoPage(idTipo: id);
      },
    ),
    GoRoute(
      path: '/tiposMovimentacaoEstoque/criar',
      builder: (context, state) => const CriarTipoMovimentacaoPage(),
    ),
    GoRoute(
      path: '/tiposEstoque',
      builder: (context, state) => const TiposEstoque(),
    ),

    GoRoute(
      path: '/tiposEstoque/criar',
      builder: (context, state) => const CriarTipoEstoquePage(),
    ),
    GoRoute(
      path: '/tiposEstoque/editar/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return EditarTipoEstoquePage(idTipoEstoque: id);
      },
    ),
    GoRoute(
      path: '/tiposEstoque/detalhes/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return DetalhesTipoEstoquePage(idTipoEstoque: id);
      },
    ),
    GoRoute(
      path: '/estoque',
      builder: (context, state) => const EstoquePage(),
    ),
    GoRoute(
      path: '/estoque/criar',
      builder: (context, state) => const CriarEstoquePage(),
    ),
    GoRoute(
      path: '/estoque/editar/:idEstoque',
      builder: (context, state) {
        final idEstoque = int.parse(state.pathParameters['idEstoque']!);
        return EditarEstoquePage(idEstoque: idEstoque);
      },
    ),
    GoRoute(
      path: '/estoque/detalhes/:idEstoque',
      builder: (context, state) {
        final idEstoque = int.parse(state.pathParameters['idEstoque']!);
        return DetalhesEstoquePage(idEstoque: idEstoque);
      },
    ),
    GoRoute(
      path: '/estoque/relatorio',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ReportPage(title: extra?['title'] ?? 'Relatório Estoques', items: extra?['items'] as List<dynamic>?);
      },
    ),
    GoRoute(
      path: '/estoque/relatorio/:idEstoque',
      builder: (context, state) {
        final idEstoque = int.parse(state.pathParameters['idEstoque']!);
        final extra = state.extra as Map<String, dynamic>?;
        return ReportPage(title: extra?['title'] ?? 'Relatório Estoque', idEstoque: idEstoque);
      },
    ),
    GoRoute(
      path: '/estoque/localizarProduto',
      builder: (context, state) => const ConsultaProdutoEstoquePage(),
    ),
    GoRoute(
      path: '/movimentacoesEstoque/detalhes/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        return DetalhesMovimentacaoPage(idMovimentacao: id);
      },
    ),
    GoRoute(
      path: '/movimentacoesEstoque/relatorio',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ReportPage(
          title: extra?['title'] ?? 'Relatorio de Movimentacoes',
          items: extra?['items'] as List<dynamic>?,
        );
      },
    ),
    GoRoute(
      path: '/movimentacoesEstoque/nova',
      builder: (context, state) => const CriarMovimentacaoPage(),
    ),
  ],
);
