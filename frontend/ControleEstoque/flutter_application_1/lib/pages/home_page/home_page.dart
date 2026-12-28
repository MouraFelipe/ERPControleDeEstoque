import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/data/repositories/fornecedor_repository.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/summary_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color primaryColor = const Color(0xFF101C31);
  final Color secondaryColor = const Color(0xFF0F172A);

  bool _isLoading = true;
  int _totalProdutos = 0;
  int _estoqueBaixo = 0;
  int _totalFornecedores = 0;
  List<CompraViewModel> _comprasRecentes = [];

  @override
  void initState() {
    super.initState();
    _carregarDadosDashboard();
  }

  Future<void> _carregarDadosDashboard() async {
    setState(() => _isLoading = true);
    try {
      final resultados = await Future.wait([
        ProdutoRepository().getProdutos(),
        FornecedorRepository().getAllFornecedores(),
        CompraRepository().getCompras(),
      ]);

      final produtos = resultados[0] as List<Produto>;
      final fornecedores = resultados[1] as List<dynamic>;
      final compras = resultados[2] as List<CompraViewModel>;

      if (mounted) {
        setState(() {
          _totalProdutos = produtos.length;
          _totalFornecedores = fornecedores.length;
          _comprasRecentes = compras.take(4).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF101C31)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: _carregarDadosDashboard,
        color: primaryColor,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildAppBar(),
            _buildSummaryGrid(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildQuickActions(),
                    const SizedBox(height: 20),
                    _buildRecentActivities(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 183,
      pinned: true,
      backgroundColor: primaryColor,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 20, bottom: 10),
        title: const Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Olá, Administrador",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "Gerenciamento de Estoque Pro",
              style: TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryColor, const Color(0xFF0044BB)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: CircleAvatar(
                  radius: 80,
                  backgroundColor: Colors.white.withOpacity(0.05),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.of(context).size.width <= 700 ? 2 : 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent:
              170, // Altura ampliada e super segura contra overflows!
        ),
        delegate: SliverChildListDelegate([
          SummaryCard(
            title: "Produtos",
            value: _totalProdutos.toString(),
            icon: Icons.inventory_2_rounded,
            iconColor: primaryColor,
          ),
          SummaryCard(
            title: "Estoque Baixo",
            value: _estoqueBaixo.toString(),
            icon: Icons.warning_amber_rounded,
            iconColor: Colors.orange,
          ),
          SummaryCard(
            title: "Fornecedores",
            value: _totalFornecedores.toString(),
            icon: Icons.store_rounded,
            iconColor: Colors.teal,
          ),
          SummaryCard(
            title: "Compras Ativas",
            value: _comprasRecentes.length.toString(),
            icon: Icons.shopping_cart_rounded,
            iconColor: Colors.purple,
          ),
        ]),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "ACESSO RÁPIDO",
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: MediaQuery.of(context).size.width <= 700 ? 3 : 4,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.95,
          children: [
            _quickActionButton(Icons.add_box_rounded, "Novo Produto", () async {
              await context.push('/produtos/cadastrarProduto');
              _carregarDadosDashboard();
            }, identifier: 'inicio-novo-produto'),
            _quickActionButton(
              Icons.local_shipping_rounded,
              "Nova Compra",
              () async {
                await context.push('/compra/novaCompra');
                _carregarDadosDashboard();
              },
            ),
            _quickActionButton(
              Icons.swap_horiz_rounded,
              "Nova Movimentação",
              () async {
                await context.push('/movimentacoesEstoque/nova');
                _carregarDadosDashboard();
              },
            ),
            _quickActionButton(
              Icons.qr_code_scanner_rounded,
              "Localizar Produto",
              () async {
                await context.push('/estoque/localizarProduto');
                _carregarDadosDashboard();
              },
            ),
            _quickActionButton(Icons.warehouse_rounded, "Estoques", () async {
              await context.push('/estoque');
              _carregarDadosDashboard();
            }),
            _quickActionButton(Icons.badge_rounded, "Funcionários", () async {
              await context.push('/funcionarios');
              _carregarDadosDashboard();
            }),
            _quickActionButton(
              Icons.settings_suggest_rounded,
              "Tipos Movimento",
              () async {
                await context.push('/tiposMovimentacaoEstoque');
                _carregarDadosDashboard();
              },
            ),
            _quickActionButton(
              Icons.category_rounded,
              "Novo Tipo Estoque",
              () async {
                await context.push('/tiposEstoque/criar');
                _carregarDadosDashboard();
              },
            ),
            _quickActionButton(
              Icons.person_add_rounded,
              "Novo Fornecedor",
              () async {
                await context.push('/fornecedores/novo');
                _carregarDadosDashboard();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickActionButton(
    IconData icon,
    String label,
    VoidCallback onTap, {
    String? identifier,
  }) {
    final botao = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: primaryColor, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );

    if (identifier == null) return botao;
    return Semantics(identifier: identifier, child: botao);
  }

  Widget _buildRecentActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "COMPRAS RECENTES",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Colors.blueGrey,
              ),
            ),
            TextButton(
              onPressed: () => context.push('/compras'),
              child: Text(
                "VER TUDO",
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_comprasRecentes.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40.0),
              child: Text("Nenhuma atividade registrada."),
            ),
          )
        else
          ..._comprasRecentes
              .map((compra) => _buildActivityItem(compra))
              .toList(),
      ],
    );
  }

  Widget _buildActivityItem(CompraViewModel compra) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  compra.produtoDescricao ?? "Produto",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  compra.fornecedorNome ?? "Fornecedor",
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "+${compra.quantidade}",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const Text(
                "unidades",
                style: TextStyle(color: Colors.grey, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
