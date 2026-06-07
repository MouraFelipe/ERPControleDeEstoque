import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/widgets/error_state.dart';
import 'package:flutter_application_1/widgets/barcode_scanner_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

enum _SortOption { dataDesc, dataAsc, qtyDesc, qtyAsc, idDesc, idAsc }
enum _CompraMenuAction { gerarRelatorio }

class ComprasPage extends StatefulWidget {
  const ComprasPage({super.key});

  @override
  State<ComprasPage> createState() => _ComprasPageState();
}

class _ComprasPageState extends State<ComprasPage> {
  final repository = CompraRepository();
  final TextEditingController _searchController = TextEditingController();

  // 'tudo' → POST /api/Compras/tudo | 'id da compra' → getCompraById
  String _searchType = "tudo";
  String _searchQuery = "";
  _SortOption _sortOption = _SortOption.dataDesc;

  static const Color _primary = Color(0xFF101C31);
  static const Color _accent = Color(0xFF10B981);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _escanearCodigoDeBarras() async {
    try {
      final String? res = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (context) => const BarcodeScannerWidget()),
      );

      if (res != null && mounted) {
        setState(() {
          _searchType = 'tudo';
          _searchQuery = res;
          _searchController.text = res;
        });
      }
    } catch (e) {
      debugPrint("Erro ao escanear: $e");
    }
  }

  List<CompraViewModel> _sorted(List<CompraViewModel> list) {
    final copy = List<CompraViewModel>.from(list);
    copy.sort((a, b) {
      switch (_sortOption) {
        case _SortOption.dataDesc:
          return b.data.compareTo(a.data);
        case _SortOption.dataAsc:
          return a.data.compareTo(b.data);
        case _SortOption.qtyDesc:
          return b.quantidade.compareTo(a.quantidade);
        case _SortOption.qtyAsc:
          return a.quantidade.compareTo(b.quantidade);
        case _SortOption.idDesc:
          return b.idCompra.compareTo(a.idCompra);
        case _SortOption.idAsc:
          return a.idCompra.compareTo(b.idCompra);
      }
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchField(),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<List<CompraViewModel>>(
              // Toda filtragem delegada ao repository:
              // - query vazia          → getCompras() (todos)
              // - tipo 'id da compra'  → consultarPorFiltroTudo → getCompraById
              // - qualquer outra       → consultarPorFiltroTudo → POST /api/Compras/tudo
              future: _searchQuery.isNotEmpty
                  ? repository.consultarPorFiltroTudo(_searchQuery, _searchType)
                  : repository.getCompras(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildSkeleton();
                }
                if (snapshot.hasError) {
                  return ErrorState(
                    error: snapshot.error,
                    onRetry: () => setState(() {}),
                  );
                }

                final all = snapshot.data ?? [];
                final compras = _sorted(all);

                return RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  color: _primary,
                  child: ListView(
                    children: [
                      _buildKPIs(all, compras),
                      const SizedBox(height: 20),
                      _buildListHeader(compras),
                      const SizedBox(height: 12),
                      if (compras.isEmpty)
                        _buildEmptyState()
                      else
                        ...compras.map((c) => _buildCompraCard(c)),
                      const SizedBox(height: 80),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── KPIs reais ────────────────────────────────────────────────────────────

  Widget _buildKPIs(List<CompraViewModel> all, List<CompraViewModel> filtered) {
    final totalUnidades = all.fold(0, (sum, c) => sum + c.quantidade);
    final fornecedoresUnicos = all.map((c) => c.idFornecedor).toSet().length;
    final maisRecente = all.isNotEmpty
        ? all.reduce((a, b) => a.data.isAfter(b.data) ? a : b).data
        : null;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _kpiCard(
            'Total Compras',
            all.length.toString(),
            Icons.shopping_cart_rounded,
            _primary,
            subtitle: filtered.length < all.length
                ? '${filtered.length} exibindo'
                : null,
          ),
          _kpiCard(
            'Unidades',
            totalUnidades.toString(),
            Icons.inventory_2_rounded,
            _accent,
            subtitle: 'adquiridas',
          ),
          _kpiCard(
            'Fornecedores',
            fornecedoresUnicos.toString(),
            Icons.business_rounded,
            const Color(0xFF6366F1),
            subtitle: 'distintos',
          ),
          if (maisRecente != null)
            _kpiCard(
              'Mais Recente',
              DateFormat('dd/MM').format(maisRecente),
              Icons.event_rounded,
              const Color(0xFFF59E0B),
              subtitle: DateFormat('yyyy').format(maisRecente),
            ),
        ],
      ),
    );
  }

  Widget _kpiCard(
    String label,
    String value,
    IconData icon,
    Color color, {
    String? subtitle,
  }) {
    return Container(
      width: 145,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: color.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  // ── Header com ordenação ───────────────────────────────────────────────────

  Widget _buildListHeader(List<CompraViewModel> compras) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: _primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'COMPRAS (${compras.length})',
          style: const TextStyle(
            color: _primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const Spacer(),
        PopupMenuButton<_SortOption>(
          tooltip: 'Ordenar',
          icon: Icon(Icons.swap_vert_rounded, color: _primary, size: 20),
          onSelected: (v) => setState(() => _sortOption = v),
          itemBuilder: (_) => [
            _sortMenuItem(_SortOption.dataDesc, 'Mais Recente', Icons.calendar_today_rounded),
            _sortMenuItem(_SortOption.dataAsc, 'Mais Antiga', Icons.calendar_today_rounded),
            _sortMenuItem(_SortOption.qtyDesc, 'Maior Qtd.', Icons.arrow_downward_rounded),
            _sortMenuItem(_SortOption.qtyAsc, 'Menor Qtd.', Icons.arrow_upward_rounded),
            _sortMenuItem(_SortOption.idDesc, 'ID Decrescente', Icons.tag_rounded),
            _sortMenuItem(_SortOption.idAsc, 'ID Crescente', Icons.tag_rounded),
          ],
        ),
        
      ],
    );
  }

  PopupMenuItem<_SortOption> _sortMenuItem(_SortOption value, String label, IconData icon) {
    final isSelected = _sortOption == value;
    return PopupMenuItem<_SortOption>(
      value: value,
      child: Row(
        children: [
          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
            size: 18,
            color: isSelected ? _primary : Colors.grey.shade400,
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 15, color: isSelected ? _primary : Colors.grey.shade500),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }

  // ── Busca ─────────────────────────────────────────────────────────────────

  Widget _buildSearchField() {
    return TextFormField(
      controller: _searchController,
      keyboardType: _searchType == 'id da compra' ? TextInputType.number : TextInputType.text,
      onChanged: (v) => setState(() => _searchQuery = v),
      decoration: InputDecoration(
        hintText: _searchType == 'id da compra' ? 'Digite o ID da compra...' : 'Buscar por produto, fornecedor...',
        labelText: 'Pesquisar Compra',
        prefixIcon: const Icon(Icons.search, color: _primary),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.qr_code_scanner_rounded, color: _primary),
              tooltip: 'Escanear código de barras',
              onPressed: _escanearCodigoDeBarras,
            ),
            if (_searchQuery.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list_rounded, color: _primary),
              tooltip: 'Filtrar por',
              onSelected: (v) {
                setState(() {
                  _searchType = v;
                  // Limpa busca se trocar para ID e texto atual não for número
                  if (v == 'id da compra' && int.tryParse(_searchQuery) == null) {
                    _searchQuery = '';
                    _searchController.clear();
                  }
                });
              },
              itemBuilder: (_) => [
                _filterMenuItem('tudo', 'Busca Geral', Icons.search_rounded),
                _filterMenuItem('id da compra', 'Por ID da Compra', Icons.tag_rounded),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primary, width: 2),
        ),
      ),
    );
  }

  PopupMenuItem<String> _filterMenuItem(String value, String label, IconData icon) {
    final isSelected = _searchType == value;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
            size: 18,
            color: isSelected ? _primary : Colors.grey.shade400,
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 15, color: isSelected ? _primary : Colors.grey.shade500),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }

  // ── Card ──────────────────────────────────────────────────────────────────

  Widget _buildCompraCard(CompraViewModel compra) {
    final dateStr = DateFormat('dd/MM/yyyy').format(compra.data);
    final isNew = DateTime.now().difference(compra.data).inDays <= 7;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Barra lateral de status
              Container(
                width: 5,
                color: isNew ? _accent : const Color(0xFFE2E8F0),
              ),

              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      await context.push('/compras/detalhes/${compra.idCompra}');
                      if (mounted) setState(() {});
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Linha principal
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag_rounded,
                                  color: _accent,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _highlightedText(
                                      (compra.produtoDescricao ?? 'PRODUTO NÃO INFORMADO').toUpperCase(),
                                      _searchQuery,
                                      const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        letterSpacing: 0.3,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    _highlightedText(
                                      compra.fornecedorNome ?? 'Fornecedor não informado',
                                      _searchQuery,
                                      TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Quantidade + badge novo
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${compra.quantidade}',
                                    style: const TextStyle(
                                      color: _accent,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20,
                                    ),
                                  ),
                                  const Text(
                                    'UN',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Color(0xFF94A3B8),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 10),

                          // Chips de meta
                          Row(
                            children: [
                              _metaChip(Icons.calendar_today_rounded, dateStr),
                              const SizedBox(width: 8),
                              _metaChip(
                                Icons.tag_rounded,
                                '#${compra.idCompra.toString().padLeft(4, '0')}',
                              ),
                              if (isNew) ...[
                                const SizedBox(width: 8),
                                _badgeNovo(),
                              ],
                            ],
                          ),

                          if (compra.codBarras != null && compra.codBarras!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _metaChip(Icons.qr_code_scanner_rounded, compra.codBarras!),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badgeNovo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
      ),
      child: const Text(
        'NOVO',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: _accent,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 11, color: const Color(0xFF64748B)),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Highlight ─────────────────────────────────────────────────────────────

  Widget _highlightedText(
    String text,
    String query,
    TextStyle baseStyle, {
    int maxLines = 1,
  }) {
    if (query.isEmpty) {
      return Text(text, style: baseStyle, maxLines: maxLines, overflow: TextOverflow.ellipsis);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lowerText.indexOf(lowerQuery, start);
      if (idx == -1) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        }
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: baseStyle));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + query.length),
        style: baseStyle.copyWith(
          backgroundColor: const Color(0xFFFEF08A),
          color: const Color(0xFF78350F),
          fontWeight: FontWeight.w900,
        ),
      ));
      start = idx + query.length;
    }

    return RichText(
      text: TextSpan(children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }

  // ── Skeleton / Empty ──────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (_, i) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'Nenhuma compra encontrada para "$_searchQuery"'
                : 'Nenhuma compra registrada',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
