import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/models/viewModels/produto_movimentacao_recente.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class DetalhesProdutoPage extends StatefulWidget {
  final int idProduto;
  const DetalhesProdutoPage({super.key, required this.idProduto});

  @override
  State<DetalhesProdutoPage> createState() => _DetalhesProdutoPageState();
}

class _DetalhesProdutoPageState extends State<DetalhesProdutoPage> {
  final repository = ProdutoRepository();
  final estoqueRepository = EstoqueRepository();
  final Color accentColor = const Color(0xFF101C31);
  final Color primaryColor = const Color(0xFF0F172A);
  final Color lightBlue = const Color(0xFFE6F0FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text(
          "Detalhes do Produto",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: accentColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/produtos'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, size: 28),
            onPressed: () async {
              await context.push("/produtos/editar/${widget.idProduto}");
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<Produto?>(
        future: repository.getProdutoById(widget.idProduto),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF101C31)),
            );
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _buildErrorState("Erro ao carregar produto.");
          }

          final produto = snapshot.data!;

          return Stack(
            children: [
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    _buildProductBadge(produto),
                    const SizedBox(height: 24),
                    _buildSectionHeader("RESUMO DE ESTOQUE"),
                    _buildRealStockSummary(produto.codBarras),
                    const SizedBox(height: 24),
                    _buildSectionHeader("MOVIMENTAÇÕES RECENTES"),
                    _buildHistorySection(widget.idProduto),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRealStockSummary(String codBarras) {
    return FutureBuilder<List<dynamic>>(
      future: estoqueRepository.getQuantidadeProdutoEmTodosEstoques(codBarras),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        double total = 0;
        if (snapshot.hasData) {
          for (var item in snapshot.data!) {
            total += (item['quantidadeFinal'] ?? 0).toDouble();
          }
        }

        final locais = snapshot.data ?? [];

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    "Saldo Total",
                    total.toStringAsFixed(0),
                    Icons.inventory_2_rounded,
                    accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    "Locais",
                    locais.length.toString(),
                    Icons.location_on_rounded,
                    accentColor.withOpacity(0.6),
                  ),
                ),
              ],
            ),
            if (locais.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildStockLocationsList(locais),
            ],
          ],
        );
      },
    );
  }

  Widget _buildStockLocationsList(List<dynamic> locais) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: List.generate(locais.length, (index) {
          final item = locais[index] as Map<String, dynamic>;
          final idEstoque = _readInt(item, ['idEstoque', 'IdEstoque']);
          final estoqueNome = (item['EstoqueNome'] ?? item['estoqueNome'] ?? 'Estoque').toString();
          final quantidade = _readNum(item, ['QuantidadeFinal', 'quantidadeFinal']);

          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                leading: CircleAvatar(
                  backgroundColor: lightBlue,
                  child: Icon(Icons.warehouse_rounded, color: accentColor, size: 18),
                ),
                title: Text(
                  estoqueNome.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: const Text(
                  'Abrir local de estoque',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${quantidade.toInt()} un',
                      style: TextStyle(fontWeight: FontWeight.w900, color: accentColor),
                    ),
                    if (idEstoque != null) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1)),
                    ],
                  ],
                ),
                onTap: idEstoque == null
                    ? null
                    : () => context.push('/estoque/detalhes/$idEstoque'),
              ),
              if (index < locais.length - 1) Divider(height: 1, color: Colors.grey.shade100),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildProductBadge(Produto produto) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: lightBlue,
            radius: 30,
            child: Icon(
              Icons.shopping_bag_rounded,
              color: accentColor,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            produto.descricao,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: primaryColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "ID: ${produto.idProduto} • CÓD: ${produto.codBarras}",
              style: TextStyle(
                color: accentColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(int idProduto) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: FutureBuilder<List<ProdutoMovimentacaoRecente>>(
        future: repository.getMovimentacoesRecentes(idProduto),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final produtoMovimentacao = snapshot.data ?? [];

          if (produtoMovimentacao.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: Text("Sem movimentações")),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: produtoMovimentacao.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: Colors.grey.shade100),
            itemBuilder: (context, index) =>
                _buildTimelineItem(produtoMovimentacao[index]),
          );
        },
      ),
    );
  }

  Widget _buildTimelineItem(ProdutoMovimentacaoRecente mov) {
    bool isEntrada = mov.tipoMovimentacao.toLowerCase().contains("entrada") || mov.tipoMovimentacao.toLowerCase().contains("compra");
    Color color = isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return ListTile(
      onTap: () => context.push('/movimentacoesEstoque/detalhes/${mov.idMovimentacaoEstoque}'),
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        radius: 20,
        child: Icon(
          isEntrada ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          color: color,
          size: 18,
        ),
      ),
      title: Text(
        mov.estoqueNome,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Text(
        DateFormat('dd/MM HH:mm').format(mov.dataHora),
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${isEntrada ? '+' : '-'} ${mov.quantidade}",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: color,
                ),
              ),
              Text(mov.tipoMovimentacao, style: const TextStyle(fontSize: 9, color: Colors.grey)),
            ],
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1)),
        ],
      ),
    );
  }

  int? _readInt(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  num _readNum(Map<String, dynamic> item, List<String> keys) {
    for (final key in keys) {
      final value = item[key];
      if (value is num) return value;
      if (value is String) {
        final parsed = num.tryParse(value);
        if (parsed != null) return parsed;
      }
    }
    return 0;
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 50, color: Colors.red),
          const SizedBox(height: 10),
          Text(msg),
        ],
      ),
    );
  }
}
