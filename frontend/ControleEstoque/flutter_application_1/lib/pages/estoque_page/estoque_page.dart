import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/estoque_view_model.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:flutter_application_1/widgets/error_state.dart';
import 'package:go_router/go_router.dart';

enum _SortOption { az, za, idAsc, idDesc }

class EstoquePage extends StatefulWidget {
  const EstoquePage({super.key});

  @override
  State<EstoquePage> createState() => _EstoquePageState();
}

class _EstoquePageState extends State<EstoquePage> {
  final TextEditingController _searchController = TextEditingController();
  final _repository = EstoqueRepository();

  String _searchQuery = '';
  // 'tudo', 'idEstoque', 'idTipoEstoque', 'descricao', 'descricaoTiposEstoque'
  String _searchType = 'tudo';
  _SortOption _sortOption = _SortOption.az;

  static const Color _primary = Color(0xFF101C31);
  static const Color _accent = Color(0xFF6366F1);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EstoqueViewModel> _sorted(List<EstoqueViewModel> list) {
    final copy = List<EstoqueViewModel>.from(list);
    copy.sort((a, b) {
      switch (_sortOption) {
        case _SortOption.az:
          return a.descricao.compareTo(b.descricao);
        case _SortOption.za:
          return b.descricao.compareTo(a.descricao);
        case _SortOption.idAsc:
          return a.idEstoque.compareTo(b.idEstoque);
        case _SortOption.idDesc:
          return b.idEstoque.compareTo(a.idEstoque);
      }
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Locais de Estoque",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: _primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: "Localizar Produto",
            onPressed: () => context.push('/estoque/localizarProduto'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: "Atualizar",
            onPressed: () => setState(() {}),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push('/estoque/criar');
          setState(() {});
        },
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSearchField(),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<EstoqueViewModel>>(
                future: _searchQuery.isNotEmpty
                    ? _repository.consultarPorFiltro(_searchQuery, _searchType)
                    : _repository.getEstoques(),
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
                  final items = _sorted(all);

                  return RefreshIndicator(
                    onRefresh: () async => setState(() {}),
                    color: _primary,
                    child: ListView(
                      children: [
                        _buildKPIs(all, items),
                        const SizedBox(height: 20),
                        _buildListHeader(items),
                        const SizedBox(height: 12),
                        if (items.isEmpty)
                          _buildEmptyState()
                        else
                          ...items.map((e) => _buildCard(e)),
                        const SizedBox(height: 80),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── KPIs ──────────────────────────────────────────────────────────────────

  Widget _buildKPIs(List<EstoqueViewModel> all, List<EstoqueViewModel> filtered) {
    final types = all.map((e) => e.idTipoEstoque).toSet().length;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _kpiCard('Total Locais', all.length.toString(), Icons.warehouse_rounded, _primary),
          _kpiCard(
            'Exibindo',
            filtered.length.toString(),
            Icons.filter_list_rounded,
            filtered.length < all.length ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
            subtitle: filtered.length < all.length ? 'filtrado' : 'todos',
          ),
          _kpiCard('Categorias', types.toString(), Icons.category_rounded, _accent, subtitle: 'tipos de estoque'),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color, {String? subtitle}) {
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
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          if (subtitle != null)
            Text(subtitle, style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildListHeader(List<EstoqueViewModel> items) {
    return Row(
      children: [
        Container(
          width: 4, height: 16,
          decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(
          'LOCAIS DE ESTOQUE (${items.length})',
          style: const TextStyle(color: _primary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Gerar Relatório',
          icon: const Icon(Icons.picture_as_pdf, color: _primary),
          onPressed: () {
            final payload = items.map((e) => e.toJson()).toList();
            context.push('/estoque/relatorio', extra: {'title': 'Relatório: Locais de Estoque', 'items': payload});
          },
        ),
        PopupMenuButton<_SortOption>(
          tooltip: 'Ordenar',
          icon: Icon(Icons.swap_vert_rounded, color: _primary, size: 20),
          onSelected: (v) => setState(() => _sortOption = v),
          itemBuilder: (_) => [
            _sortItem(_SortOption.az, 'A → Z'),
            _sortItem(_SortOption.za, 'Z → A'),
            _sortItem(_SortOption.idAsc, 'ID Crescente'),
            _sortItem(_SortOption.idDesc, 'ID Decrescente'),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<_SortOption> _sortItem(_SortOption v, String label) {
    final sel = _sortOption == v;
    return PopupMenuItem<_SortOption>(
      value: v,
      child: Row(children: [
        Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: sel ? _primary : Colors.grey.shade400),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
      ]),
    );
  }

  // ── Search ────────────────────────────────────────────────────────────────

  Widget _buildSearchField() {
    return TextFormField(
      controller: _searchController,
      keyboardType: (_searchType == 'idEstoque' || _searchType == 'idTipoEstoque') ? TextInputType.number : TextInputType.text,
      onChanged: (v) => setState(() => _searchQuery = v),
      decoration: InputDecoration(
        hintText: 'Buscar por ${_searchType.toLowerCase()}...',
        labelText: 'Pesquisar Local',
        prefixIcon: const Icon(Icons.search, color: _primary),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                  if ((v == 'idEstoque' || v == 'idTipoEstoque') && int.tryParse(_searchQuery) == null) {
                    _searchQuery = '';
                    _searchController.clear();
                  }
                });
              },
              itemBuilder: (_) => [
                _filterItem('tudo', 'Tudo', Icons.search_rounded),
                _filterItem('descricao', 'Descrição', Icons.abc_rounded),
                _filterItem('descricaoTiposEstoque', 'Tipo (Nome)', Icons.category_rounded),
                _filterItem('idEstoque', 'ID Estoque', Icons.tag_rounded),
                _filterItem('idTipoEstoque', 'ID Tipo', Icons.tag_rounded),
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

  PopupMenuItem<String> _filterItem(String v, String label, IconData icon) {
    final sel = _searchType == v;
    return PopupMenuItem<String>(
      value: v,
      child: Row(children: [
        Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: sel ? _primary : Colors.grey.shade400),
        const SizedBox(width: 8),
        Icon(icon, size: 15, color: sel ? _primary : Colors.grey.shade500),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
      ]),
    );
  }

  // ── Card ──────────────────────────────────────────────────────────────────

  Widget _buildCard(EstoqueViewModel item) {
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
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await context.push('/estoque/detalhes/${item.idEstoque}');
            if (mounted) setState(() {});
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: _primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(child: Icon(Icons.warehouse_rounded, color: _primary, size: 24)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _highlightedText(
                        item.descricao.toUpperCase(),
                        _searchQuery,
                        const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.category_rounded, size: 11, color: _accent.withValues(alpha: 0.7)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _highlightedText(
                              item.descricaoTiposEstoque ?? 'Tipo Geral',
                              _searchQuery,
                              TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        '#${item.idEstoque.toString().padLeft(4, '0')}',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1), size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Highlight ─────────────────────────────────────────────────────────────

  Widget _highlightedText(String text, String query, TextStyle baseStyle, {int maxLines = 1}) {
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
        if (start < text.length) spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        break;
      }
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx), style: baseStyle));
      spans.add(TextSpan(
        text: text.substring(idx, idx + query.length),
        style: baseStyle.copyWith(backgroundColor: const Color(0xFFFEF08A), color: const Color(0xFF78350F), fontWeight: FontWeight.w900),
      ));
      start = idx + query.length;
    }
    return RichText(text: TextSpan(children: spans), maxLines: maxLines, overflow: TextOverflow.ellipsis);
  }

  // ── Skeleton / Empty ──────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 72,
        decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(children: [
        Icon(Icons.warehouse_outlined, size: 64, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        Text(
          _searchQuery.isNotEmpty ? 'Nenhum local encontrado para "$_searchQuery"' : 'Nenhum local de estoque cadastrado',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600),
        ),
      ]),
    );
  }
}
