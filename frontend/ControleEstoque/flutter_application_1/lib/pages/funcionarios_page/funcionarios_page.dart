import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/funcionario.dart';
import 'package:flutter_application_1/data/repositories/funcionario_repository.dart';
import 'package:flutter_application_1/widgets/error_state.dart';
import 'package:go_router/go_router.dart';

enum _SortOption { az, za, idAsc, idDesc }

class FuncionariosPage extends StatefulWidget {
  const FuncionariosPage({super.key});
  @override
  State<FuncionariosPage> createState() => _FuncionariosPageState();
}

class _FuncionariosPageState extends State<FuncionariosPage> {
  final TextEditingController _searchController = TextEditingController();
  final _repository = FuncionarioRepository();
  // consultarPorFiltro aceita qualquer texto → POST /api/Funcionarios/IdNomeSetorEmail
  String _searchQuery = '';
  _SortOption _sortOption = _SortOption.az;
  static const Color _primary = Color(0xFF101C31);

  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  List<Funcionario> _sorted(List<Funcionario> list) {
    final copy = List<Funcionario>.from(list);
    copy.sort((a, b) {
      switch (_sortOption) {
        case _SortOption.az: return (a.nome ?? '').compareTo(b.nome ?? '');
        case _SortOption.za: return (b.nome ?? '').compareTo(a.nome ?? '');
        case _SortOption.idAsc: return (a.idFuncionario ?? 0).compareTo(b.idFuncionario ?? 0);
        case _SortOption.idDesc: return (b.idFuncionario ?? 0).compareTo(a.idFuncionario ?? 0);
      }
    });
    return copy;
  }

  Color _colorForName(String? name) {
    if (name == null || name.isEmpty) return _primary;
    const colors = [Color(0xFF6366F1), Color(0xFF10B981), Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF8B5CF6), Color(0xFF06B6D4), _primary, Color(0xFFEC4899)];
    return colors[name.codeUnitAt(0) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Funcionários', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _primary, elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
        actions: [IconButton(icon: const Icon(Icons.refresh_rounded), tooltip: 'Atualizar', onPressed: () => setState(() {})), const SizedBox(width: 8)],
            
          ),
        
      
      floatingActionButton: FloatingActionButton(
        onPressed: () async { await context.push('/funcionarios/novo'); setState(() {}); },
        backgroundColor: _primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _buildSearch(),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder<List<Funcionario>>(
              future: _searchQuery.isNotEmpty
                  ? _repository.consultarPorFiltro(_searchQuery)
                  : _repository.getAllFuncionarios(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return _skeleton();
                if (snapshot.hasError) return ErrorState(error: snapshot.error, onRetry: () => setState(() {}));
                final all = snapshot.data ?? [];
                final funcionarios = _sorted(all);
                return RefreshIndicator(
                  onRefresh: () async => setState(() {}), color: _primary,
                  child: ListView(children: [
                    _kpis(all, funcionarios),
                    const SizedBox(height: 20),
                    _header(funcionarios),
                    const SizedBox(height: 12),
                    if (funcionarios.isEmpty)
                      _empty()
                    else
                      LayoutBuilder(builder: (context, constraints) {
                        if (constraints.maxWidth > 800) {
                          return _grid(funcionarios, 3, constraints.maxWidth);
                        } else if (constraints.maxWidth > 600) {
                          return _grid(funcionarios, 2, constraints.maxWidth);
                        }
                        return Column(children: funcionarios.map(_card).toList());
                      }),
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

  Widget _grid(List<Funcionario> funcionarios, int cols, double width) {
    final gap = 16.0 * (cols - 1);
    final cardW = (width - gap) / cols;
    return Wrap(
      spacing: 16, runSpacing: 0,
      children: funcionarios.map((f) => SizedBox(width: cardW, child: _card(f))).toList(),
    );
  }

  Widget _kpis(List<Funcionario> all, List<Funcionario> filtered) {
    final Set<String?> setores = all.map((f) => f.setor).toSet();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        _kpi('Total', all.length.toString(), Icons.badge_rounded, _primary),
        _kpi('Exibindo', filtered.length.toString(), Icons.filter_list_rounded,
          filtered.length < all.length ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
          sub: filtered.length < all.length ? 'filtrado' : 'todos'),
        _kpi('Setores', setores.whereType<String>().length.toString(), Icons.work_outline_rounded, const Color(0xFF6366F1), sub: 'distintos'),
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

  Widget _header(List<Funcionario> funcionarios) {
    return Row(children: [
      Container(width: 4, height: 16, decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text('FUNCIONÁRIOS (${funcionarios.length})', style: const TextStyle(color: _primary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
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
      onChanged: (v) => setState(() => _searchQuery = v),
      decoration: InputDecoration(
        hintText: 'Buscar por nome, setor, e-mail...',
        labelText: 'Pesquisar Funcionário',
        prefixIcon: const Icon(Icons.search, color: _primary),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
            : null,
        filled: true, fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 2)),
      ),
    );
  }

  Widget _card(Funcionario funcionario) {
    final color = _colorForName(funcionario.nome);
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
              Container(width: 5, color: color),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      await context.push('/funcionarios/detalhes/${funcionario.idFuncionario}');
                      if (mounted) setState(() {});
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
                            child: Center(
                              child: Text(
                                funcionario.nome?.isNotEmpty == true ? funcionario.nome![0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _highlight(
                                  funcionario.nome ?? 'Sem Nome',
                                  _searchQuery,
                                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B)),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    const Icon(Icons.work_outline_rounded, size: 11, color: Color(0xFF94A3B8)),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: _highlight(
                                        funcionario.setor ?? 'Setor nao informado',
                                        _searchQuery,
                                        const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.mail_outline_rounded, size: 11, color: Color(0xFF94A3B8)),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: _highlight(
                                        funcionario.email ?? '',
                                        _searchQuery,
                                        const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w400),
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
                                  '#${(funcionario.idFuncionario ?? 0).toString().padLeft(4, '0')}',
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
              ),
            ],
          ),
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
    itemBuilder: (_, __) => Container(margin: const EdgeInsets.only(bottom: 10), height: 80,
      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(14))));

  Widget _empty() => Padding(padding: const EdgeInsets.all(40), child: Column(children: [
    Icon(Icons.badge_outlined, size: 64, color: Colors.grey.shade300), const SizedBox(height: 16),
    Text(_searchQuery.isNotEmpty ? 'Nenhum funcionário encontrado para "$_searchQuery"' : 'Nenhum funcionário cadastrado',
      textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
  ]));
}
