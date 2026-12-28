import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/pages/movimentacoesEstoque_page/criar_movimentacao_page.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/data/repositories/movimentacao_estoque_repository.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';

final refreshNotifier = ValueNotifier<int>(0);

class MainWrapper extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainWrapper({super.key, required this.navigationShell});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  @override
  Widget build(BuildContext context) {
    final titles = [
      'Dashboard',
      'Produtos',
      'Movimentação Estoque',
      'Compras',
      'Perfil',
      'Fornecedores',
      'Categorias',
    ];
    bool isDesktop = MediaQuery.of(context).size.width > 600;

    return ValueListenableBuilder(
      valueListenable: refreshNotifier,
      builder: (context, refreshValue, _) {
        return Scaffold(
          appBar: AppBar(
            leading: Semantics(
              identifier: 'menu-abrir',
              child: const DrawerButton(),
            ),
            title: Text(titles[widget.navigationShell.currentIndex]),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          body: KeyedSubtree(
            key: ValueKey(refreshValue),
            child: widget.navigationShell,
          ),
          drawer: Drawer(
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDF99F),
                    borderRadius: BorderRadius.only(
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        "assets/logo.png",
                        width: 140,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "ESTOQUE MASTER",
                        style: TextStyle(
                          color: Color(0xFF101C31),
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      _buildDrawerItem(
                        Icons.dashboard_rounded,
                        "Início",
                        () => _irPara(context, 0),
                      ),
                      _buildDrawerItem(
                        Icons.inventory_2_rounded,
                        "Produtos",
                        () => _irPara(context, 1),
                        identifier: 'menu-produtos',
                      ),
                      _buildDrawerItem(
                        Icons.swap_horiz_rounded,
                        "Movimentações",
                        () => _irPara(context, 2),
                      ),
                      _buildDrawerItem(
                        Icons.shopping_cart_rounded,
                        "Compras",
                        () => _irPara(context, 3),
                      ),
                      _buildDrawerItem(
                        Icons.person_rounded,
                        "Perfil",
                        () => _irPara(context, 4),
                      ),
                      _buildSectionHeader("CADASTROS"),
                      _buildDrawerItem(
                        Icons.business_rounded,
                        "Fornecedores",
                        () async {
                          Navigator.pop(context);
                          await context.push('/fornecedores');
                          refreshNotifier.value++;
                        },
                      ),
                      _buildDrawerItem(
                        Icons.folder_rounded,
                        "Estoques",
                        () async {
                          Navigator.pop(context);
                          await context.push('/estoque');
                          refreshNotifier.value++;
                        },
                      ),
                      _buildDrawerItem(
                        Icons.badge_rounded,
                        "Funcionários",
                        () async {
                          Navigator.pop(context);
                          await context.push('/funcionarios');
                          refreshNotifier.value++;
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildSectionHeader("CONFIGURAÇÕES DE ESTOQUE"),
                      _buildDrawerItem(
                        Icons.warehouse_rounded,
                        "Tipos de Estoque",
                        () async {
                          Navigator.pop(context);
                          await context.push('/tiposEstoque');
                          refreshNotifier.value++;
                        },
                      ),
                      _buildDrawerItem(
                        Icons.swap_calls_rounded,
                        "Tipos de Movimentação",
                        () async {
                          Navigator.pop(context);
                          await context.push('/tiposMovimentacaoEstoque');
                          refreshNotifier.value++;
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(indent: 24, endIndent: 24),
                _buildDrawerItem(Icons.logout_rounded, "Sair", () async {
                  await AuthRepository().logout();
                  if (context.mounted) context.go('/');
                }, isDestructive: true),
                const SizedBox(height: 20),
              ],
            ),
          ),
          floatingActionButton: _gettingFloatingActionButton(
            widget.navigationShell.currentIndex,
            context,
          ),
          bottomNavigationBar:
              isDesktop || widget.navigationShell.currentIndex > 4
              ? null
              : NavigationBar(
                  backgroundColor: Colors.white,
                  indicatorColor: const Color(0xFF101C31).withOpacity(0.12),
                  selectedIndex: widget.navigationShell.currentIndex,
                  onDestinationSelected: (index) =>
                      widget.navigationShell.goBranch(index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(
                        Icons.dashboard_rounded,
                        color: Color(0xFF101C31),
                      ),
                      label: 'Resumo',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(
                        Icons.inventory_2_rounded,
                        color: Color(0xFF101C31),
                      ),
                      label: 'Produtos',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.swap_horiz_rounded),
                      selectedIcon: Icon(
                        Icons.swap_horiz_rounded,
                        color: Color(0xFF101C31),
                      ),
                      label: 'Trocas',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.shopping_cart_outlined),
                      selectedIcon: Icon(
                        Icons.shopping_cart_rounded,
                        color: Color(0xFF101C31),
                      ),
                      label: 'Compras',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(
                        Icons.person_rounded,
                        color: Color(0xFF101C31),
                      ),
                      label: 'Perfil',
                    ),
                  ],
                ),
        );
      },
    );
  }

  /// Fecha o menu lateral e abre uma das telas principais.
  void _irPara(BuildContext context, int indice) {
    Navigator.pop(context);
    widget.navigationShell.goBranch(indice);
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
    String? identifier,
  }) {
    final item = ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : Colors.grey.shade700,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : const Color(0xFF1E1E2D),
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    );
    if (identifier == null) return item;
    return Semantics(identifier: identifier, child: item);
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget? _gettingFloatingActionButton(int currentIndex, BuildContext context) {
    switch (currentIndex) {
      case 1: // PRODUTOS
        return SpeedDial(
          icon: Icons.add_rounded,
          activeIcon: Icons.close_rounded,
          backgroundColor: const Color(0xFF101C31),
          foregroundColor: Colors.white,
          overlayColor: Colors.black,
          overlayOpacity: 0.5,
          spacing: 12,
          spaceBetweenChildren: 12,
          children: [
            SpeedDialChild(
              child: const Icon(Icons.add_box_rounded),
              backgroundColor: const Color(0xFF101C31),
              foregroundColor: Colors.white,
              label: 'Novo Produto',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/produtos/cadastrarProduto");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.picture_as_pdf_rounded),
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              label: 'Gerar Relatório',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () {
                _gerarRelatorioProdutos(context);
              },
            ),
          ],
        );

      case 2: // MOVIMENTAÇÕES (TROCAS)
        return SpeedDial(
          icon: Icons.swap_horiz_rounded,
          activeIcon: Icons.close_rounded,
          backgroundColor: const Color(0xFF101C31),
          foregroundColor: Colors.white,
          overlayColor: Colors.black,
          overlayOpacity: 0.5,
          spacing: 12,
          spaceBetweenChildren: 12,
          children: [
            SpeedDialChild(
              child: const Icon(Icons.add_task_rounded),
              backgroundColor: const Color(0xFF101C31),
              foregroundColor: Colors.white,
              label: 'Nova Movimentação',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/movimentacoesEstoque/nova");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.warehouse_rounded),
              backgroundColor: Colors.blue.shade800,
              foregroundColor: Colors.white,
              label: 'Estoques',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/estoque");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.category_rounded),
              backgroundColor: Colors.indigo.shade700,
              foregroundColor: Colors.white,
              label: 'Tipos de Estoque',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/tiposEstoque");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.settings_suggest_rounded),
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
              label: 'Tipos de Movimento',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/tiposMovimentacaoEstoque");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.analytics_rounded),
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              label: 'Gerar Relatorio',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () {
                _abrirRelatorioMovimentacoes(context);
              },
            ),
          ],
        );

      case 3: // COMPRAS
        return SpeedDial(
          icon: Icons.shopping_cart_rounded,
          activeIcon: Icons.close_rounded,
          backgroundColor: const Color(0xFF101C31),
          foregroundColor: Colors.white,
          overlayColor: Colors.black,
          overlayOpacity: 0.5,
          spacing: 12,
          spaceBetweenChildren: 12,
          children: [
            SpeedDialChild(
              child: const Icon(Icons.add_shopping_cart_rounded),
              backgroundColor: const Color(0xFF101C31),
              foregroundColor: Colors.white,
              label: 'Nova Compra',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/compra/novaCompra");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.person_add_alt_1_rounded),
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              label: 'Novo Fornecedor',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/fornecedores/novo");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.store_rounded),
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              label: 'Lista de Fornecedores',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () async {
                await context.push("/fornecedores");
                refreshNotifier.value++;
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.analytics_rounded),
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              label: 'Gerar Relatório',
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              onTap: () {
                _abrirRelatorioCompras(context);
              },
            ),
          ],
        );
    }
    return null;
  }

  Future<void> _abrirRelatorioCompras(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );

    try {
      final list = await CompraRepository().getCompras();

      if (context.mounted) {
        Navigator.pop(context);
        await context.push(
          '/compras/relatorio',
          extra: {
            'title': 'Relatório de Compras',
            'items': list.map((compra) => compra.toJson()).toList(),
          },
        );
        refreshNotifier.value++;
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar relatório de compras: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _abrirRelatorioMovimentacoes(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );

    try {
      final list = await MovimentacaoEstoqueRepository().getAllMovimentacoes();

      if (context.mounted) {
        Navigator.pop(context);
        await context.push(
          '/movimentacoesEstoque/relatorio',
          extra: {
            'title': 'Relatorio de Movimentacoes',
            'items': list.map((movimentacao) => movimentacao.toJson()).toList(),
          },
        );
        refreshNotifier.value++;
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao carregar relatorio de movimentacoes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _gerarRelatorioProdutos(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );

    try {
      final repository = ProdutoRepository();
      final list = await repository.getProdutos();

      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading
      }

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'RELATORIO DE PRODUTOS',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#101C31'),
                      ),
                    ),
                    pw.Text(
                      'GOLDEN HORSE STOCK',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#C5A46D'),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['ID', 'Descricao', 'Codigo de Barras'],
                data: list.map((p) => [
                  '#${(p.idProduto ?? 0).toString().padLeft(4, '0')}',
                  p.descricao,
                  p.codBarras,
                ]).toList(),
                border: pw.TableBorder.all(color: PdfColors.grey300),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFF101C31),
                ),
                cellAlignment: pw.Alignment.centerLeft,
                cellStyle: const pw.TextStyle(fontSize: 10),
              ),
            ];
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'relatorio_produtos.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao gerar relatório: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
