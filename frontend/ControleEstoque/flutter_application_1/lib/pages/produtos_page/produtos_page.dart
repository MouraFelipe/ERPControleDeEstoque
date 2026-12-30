import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/widgets/error_state.dart';
import 'package:flutter_application_1/widgets/barcode_scanner_widget.dart';
import 'package:go_router/go_router.dart';

enum _SortOption { az, za, idAsc, idDesc }

class ProdutosPage extends StatefulWidget {
  const ProdutosPage({super.key});

  @override
  State<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends State<ProdutosPage> {
  final repository = ProdutoRepository();
  final TextEditingController _searchController = TextEditingController();

  String _searchType = "tudo"; // 'tudo' ou 'id'
  String _searchQuery = "";
  bool _isGridView = false;
  _SortOption _sortOption = _SortOption.az;

  static const Color _primary = Color(0xFF101C31);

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

  List<Produto> _sortAndFilter(List<Produto> all) {
    // A filtragem é feita pela API — aqui apenas ordenamos
    final sorted = List<Produto>.from(all);
    sorted.sort((a, b) {
      switch (_sortOption) {
        case _SortOption.az:
          return a.descricao.compareTo(b.descricao);
        case _SortOption.za:
          return b.descricao.compareTo(a.descricao);
        case _SortOption.idAsc:
          return (a.idProduto ?? 0).compareTo(b.idProduto ?? 0);
        case _SortOption.idDesc:
          return (b.idProduto ?? 0).compareTo(a.idProduto ?? 0);
      }
    });
    return sorted;
  }

  Future<List<Produto>> _buscarProdutos() {
    final query = _searchQuery.trim();
    if (query.isEmpty) return repository.getProdutos();

    if (_searchType == 'id' && int.tryParse(query) == null) {
      return Future.value([]);
    }

    return repository.consultarPorFiltro(query, _searchType);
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
            child: FutureBuilder<List<Produto>>(
              // Toda filtragem é delegada ao repository:
              // - query vazia        → getProdutos() (todos)
              // - searchType == 'id' → consultarPorFiltro → getProdutoById
              // - qualquer outra     → consultarPorFiltro → /api/Produtos/tudo
              future: _buscarProdutos(),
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
                final produtos = _sortAndFilter(all);

                return RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  color: _primary,
                  child: ListView(
                    children: [
                      _buildKPIs(all, produtos),
                      const SizedBox(height: 20),
                      _buildListHeader(produtos),
                      const SizedBox(height: 12),
                      if (produtos.isEmpty)
                        _buildEmptyState()
                      else if (_isGridView)
                        _buildGrid(produtos)
                      else
                        ..._buildList(produtos),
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

  // ── KPIs ──────────────────────────────────────────────────────────────────

  Widget _buildKPIs(List<Produto> all, List<Produto> filtered) {
    // Calcula iniciais únicas (proxy de "categorias")
    final Set<String> iniciais = all.map((p) => p.descricao.isNotEmpty ? p.descricao[0].toUpperCase() : '?').toSet();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _kpiCard(
            'Total Cadastrado',
            all.length.toString(),
            Icons.inventory_2_rounded,
            _primary,
          ),
          _kpiCard(
            'Exibindo',
            filtered.length.toString(),
            Icons.filter_list_rounded,
            filtered.length < all.length
                ? const Color(0xFFF59E0B)
                : const Color(0xFF10B981),
            subtitle: filtered.length < all.length ? 'filtrado' : 'todos',
          ),
          _kpiCard(
            'Letras Iniciais',
            iniciais.length.toString(),
            Icons.sort_by_alpha_rounded,
            const Color(0xFF6366F1),
            subtitle: 'únicas',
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
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.2),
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

  // ── Header com toggle e ordenação ─────────────────────────────────────────

  Widget _buildListHeader(List<Produto> produtos) {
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
          'CATÁLOGO (${produtos.length})',
          style: const TextStyle(
            color: _primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const Spacer(),

        // Ordenação
        PopupMenuButton<_SortOption>(
          tooltip: 'Ordenar',
          icon: Icon(Icons.swap_vert_rounded, color: _primary, size: 20),
          onSelected: (v) => setState(() => _sortOption = v),
          itemBuilder: (_) => [
            _sortMenuItem(_SortOption.az, 'A → Z', Icons.sort_by_alpha_rounded),
            _sortMenuItem(_SortOption.za, 'Z → A', Icons.sort_by_alpha_rounded),
            _sortMenuItem(_SortOption.idAsc, 'ID Crescente', Icons.tag_rounded),
            _sortMenuItem(_SortOption.idDesc, 'ID Decrescente', Icons.tag_rounded),
          ],
        ),

        // Toggle visualização
        GestureDetector(
          onTap: () => setState(() => _isGridView = !_isGridView),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _isGridView ? _primary : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _primary.withValues(alpha: 0.3)),
            ),
            child: Icon(
              _isGridView ? Icons.grid_view_rounded : Icons.view_list_rounded,
              color: _isGridView ? Colors.white : _primary,
              size: 18,
            ),
          ),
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
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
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
          const SizedBox(width: 10),
          Icon(icon, size: 16, color: isSelected ? _primary : Colors.grey.shade500),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ── Lista / Grid ───────────────────────────────────────────────────────────

  List<Widget> _buildList(List<Produto> produtos) {
    return produtos.map((p) => _buildProdutoCard(p)).toList();
  }

  Widget _buildGrid(List<Produto> produtos) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = constraints.maxWidth > 600 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemCount: produtos.length,
          itemBuilder: (context, index) => _buildProdutoGridCard(produtos[index]),
        );
      },
    );
  }

  // ── Campos de Busca ────────────────────────────────────────────────────────

  Widget _buildSearchField() {
    return Semantics(
      identifier: 'produtos-pesquisa',
      child: TextFormField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: 'Buscar${_searchType == "tudo" ? "..." : " por ${_searchType == "codBarras" ? "Código de Barras" : "Descrição"}..."}',
          labelText: 'Pesquisar Produto',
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
                    // Limpa a busca ao trocar o tipo para evitar busca inválida
                    if (v == 'id' && int.tryParse(_searchQuery) == null) {
                      _searchQuery = '';
                      _searchController.clear();
                    }
                  });
                },
                itemBuilder: (_) => [
                  _filterMenuItem('tudo', 'Busca Geral', Icons.search_rounded),
                  _filterMenuItem('id', 'Por ID', Icons.tag_rounded),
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
      ),
    );
  }

  // ── Card de Lista ──────────────────────────────────────────────────────────

  Widget _buildProdutoCard(Produto produto) {
    final color = _colorForLetter(produto.descricao);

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
                  child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await context.push('/produtos/detalhes/${produto.idProduto}');
            if (mounted) setState(() {});
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Avatar com inicial
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      produto.descricao.isNotEmpty ? produto.descricao[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Nome + código de barras
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _highlightedText(
                        produto.descricao,
                        _searchQuery,
                        const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.qr_code_rounded, size: 11, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 4),
                          _highlightedText(
                            produto.codBarras,
                            _searchQuery,
                            const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ID badge + seta
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '#${(produto.idProduto ?? 0).toString().padLeft(4, '0')}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B),
                        ),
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

  // ── Card de Grid ───────────────────────────────────────────────────────────

  Widget _buildProdutoGridCard(Produto produto) {
    final color = _colorForLetter(produto.descricao);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await context.push('/produtos/detalhes/${produto.idProduto}');
          if (mounted) setState(() {});
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.35)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          produto.descricao.isNotEmpty ? produto.descricao[0].toUpperCase() : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '#${(produto.idProduto ?? 0).toString().padLeft(4, '0')}',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                _highlightedText(
                  produto.descricao,
                  _searchQuery,
                  const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.qr_code_rounded, size: 10, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        produto.codBarras,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Highlight de texto ─────────────────────────────────────────────────────

  Widget _highlightedText(
    String text,
    String query,
    TextStyle baseStyle, {
    int maxLines = 1,
  }) {
    if (query.isEmpty) {
      return Text(
        text,
        style: baseStyle,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      );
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

  // ── Cor por letra inicial ─────────────────────────────────────────────────

  Color _colorForLetter(String text) {
    if (text.isEmpty) return _primary;
    final colors = [
      const Color(0xFF6366F1),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
      const Color(0xFF8B5CF6),
      const Color(0xFF06B6D4),
      const Color(0xFFF97316),
      const Color(0xFF14B8A6),
      _primary,
      const Color(0xFFEC4899),
    ];
    return colors[text.codeUnitAt(0) % colors.length];
  }

  // ── Skeleton / Empty ──────────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (_, i) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        height: 72,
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
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'Nenhum produto encontrado para "$_searchQuery"'
                : 'Nenhum produto cadastrado',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
