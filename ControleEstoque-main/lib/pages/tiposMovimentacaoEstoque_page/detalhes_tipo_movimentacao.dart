import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/movimentacao_estoque_view_model.dart';
import 'package:flutter_application_1/data/repositories/tipo_movimentacao_estoque_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class DetalhesTipoMovimentacaoPage extends StatefulWidget {
  final int idTipo;
  const DetalhesTipoMovimentacaoPage({super.key, required this.idTipo});

  @override
  State<DetalhesTipoMovimentacaoPage> createState() =>
      _DetalhesTipoMovimentacaoPageState();
}

class _DetalhesTipoMovimentacaoPageState
    extends State<DetalhesTipoMovimentacaoPage> {
  final _repository = TipoMovimentacaoEstoqueRepository();

  bool _isInitialLoading = true;
  int _qtdMovimentacoesVinculadas = 0;
  String _descricao = '';

  final Color primaryColor = const Color(0xFF101C31);

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    try {
      final tipo = await _repository.getTipoById(widget.idTipo);
      final qtd = await _repository.getQuantidadeMovimentacoes(widget.idTipo);

      if (mounted) {
        setState(() {
          _descricao = tipo.descricao;
          _qtdMovimentacoesVinculadas = qtd;
          _isInitialLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
        print(e.toString());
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/tiposMovimentacaoEstoque'),
        ),
        centerTitle: true,
        title: const Text(
          "Detalhes do Tipo",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () async {
              await context.push('/tiposMovimentacaoEstoque/editar/${widget.idTipo}');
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
        color: primaryColor,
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
                    _buildFieldHeader("Movimentações Deste Tipo"),
                    const SizedBox(height: 16),
                    _buildMovementsList(),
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
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: const BorderRadius.only(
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
            child: const Icon(Icons.sync_alt_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            _descricao.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'ID DO TIPO: #${widget.idTipo.toString().padLeft(4, '0')}',
            style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIs() {
    return Container(
      width: double.infinity,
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
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.list_alt_rounded, color: Color(0xFF10B981), size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            _qtdMovimentacoesVinculadas.toString(),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
            ),
          ),
          Text(
            "Movimentações Vinculadas",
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

  Widget _buildMovementsList() {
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
      child: FutureBuilder<List<MovimentacaoEstoqueViewModel>>(
        future: _repository.getMovimentacoesPorTipo(widget.idTipo),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Center(child: Text("Erro ao carregar: ${snapshot.error}")),
            );
          }

          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: Text("Nenhuma movimentação registrada")),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, indent: 70, endIndent: 20, color: Color(0xFFF1F5F9)),
            itemBuilder: (context, index) => _buildMovementCard(list[index]),
          );
        },
      ),
    );
  }

  Widget _buildMovementCard(MovimentacaoEstoqueViewModel mov) {
    bool isEntrada =
        mov.tipoMovimentacao.toLowerCase().contains("entrada") ||
        mov.tipoMovimentacao.toLowerCase().contains("compra");
    Color color = isEntrada ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isEntrada ? Icons.add_rounded : Icons.remove_rounded,
          color: color,
          size: 20,
        ),
      ),
      title: Text(
        mov.produtoNome.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF1E293B)),
      ),
      subtitle: Text(
        "${mov.estoqueNome} • ${DateFormat('dd/MM HH:mm').format(mov.dataMovimentacao)}",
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
              fontSize: 15,
              color: color,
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
      onTap: () => context.push('/movimentacoesEstoque/detalhes/${mov.idMovimentacaoEstoque}'),
    );
  }
}
