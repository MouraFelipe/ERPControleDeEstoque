import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/data/repositories/fornecedor_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application_1/utils/handleError.dart';

class DetalhesFornecedorPage extends StatefulWidget {
  final int idFornecedor;

  const DetalhesFornecedorPage({super.key, required this.idFornecedor});

  @override
  State<DetalhesFornecedorPage> createState() => _DetalhesFornecedorPageState();
}

class _DetalhesFornecedorPageState extends State<DetalhesFornecedorPage> {
  final _repository = FornecedorRepository();
  bool _isInitialLoading = true;

  String _nome = '';
  String _cnpj = '';
  List<CompraViewModel> _comprasList = [];
  int _totalItensComprados = 0;

  final Color primaryColor = const Color(0xFF101C31);

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    try {
      final response = await _repository.getFornecedorById(widget.idFornecedor);
      final compras = await CompraRepository().getComprasPorFornecedor(
        widget.idFornecedor,
      );

      if (response != null && mounted) {
        int totalItens = 0;
        for (var c in compras) {
          totalItens += c.quantidade;
        }

        setState(() {
          _nome = response.nome;
          _cnpj = response.cnpj;
          _comprasList = compras;
          _totalItensComprados = totalItens;
          _isInitialLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(HandleError.handleSimpleError(e)),
            backgroundColor: Colors.red,
          ),
        );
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
            color: primaryColor,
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
      return Scaffold(
        backgroundColor: Colors.white,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/fornecedores'),
        ),
        centerTitle: true,
        title: const Text(
          "Detalhes do Fornecedor",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () async {
              await context.push('/fornecedores/editar/${widget.idFornecedor}');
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
                    _buildFieldHeader("Histórico de Compras"),
                    const SizedBox(height: 16),
                    _buildComprasList(),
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
            child: const Icon(Icons.business_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            _nome.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'CNPJ: $_cnpj',
            style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'ID: #${widget.idFornecedor.toString().padLeft(4, '0')}',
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
          child: _kpiCard("Compras Registradas", _comprasList.length.toString(), Icons.shopping_cart_rounded, const Color(0xFF6366F1)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _kpiCard("Itens Adquiridos", _totalItensComprados.toString(), Icons.inventory_2_rounded, const Color(0xFF10B981)),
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
              color: color.withOpacity(0.1),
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

  Widget _buildComprasList() {
    if (_comprasList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: const Center(
          child: Text(
            "Nenhuma compra registrada.",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }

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
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _comprasList.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, indent: 70, endIndent: 20, color: Color(0xFFF1F5F9)),
        itemBuilder: (context, index) {
          final compra = _comprasList[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF101C31).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_rounded,
                color: Color(0xFF101C31),
                size: 20,
              ),
            ),
            title: Text(
              compra.produtoDescricao?.toUpperCase() ?? "PRODUTO DESCONHECIDO",
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1E293B)),
            ),
            subtitle: Text(
              DateFormat('dd/MM/yyyy · HH:mm').format(compra.data),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8)),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "+ ${compra.quantidade} un.",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: Color(0xFF10B981),
                  ),
                ),
                Text(
                  "ID: #${compra.idCompra}",
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            onTap: () => context.push('/compras/detalhes/${compra.idCompra}'),
          );
        },
      ),
    );
  }
}
