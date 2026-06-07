import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/estoque_view_model.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class DetalhesEstoquePage extends StatefulWidget {
  final int idEstoque;
  const DetalhesEstoquePage({super.key, required this.idEstoque});

  @override
  State<DetalhesEstoquePage> createState() => _DetalhesEstoquePageState();
}

class _DetalhesEstoquePageState extends State<DetalhesEstoquePage> {
  static const Color _primary = Color(0xFF101C31);
  static const Color _accent = Color(0xFF6366F1);
  final _estoqueRepository = EstoqueRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Detalhes do Estoque', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: _primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/estoque'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded, size: 26),
            tooltip: 'Gerar Relatório deste Local',
            onPressed: () {
              context.push('/estoque/relatorio/${widget.idEstoque}', extra: {'title': 'Relatório Local #${widget.idEstoque}'});
            },
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, size: 28),
            onPressed: () async {
              await context.push('/estoque/editar/${widget.idEstoque}');
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<EstoqueViewModel?>(
        future: _estoqueRepository.getEstoqueById(widget.idEstoque),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _primary));
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return _buildErrorState(snapshot.error?.toString() ?? "Local não encontrado");
          }

          final estoque = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            color: _primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(estoque),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildKPIs(),
                        const SizedBox(height: 24),
                        _buildSectionHeader("PRODUTOS NESTE LOCAL", Icons.inventory_2_rounded),
                        _buildProductsList(),
                        const SizedBox(height: 24),
                        _buildSectionHeader("ÚLTIMAS ATIVIDADES", Icons.history_rounded),
                        _buildRecentMovements(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(EstoqueViewModel estoque) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
      decoration: const BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.warehouse_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            estoque.descricao.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.5),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              estoque.descricaoTiposEstoque?.toUpperCase() ?? "TIPO GERAL",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'ID DO LOCAL: #${estoque.idEstoque.toString().padLeft(4, '0')}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIs() {
    return FutureBuilder<List<dynamic>>(
      future: _estoqueRepository.getQuantidadeProdutosNoEstoque(widget.idEstoque),
      builder: (context, snapshot) {
        int totalItens = snapshot.data?.length ?? 0;
        int totalPecas = 0;
        if (snapshot.hasData) {
          for (var item in snapshot.data!) {
            totalPecas += (item['QuantidadeFinal'] as num).toInt();
          }
        }

        return Row(
          children: [
            Expanded(child: _kpiCard("Produtos Únicos", totalItens.toString(), Icons.category_rounded, _accent)),
            const SizedBox(width: 16),
            Expanded(child: _kpiCard("Total de Peças", totalPecas.toString(), Icons.inventory_rounded, const Color(0xFF10B981))),
          ],
        );
      },
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 8))],
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade500, letterSpacing: 0.3)),
        ],
      ),
    );
  }

  Widget _buildProductsList() {
    return FutureBuilder<List<dynamic>>(
      future: _estoqueRepository.getQuantidadeProdutosNoEstoque(widget.idEstoque),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(height: 100, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)));
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty) return _emptyState("Sem produtos em estoque");

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: List.generate(list.length, (index) {
              final item = list[index];
              final idProduto = _readInt(item, ['idProduto', 'IdProduto']);
              return Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    onTap: idProduto == null ? null : () => context.push('/produtos/detalhes/$idProduto'),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.shopping_bag_rounded, color: _primary, size: 20),
                    ),
                    title: Text(item['Descricao'].toString().toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1E293B))),
                    subtitle: Text(item['CodBarras'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF64748B))),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: _primary.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
                          child: Text("${item['QuantidadeFinal'].toInt()}",
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: _primary)),
                        ),
                        if (idProduto != null) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1)),
                        ],
                      ],
                    ),
                  ),
                  if (index < list.length - 1) const Divider(height: 1, indent: 70, endIndent: 20, color: Color(0xFFF1F5F9)),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildRecentMovements() {
    return FutureBuilder<List<dynamic>>(
      future: _estoqueRepository.getMovimentacoesRecentes(widget.idEstoque),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox(height: 100);
        final list = snapshot.data ?? [];
        if (list.isEmpty) return _emptyState("Nenhuma movimentação recente");

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: List.generate(list.length, (index) {
              final mov = list[index];
              final idMovimentacao = _readInt(mov, ['idMovimentacaoEstoque', 'IdMovimentacaoEstoque']);
              bool isEntrada = mov['TipoMovimentacao'].toString().toLowerCase().contains('entrada') ||
                               mov['TipoMovimentacao'].toString().toLowerCase().contains('compra');

              return Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    onTap: idMovimentacao == null ? null : () => context.push('/movimentacoesEstoque/detalhes/$idMovimentacao'),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(isEntrada ? Icons.add_rounded : Icons.remove_rounded,
                                  color: isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444), size: 20),
                    ),
                    title: Text(mov['Produto'].toString().toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF1E293B))),
                    subtitle: Text(DateFormat('dd/MM · HH:mm').format(DateTime.parse(mov['DataHora'])),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8))),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text("${isEntrada ? '+' : '-'} ${mov['Quantidade'].toInt()}",
                                style: TextStyle(fontWeight: FontWeight.w900, color: isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444), fontSize: 15)),
                            Text(mov['TipoMovimentacao'].toString().toUpperCase(),
                                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.3)),
                          ],
                        ),
                        if (idMovimentacao != null) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1)),
                        ],
                      ],
                    ),
                  ),
                  if (index < list.length - 1) const Divider(height: 1, indent: 70, endIndent: 20, color: Color(0xFFF1F5F9)),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _primary.withValues(alpha: 0.5)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF64748B), letterSpacing: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFF1F5F9))),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: Colors.grey.shade400, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => setState(() {}), child: const Text("TENTAR NOVAMENTE")),
          ],
        ),
      ),
    );
  }

  int? _readInt(dynamic item, List<String> keys) {
    if (item is! Map) return null;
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
}
