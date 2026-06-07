import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/tipo_estoque.dart';
import 'package:flutter_application_1/data/repositories/tipo_estoque.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_application_1/data/models/viewModels/estoque_view_model.dart';
import 'package:flutter_application_1/data/repositories/movimentacao_estoque_repository.dart';
import 'package:flutter_application_1/data/models/viewModels/movimentacao_estoque_view_model.dart';
import 'package:intl/intl.dart';

class DetalhesTipoEstoquePage extends StatefulWidget {
  final int idTipoEstoque;
  const DetalhesTipoEstoquePage({super.key, required this.idTipoEstoque});

  @override
  State<DetalhesTipoEstoquePage> createState() => _DetalhesTipoEstoquePageState();
}

class _DetalhesTipoEstoquePageState extends State<DetalhesTipoEstoquePage> {
  final _repository = TipoEstoqueRepository();
  bool _isInitialLoading = true;
  
  String _descricao = '';
  int _qtdMovimentacoes = 0;
  int _qtdEstoquesVinculados = 0;
  List<EstoqueViewModel> _estoquesVinculadosList = [];
  List<MovimentacaoEstoqueViewModel> _movimentacoesList = [];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    try {
      final response = await _repository.getTipoEstoqueById(
        widget.idTipoEstoque,
      );
      final qtd = await _repository.getQuantidadeMovimentacoes(
        widget.idTipoEstoque,
      );

      final estoqueRepo = EstoqueRepository();
      final estoques = await estoqueRepo.getEstoques();
      final vinculados = estoques
          .where((e) => e.idTipoEstoque == widget.idTipoEstoque)
          .toList();

      final movRepo = MovimentacaoEstoqueRepository();
      final allMovs = await movRepo.getAllMovimentacoes();
      final movsFiltradas = allMovs
          .where((m) => m.tipoEstoqueNome.toLowerCase() == response.descricao.toLowerCase())
          .toList();

      if (mounted) {
        setState(() {
          _descricao = response.descricao;
          _qtdMovimentacoes = qtd;
          _qtdEstoquesVinculados = vinculados.length;
          _estoquesVinculadosList = vinculados;
          _movimentacoesList = movsFiltradas;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(HandleError.handleSimpleError(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isInitialLoading = false);
      }
    }
  }

  Widget _buildFieldHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFF101C31),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Detalhes do Tipo de Estoque', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF101C31),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          onPressed: () => (context.canPop()) ? context.pop() : context.go('/tiposEstoque'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await context.push('/tiposEstoque/editar/${widget.idTipoEstoque}');
              if (mounted) _carregarDados();
            },
            icon: const Icon(Icons.edit_note_rounded, size: 28),
            tooltip: "Editar Dados Gerais",
            color: Colors.white,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _carregarDados,
        color: const Color(0xFF101C31),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldHeader("Métricas"),
                    const SizedBox(height: 16),
                    _buildKPIs(),
                    const SizedBox(height: 32),
                    ...[
                      _buildFieldHeader("Locais Vinculados"),
                      const SizedBox(height: 16),
                      _buildEstoquesList(),
                      const SizedBox(height: 32),
                    ],
                    ...[
                      _buildFieldHeader("Movimentações deste Tipo"),
                      const SizedBox(height: 16),
                      _buildMovimentacoesList(),
                      const SizedBox(height: 32),
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
      decoration: const BoxDecoration(
        color: Color(0xFF101C31),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.category_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            _descricao.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'ID DO TIPO: #${widget.idTipoEstoque.toString().padLeft(4, '0')}',
            style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIs() {
    return Row(
      children: [
        Expanded(
          child: _kpiCard("Locais Vinculados", _qtdEstoquesVinculados.toString(), Icons.warehouse_rounded, const Color(0xFF6366F1)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _kpiCard("Movimentações", _qtdMovimentacoes.toString(), Icons.sync_alt_rounded, const Color(0xFF10B981)),
        ),
      ],
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 15,
            offset: Offset(0, 8),
          )
        ],
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade500,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstoquesList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: _estoquesVinculadosList.isEmpty
            ? [
                _buildEmptyState(
                  icon: Icons.warehouse_outlined,
                  message: "Nenhum local vinculado a este tipo de estoque.",
                ),
              ]
            : List.generate(_estoquesVinculadosList.length, (index) {
          final estoque = _estoquesVinculadosList[index];
          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.warehouse_rounded, color: Color(0xFF101C31), size: 20),
                ),
                title: Text(
                  estoque.descricao.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1E293B)),
                ),
                subtitle: Text(
                  'ID: #${estoque.idEstoque.toString().padLeft(3, '0')}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF64748B)),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFFCBD5E1)),
                onTap: () => context.push('/estoque/detalhes/${estoque.idEstoque}'),
              ),
              if (index < _estoquesVinculadosList.length - 1)
                const Divider(height: 1, indent: 70, endIndent: 20, color: Color(0xFFF1F5F9)),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildMovimentacoesList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: _movimentacoesList.isEmpty
            ? [
                _buildEmptyState(
                  icon: Icons.sync_alt_outlined,
                  message: "Nenhuma movimentacao registrada para este tipo.",
                ),
              ]
            : List.generate(_movimentacoesList.length, (index) {
          final mov = _movimentacoesList[index];
          bool isEntrada = mov.tipoMovimentacao.toLowerCase().contains('entrada') ||
              mov.tipoMovimentacao.toLowerCase().contains('compra');

          return Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444)).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isEntrada ? Icons.add_rounded : Icons.remove_rounded,
                    color: isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    size: 20,
                  ),
                ),
                title: Text(
                  mov.produtoNome.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF1E293B)),
                ),
                subtitle: Text(
                  DateFormat('dd/MM · HH:mm').format(mov.dataMovimentacao),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8)),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "${isEntrada ? '+' : '-'} ${mov.quantidade.toInt()}",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      mov.tipoMovimentacao.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF64748B),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (index < _movimentacoesList.length - 1)
                const Divider(height: 1, indent: 70, endIndent: 20, color: Color(0xFFF1F5F9)),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 42, color: const Color(0xFFCBD5E1)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
