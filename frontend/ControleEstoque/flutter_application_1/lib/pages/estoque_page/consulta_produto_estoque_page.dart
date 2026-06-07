import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/widgets/barcode_scanner_widget.dart';
import 'package:go_router/go_router.dart';

class ConsultaProdutoEstoquePage extends StatefulWidget {
  const ConsultaProdutoEstoquePage({super.key});

  @override
  State<ConsultaProdutoEstoquePage> createState() => _ConsultaProdutoEstoquePageState();
}

class _ConsultaProdutoEstoquePageState extends State<ConsultaProdutoEstoquePage> {
  final _searchController = TextEditingController();
  final _estoqueRepository = EstoqueRepository();
  final _produtoRepository = ProdutoRepository();
  List<dynamic> _resultados = [];
  bool _isLoading = false;
  String? _lastSearch;

  static const Color _primary = Color(0xFF101C31);
  static const Color _accent = Color(0xFF6366F1);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _buscar(String codBarra) async {
    if (codBarra.isEmpty) return;
    setState(() {
      _isLoading = true;
      _lastSearch = codBarra;
      _resultados = [];
    });

    try {
      final res = await _estoqueRepository.getQuantidadeProdutoEmTodosEstoques(codBarra);
      setState(() => _resultados = res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao buscar: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _escanearCodigoDeBarras() async {
    try {
      final String? res = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (context) => const BarcodeScannerWidget()),
      );

      if (res != null && mounted) {
        _searchController.text = res;
        await _buscar(res);
      }
    } catch (e) {
      debugPrint("Erro ao escanear: $e");
    }
  }

  Future<void> _abrirDetalhesProduto() async {
    if (_resultados.isEmpty) return;

    final item = _resultados.first;
    final idProduto = _extrairIdProduto(item);

    if (idProduto != null) {
      context.push('/produtos/detalhes/$idProduto');
      return;
    }

    try {
      final codBarras = item is Map
          ? item['CodBarras']?.toString() ?? _lastSearch ?? ''
          : _lastSearch ?? '';
      final produtos = await _produtoRepository.consultarPorFiltro(
        codBarras,
        'codBarras',
      );
      final produto = produtos
          .where((p) => p.codBarras == codBarras && p.idProduto != null)
          .toList();

      if (!mounted) return;

      if (produto.isNotEmpty) {
        context.push('/produtos/detalhes/${produto.first.idProduto}');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Nao foi possivel localizar os detalhes do produto."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erro ao abrir produto: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  int? _extrairIdProduto(dynamic item) {
    if (item is! Map) return null;

    const possiveisChaves = [
      'idProduto',
      'IdProduto',
      'produtoId',
      'ProdutoId',
      'id',
      'Id',
    ];

    for (final chave in possiveisChaves) {
      final valor = item[chave];
      if (valor is int) return valor;
      if (valor is num) return valor.toInt();
      if (valor is String) return int.tryParse(valor);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Localizador Global", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/estoque'),
        ),
      ),
      body: Column(
        children: [
          _buildSearchHeader(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: _primary))
                : _resultados.isEmpty
                    ? _buildEmptyState()
                    : _buildResultsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      decoration: const BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const Text(
            "Consulte a disponibilidade de um produto em toda a rede de estoque.",
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: TextField(
              controller: _searchController,
              onSubmitted: _buscar,
              style: const TextStyle(fontWeight: FontWeight.bold, color: _primary),
              decoration: InputDecoration(
                hintText: "Digite ou bipe o Código de Barras",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal),
                prefixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner_rounded, color: _primary),
                  tooltip: "Escanear código de barras",
                  onPressed: _escanearCodigoDeBarras,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search_rounded, color: _primary),
                  onPressed: () => _buscar(_searchController.text),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _lastSearch == null ? Icons.manage_search_rounded : Icons.search_off_rounded,
            size: 80,
            color: Colors.grey.shade200,
          ),
          const SizedBox(height: 20),
          Text(
            _lastSearch == null ? "Digite um código acima para iniciar" : "Nenhum estoque possui este produto",
            style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsList() {
    final produtoNome = _resultados.first['Produto'];
    final codBarras = _resultados.first['CodBarras'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          _buildProductSummaryCard(produtoNome, codBarras),
          const SizedBox(height: 32),
          _buildSectionHeader("DISPONIBILIDADE POR LOCAL"),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: _resultados.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = _resultados[index];
                return _buildStockResultCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSummaryCard(String nome, String cod) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: _abrirDetalhesProduto,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: _primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: _primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "EAN: $cod",
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStockResultCard(dynamic item) {
    final double qtd = (item['QuantidadeFinal'] as num).toDouble();
    final bool hasStock = qtd > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_rounded, color: hasStock ? Colors.redAccent : Colors.grey.shade300, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              item['EstoqueNome'].toString().toUpperCase(),
              style: TextStyle(fontWeight: FontWeight.w800, color: hasStock ? _primary : Colors.grey.shade400, fontSize: 13),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: hasStock ? _primary : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "${qtd.toInt()} un",
              style: TextStyle(color: hasStock ? Colors.white : Colors.grey.shade400, fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      children: [
        Container(width: 4, height: 16, decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF64748B), letterSpacing: 1.2)),
      ],
    );
  }
}
