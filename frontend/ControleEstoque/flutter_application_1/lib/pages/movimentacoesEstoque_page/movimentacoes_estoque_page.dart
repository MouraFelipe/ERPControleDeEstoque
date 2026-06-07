import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/movimentacao_estoque_view_model.dart';
import 'package:flutter_application_1/data/repositories/movimentacao_estoque_repository.dart';
import 'package:flutter_application_1/widgets/error_state.dart';
import 'package:flutter_application_1/widgets/barcode_scanner_widget.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

enum _SortOption { dataDesc, dataAsc, qtyDesc, qtyAsc, idDesc, idAsc }

class MovimentacaoEstoquePage extends StatefulWidget {
  const MovimentacaoEstoquePage({super.key});

  @override
  State<MovimentacaoEstoquePage> createState() =>
      _MovimentacaoEstoquePageState();
}

class _MovimentacaoEstoquePageState extends State<MovimentacaoEstoquePage> {
  final TextEditingController _searchController = TextEditingController();
  final _repository = MovimentacaoEstoqueRepository();
  String _searchQuery = "";
  String _searchType = "tudo";
  _SortOption _sortOption = _SortOption.dataDesc;

  static const Color _primary = Color(0xFF101C31);
  static const Color _bg = Color(0xFFF1F5F9);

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

  List<MovimentacaoEstoqueViewModel> _filter(List<MovimentacaoEstoqueViewModel> list) {
    if (_searchQuery.isEmpty) return list;
    return list.where((m) {
      final query = _searchQuery.toLowerCase();
      if (_searchType == 'id da movimentacao') {
        return m.idMovimentacaoEstoque.toString().contains(query);
      } else {
        return m.produtoNome.toLowerCase().contains(query) ||
            m.estoqueNome.toLowerCase().contains(query) ||
            m.tipoMovimentacao.toLowerCase().contains(query) ||
            m.funcionarioSolicitador.toLowerCase().contains(query) ||
            (m.codBarras?.toLowerCase().contains(query) ?? false) ||
            (m.observacao?.toLowerCase().contains(query) ?? false);
      }
    }).toList();
  }

  List<MovimentacaoEstoqueViewModel> _sorted(List<MovimentacaoEstoqueViewModel> list) {
    final copy = List<MovimentacaoEstoqueViewModel>.from(list);
    copy.sort((a, b) {
      switch (_sortOption) {
        case _SortOption.dataDesc:
          return b.dataMovimentacao.compareTo(a.dataMovimentacao);
        case _SortOption.dataAsc:
          return a.dataMovimentacao.compareTo(b.dataMovimentacao);
        case _SortOption.qtyDesc:
          return b.quantidade.compareTo(a.quantidade);
        case _SortOption.qtyAsc:
          return a.quantidade.compareTo(b.quantidade);
        case _SortOption.idDesc:
          return b.idMovimentacaoEstoque.compareTo(a.idMovimentacaoEstoque);
        case _SortOption.idAsc:
          return a.idMovimentacaoEstoque.compareTo(b.idMovimentacaoEstoque);
      }
    });
    return copy;
  }

  Widget _highlightedText(
    String text,
    String query,
    TextStyle baseStyle, {
    int maxLines = 1,
  }) {
    if (query.isEmpty || _searchType == 'id da movimentacao') {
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

  Widget _buildListHeader(List<MovimentacaoEstoqueViewModel> movs) {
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
          'REGISTROS (${movs.length})',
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
          icon: const Icon(Icons.swap_vert_rounded, color: _primary, size: 20),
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

  _MovStyle _styleFor(MovimentacaoEstoqueViewModel mov) {
    final tipo = mov.tipoMovimentacao.toLowerCase();
    if (tipo.contains('entrada') || tipo.contains('compra')) {
      return _MovStyle(
        color: const Color(0xFF10B981),
        icon: Icons.arrow_upward_rounded,
        prefix: '+',
      );
    } else if (tipo.contains('saída') ||
        tipo.contains('saida') ||
        tipo.contains('venda') ||
        tipo.contains('descarte')) {
      return _MovStyle(
        color: const Color(0xFFEF4444),
        icon: Icons.arrow_downward_rounded,
        prefix: '-',
      );
    }
    return _MovStyle(
      color: const Color(0xFF6366F1),
      icon: Icons.swap_horiz_rounded,
      prefix: '',
    );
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
            child: FutureBuilder<List<MovimentacaoEstoqueViewModel>>(
              future: _repository.getAllMovimentacoes(),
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
                final movs = _sorted(_filter(all));

                return RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  color: _primary,
                  child: ListView(
                    children: [
                      _buildKPIs(all),
                      const SizedBox(height: 24),

                      _buildListHeader(movs),
                      const SizedBox(height: 12),

                      // ── Cards ─────────────────────────────────────────────
                      if (movs.isEmpty)
                        _buildEmptyState()
                      else
                        ...movs.map((m) => _buildMovementCard(m)),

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

  Widget _buildKPIs(List<MovimentacaoEstoqueViewModel> all) {
    final entradas = all.where((m) {
      final t = m.tipoMovimentacao.toLowerCase();
      return t.contains('entrada') || t.contains('compra');
    }).length;
    final saidas = all.length - entradas;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _kpiCard(
            'Total',
            all.length.toString(),
            Icons.swap_horiz_rounded,
            _primary,
          ),
          _kpiCard(
            'Entradas',
            entradas.toString(),
            Icons.arrow_upward_rounded,
            const Color(0xFF10B981),
          ),
          _kpiCard(
            'Saídas',
            saidas.toString(),
            Icons.arrow_downward_rounded,
            const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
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
          title,
          style: const TextStyle(
            color: _primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextFormField(
      controller: _searchController,
      keyboardType: _searchType == 'id da movimentacao' ? TextInputType.number : TextInputType.text,
      onChanged: (v) => setState(() => _searchQuery = v),
      decoration: InputDecoration(
        hintText: _searchType == 'id da movimentacao' ? 'Digite o ID da movimentação...' : 'Buscar por produto, estoque...',
        labelText: 'Pesquisar Movimentação',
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
                  if (v == 'id da movimentacao' && int.tryParse(_searchQuery) == null) {
                    _searchQuery = '';
                    _searchController.clear();
                  }
                });
              },
              itemBuilder: (_) => [
                _filterMenuItem('tudo', 'Busca Geral', Icons.search_rounded),
                _filterMenuItem('id da movimentacao', 'Por ID da Movimentação', Icons.tag_rounded),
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

  Widget _buildMovementCard(MovimentacaoEstoqueViewModel mov) {
    final style = _styleFor(mov);
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(mov.dataMovimentacao);
    final hasAutenticador =
        mov.funcionarioAutenticador != null &&
        mov.funcionarioAutenticador!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Barra lateral colorida
              Container(width: 6, color: style.color),

              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      await context.push(
                        '/movimentacoesEstoque/detalhes/${mov.idMovimentacaoEstoque}',
                      );
                      if (mounted) setState(() {});
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: style.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  style.icon,
                                  color: style.color,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _highlightedText(
                                      mov.produtoNome.toUpperCase(),
                                      _searchQuery,
                                      const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        letterSpacing: 0.3,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    _highlightedText(
                                      mov.tipoMovimentacao,
                                      _searchQuery,
                                      TextStyle(
                                        fontSize: 11,
                                        color: style.color,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${style.prefix}${mov.quantidade.toInt()} UN',
                                style: TextStyle(
                                  color: style.color,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              _metaChip(
                                Icons.warehouse_rounded,
                                mov.estoqueNome,
                              ),
                              const SizedBox(width: 8),
                              _metaChip(
                                Icons.category_rounded,
                                mov.tipoEstoqueNome,
                              ),
                              const SizedBox(width: 8),
                              _metaChip(Icons.calendar_today_rounded, dateStr),
                            ],
                          ),

                          const SizedBox(height: 8),

                          Row(
                            children: [
                              _metaChip(
                                Icons.person_outline_rounded,
                                mov.funcionarioSolicitador,
                                label: 'Solicitador',
                              ),
                              if (hasAutenticador) ...[
                                const SizedBox(width: 8),
                                _metaChip(
                                  Icons.verified_user_rounded,
                                  mov.funcionarioAutenticador!,
                                  label: 'Autenticador',
                                  highlight: true,
                                ),
                              ],
                            ],
                          ),

                          if (mov.observacao != null &&
                              mov.observacao!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.notes_rounded,
                                    size: 13,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: _highlightedText(
                                      mov.observacao!,
                                      _searchQuery,
                                      const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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

  Widget _metaChip(
    IconData icon,
    String text, {
    String? label,
    bool highlight = false,
  }) {
    final color = highlight ? const Color(0xFF10B981) : const Color(0xFF64748B);
    final bg = highlight ? const Color(0xFFECFDF5) : const Color(0xFFF8FAFC);
    final border = highlight
        ? const Color(0xFFBBF7D0)
        : const Color(0xFFE2E8F0);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null)
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
            Row(
              children: [
                Icon(icon, size: 11, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDetalhes(
    BuildContext context,
    MovimentacaoEstoqueViewModel mov,
    _MovStyle style,
  ) {
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(mov.dataMovimentacao);
    final hasAutenticador =
        mov.funcionarioAutenticador != null &&
        mov.funcionarioAutenticador!.isNotEmpty;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: style.color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: style.color.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: style.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(style.icon, color: style.color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mov.produtoNome,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          mov.tipoMovimentacao,
                          style: TextStyle(
                            color: style.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${style.prefix}${mov.quantidade.toInt()} UN',
                    style: TextStyle(
                      color: style.color,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Detalhes
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                children: [
                  _detailRow(
                    Icons.warehouse_rounded,
                    'Estoque (Local)',
                    mov.estoqueNome,
                  ),
                  _detailRow(
                    Icons.category_rounded,
                    'Tipo de Estoque',
                    mov.tipoEstoqueNome,
                  ),
                  _detailRow(
                    Icons.calendar_today_rounded,
                    'Data/Hora',
                    dateStr,
                  ),
                  _detailRow(
                    Icons.person_outline_rounded,
                    'Solicitador',
                    mov.funcionarioSolicitador,
                  ),
                  _detailRow(
                    Icons.verified_user_rounded,
                    'Autenticador',
                    hasAutenticador
                        ? mov.funcionarioAutenticador!
                        : 'Não autenticado',
                    valueColor: hasAutenticador
                        ? const Color(0xFF10B981)
                        : Colors.grey,
                  ),
                  if (mov.observacao != null && mov.observacao!.isNotEmpty)
                    _detailRow(
                      Icons.notes_rounded,
                      'Observação',
                      mov.observacao!,
                    ),
                  _detailRow(
                    Icons.tag_rounded,
                    'ID da Movimentação',
                    '#${mov.idMovimentacaoEstoque}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFF64748B)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 120,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.history_rounded, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              'Nenhuma movimentação encontrada',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _MovStyle {
  final Color color;
  final IconData icon;
  final String prefix;
  const _MovStyle({
    required this.color,
    required this.icon,
    required this.prefix,
  });
}
