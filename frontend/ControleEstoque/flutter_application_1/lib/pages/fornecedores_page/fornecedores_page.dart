import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/fornecedor.dart';
import 'package:flutter_application_1/data/repositories/fornecedor_repository.dart';
import 'package:flutter_application_1/widgets/error_state.dart';
import 'package:go_router/go_router.dart';

enum _SortOption { az, za, idAsc, idDesc }

class FornecedoresPage extends StatefulWidget {
  const FornecedoresPage({super.key});
  @override
  State<FornecedoresPage> createState() => _FornecedoresPageState();
}

class _FornecedoresPageState extends State<FornecedoresPage> {
  final TextEditingController _searchController = TextEditingController();
  final _repository = FornecedorRepository();
  // 'cnpj' → GET /Fornecedores/cnpj/:q | 'id' → GET /Fornecedores/:id
  // tudo não tem endpoint próprio — lista geral + sem filtro
  String _searchType = 'tudo';
  String _searchQuery = '';
  _SortOption _sortOption = _SortOption.az;
  static const Color _primary = Color(0xFF101C31);
  static const Color _accent = Color(0xFF6366F1);

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  List<Fornecedor> _sorted(List<Fornecedor> list) {
    final copy = List<Fornecedor>.from(list);
    copy.sort((a, b) {
      switch (_sortOption) {
        case _SortOption.az: return a.nome.compareTo(b.nome);
        case _SortOption.za: return b.nome.compareTo(a.nome);
        case _SortOption.idAsc: return (a.idFornecedor ?? 0).compareTo(b.idFornecedor ?? 0);
        case _SortOption.idDesc: return (b.idFornecedor ?? 0).compareTo(a.idFornecedor ?? 0);
      }
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Fornecedores', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _primary, elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), tooltip: 'Atualizar', onPressed: () => setState(() {})), const SizedBox(width: 8)],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primary, foregroundColor: Colors.white,
        onPressed: () async { await context.push('/fornecedores/novo'); setState(() {}); },
        child: const Icon(Icons.add_rounded),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _buildSearch(),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<List<Fornecedor>>(
              future: _searchQuery.isNotEmpty
                  ? _repository.consultarFornecedor(_searchQuery, _searchType)
                  : _repository.getAllFornecedores(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return _skeleton();
                if (snapshot.hasError) return ErrorState(error: snapshot.error, onRetry: () => setState(() {}));
                final all = snapshot.data ?? [];
                final fornecedores = _sorted(all);
                return RefreshIndicator(
                  onRefresh: () async => setState(() {}), color: _primary,
                  child: ListView(children: [
                    _kpis(all, fornecedores),
                    const SizedBox(height: 20),
                    _header(fornecedores),
                    const SizedBox(height: 12),
                    if (fornecedores.isEmpty) _empty() else ...fornecedores.map(_card),
                    const SizedBox(height: 80),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _kpis(List<Fornecedor> all, List<Fornecedor> filtered) {
    final Set<String> iniciais = all.map((f) => f.nome.isNotEmpty ? f.nome[0].toUpperCase() : '?').toSet();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        _kpi('Total', all.length.toString(), Icons.business_rounded, _primary),
        _kpi('Exibindo', filtered.length.toString(), Icons.filter_list_rounded,
          filtered.length < all.length ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
          sub: filtered.length < all.length ? 'filtrado' : 'todos'),
        _kpi('Iniciais', iniciais.length.toString(), Icons.sort_by_alpha_rounded, _accent, sub: 'únicas'),
      ]),
    );
  }

  Widget _kpi(String label, String value, IconData icon, Color color, {String? sub}) {
    return Container(
      width: 145, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 16)),
        const SizedBox(height: 10),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        if (sub != null) Text(sub, style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _header(List<Fornecedor> fornecedores) {
    return Row(children: [
      Container(width: 4, height: 16, decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text('FORNECEDORES (${fornecedores.length})', style: const TextStyle(color: _primary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
      const Spacer(),
      PopupMenuButton<_SortOption>(
        tooltip: 'Ordenar', icon: Icon(Icons.swap_vert_rounded, color: _primary, size: 20),
        onSelected: (v) => setState(() => _sortOption = v),
        itemBuilder: (_) => [
          _sortItem(_SortOption.az, 'A → Z'), _sortItem(_SortOption.za, 'Z → A'),
          _sortItem(_SortOption.idAsc, 'ID Crescente'), _sortItem(_SortOption.idDesc, 'ID Decrescente'),
        ],
      ),
    ]);
  }

  PopupMenuItem<_SortOption> _sortItem(_SortOption v, String label) {
    final sel = _sortOption == v;
    return PopupMenuItem<_SortOption>(value: v, child: Row(children: [
      Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: sel ? _primary : Colors.grey.shade400),
      const SizedBox(width: 8),
      Text(label, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
    ]));
  }

  Widget _buildSearch() {
    return TextFormField(
      controller: _searchController,
      keyboardType: _searchType == 'id' ? TextInputType.number : TextInputType.text,
      onChanged: (v) => setState(() => _searchQuery = v),
      decoration: InputDecoration(
        hintText: _searchType == 'id' ? 'Digite o ID...' : _searchType == 'cnpj' ? 'Digite o CNPJ...' : 'Buscar fornecedor...',
        labelText: 'Pesquisar Fornecedor',
        prefixIcon: const Icon(Icons.search, color: _primary),
        suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
          if (_searchQuery.isNotEmpty)
            IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list_rounded, color: _primary), tooltip: 'Filtrar por',
            onSelected: (v) { setState(() { _searchType = v; if (v == 'id' && int.tryParse(_searchQuery) == null) { _searchQuery = ''; _searchController.clear(); } }); },
            itemBuilder: (_) => [
              _filterItem('tudo', 'Busca Geral', Icons.search_rounded),
              _filterItem('cnpj', 'Por CNPJ', Icons.badge_rounded),
              _filterItem('id', 'Por ID', Icons.tag_rounded),
            ],
          ),
          const SizedBox(width: 4),
        ]),
        filled: true, fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 2)),
      ),
    );
  }

  PopupMenuItem<String> _filterItem(String v, String label, IconData icon) {
    final sel = _searchType == v;
    return PopupMenuItem<String>(value: v, child: Row(children: [
      Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: sel ? _primary : Colors.grey.shade400),
      const SizedBox(width: 8), Icon(icon, size: 15, color: sel ? _primary : Colors.grey.shade500), const SizedBox(width: 6),
      Text(label, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
    ]));
  }

  Color _colorForLetter(String text) {
    if (text.isEmpty) return _primary;
    const colors = [Color(0xFF6366F1), Color(0xFF10B981), Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF8B5CF6), Color(0xFF06B6D4), _primary];
    return colors[text.codeUnitAt(0) % colors.length];
  }

  Widget _card(Fornecedor fornecedor) {
    final color = _colorForLetter(fornecedor.nome);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: 5, color: color),
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async { await context.push('/fornecedores/detalhes/${fornecedor.idFornecedor}'); if (mounted) setState(() {}); },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(children: [
                      Container(width: 44, height: 44,
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                        child: Center(child: Text(
                          fornecedor.nome.isNotEmpty ? fornecedor.nome[0].toUpperCase() : '?',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)))),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _highlight(fornecedor.nome, _searchQuery,
                          const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B))),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.badge_rounded, size: 11, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 4),
                          _highlight(fornecedor.cnpj, _searchQuery,
                            const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                        ]),
                      ])),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(20)),
                          child: Text('#${(fornecedor.idFornecedor ?? 0).toString().padLeft(4, '0')}',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B)))),
                        const SizedBox(height: 6),
                        const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1), size: 20),
                      ]),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _highlight(String text, String query, TextStyle base, {int maxLines = 1}) {
    if (query.isEmpty) return Text(text, style: base, maxLines: maxLines, overflow: TextOverflow.ellipsis);
    final lower = text.toLowerCase(); final q = query.toLowerCase();
    final spans = <TextSpan>[]; int start = 0;
    while (true) {
      final idx = lower.indexOf(q, start);
      if (idx == -1) { if (start < text.length) spans.add(TextSpan(text: text.substring(start), style: base)); break; }
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx), style: base));
      spans.add(TextSpan(text: text.substring(idx, idx + query.length),
        style: base.copyWith(backgroundColor: const Color(0xFFFEF08A), color: const Color(0xFF78350F), fontWeight: FontWeight.w900)));
      start = idx + query.length;
    }
    return RichText(text: TextSpan(children: spans), maxLines: maxLines, overflow: TextOverflow.ellipsis);
  }

  Widget _skeleton() => ListView.builder(itemCount: 5,
    itemBuilder: (_, __) => Container(margin: const EdgeInsets.only(bottom: 10), height: 72,
      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(14))));

  Widget _empty() => Padding(padding: const EdgeInsets.all(40), child: Column(children: [
    Icon(Icons.business_outlined, size: 64, color: Colors.grey.shade300), const SizedBox(height: 16),
    Text(_searchQuery.isNotEmpty ? 'Nenhum fornecedor encontrado para "$_searchQuery"' : 'Nenhum fornecedor cadastrado',
      textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
  ]));
}
