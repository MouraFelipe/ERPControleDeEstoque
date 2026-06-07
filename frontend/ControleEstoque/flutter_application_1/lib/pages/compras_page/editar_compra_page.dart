import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/compra.dart';
import 'package:flutter_application_1/data/models/fornecedor.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/data/repositories/fornecedor_repository.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/navigation/main_wrapper.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class EditarCompraPage extends StatefulWidget {
  final int idCompra;
  const EditarCompraPage({super.key, required this.idCompra});

  @override
  State<EditarCompraPage> createState() => _EditarCompraPageState();
}

class _EditarCompraPageState extends State<EditarCompraPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = CompraRepository();

  final Color accentColor = const Color(0xFF101C31);
  final Color primaryColor = const Color(0xFF0F172A);

  late TextEditingController _qtdController;
  late TextEditingController _dataController;
  late TextEditingController _fornecedorIdController;
  late TextEditingController _produtoIdController;
  late DateTime _dataSelecionada;

  String _produtoNome = "Carregando...";
  String _fornecedorNome = "Carregando...";

  bool _isLoading = false;
  bool _isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    _qtdController = TextEditingController();
    _dataController = TextEditingController();
    _fornecedorIdController = TextEditingController();
    _produtoIdController = TextEditingController();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final compra = await _repository.getCompraById(widget.idCompra);
    try {
      if (compra != null && mounted) {
        setState(() {
          _qtdController.text = compra.quantidade.toString();
          _fornecedorIdController.text = compra.idFornecedor.toString();
          _produtoIdController.text = compra.idProduto.toString();
          _produtoNome = compra.produtoDescricao ?? "N/A";
          _fornecedorNome = compra.fornecedorNome ?? "N/A";
          _dataSelecionada = compra.data;
          _dataController.text = DateFormat('dd/MM/yyyy').format(compra.data);
          _isInitialLoading = false;
        });
      }
    } catch (e) {
      _isInitialLoading = false;
      if (!mounted) return;
      throw HandleError.handleSimpleError(e);
    }
  }

  void _abrirSeletorInformacoes({required String tipo}) async {
    final bool isProduto = tipo.toLowerCase() == "produto";
    final itens = isProduto
        ? await ProdutoRepository().getProdutos()
        : await FornecedorRepository().getAllFornecedores();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildPickerModal(
        titulo: "Selecionar $tipo",
        itens: itens,
        labelTitle: (item) =>
            isProduto ? (item as Produto).descricao : (item as Fornecedor).nome,
        labelSubtitle: (item) => isProduto
            ? "Cód: ${(item as Produto).codBarras}"
            : "CNPJ: ${(item as Fornecedor).cnpj}",
        onSelect: (item) {
          setState(() {
            if (isProduto) {
              final p = item as Produto;
              _produtoIdController.text = p.idProduto.toString();
              _produtoNome = p.descricao;
            } else {
              final f = item as Fornecedor;
              _fornecedorIdController.text = f.idFornecedor.toString();
              _fornecedorNome = f.nome;
            }
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _selecionarData() async {
    final DateTime? picking = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picking != null && picking != _dataSelecionada) {
      setState(() {
        _dataSelecionada = picking;
        _dataController.text = DateFormat('dd/MM/yyyy').format(picking);
      });
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final idProduto = int.tryParse(_produtoIdController.text);
    final idFornecedor = int.tryParse(_fornecedorIdController.text);
    final quantidade = int.tryParse(_qtdController.text);

    if (idProduto == null || idFornecedor == null || quantidade == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Preencha todos os campos corretamente."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final compraAtualizada = Compra(
      idCompra: widget.idCompra,
      idProduto: idProduto,
      idFornecedor: idFornecedor,
      quantidade: quantidade,
      data: _dataSelecionada,
    );

    try {
      final sucesso = await _repository.updateCompra(compraAtualizada);
      if (sucesso && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Compra atualizada com sucesso!"),
            backgroundColor: Colors.green,
          ),
        );
        refreshNotifier.value++;
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erro ao atualizar: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _qtdController.dispose();
    _dataController.dispose();
    _fornecedorIdController.dispose();
    _produtoIdController.dispose();
    super.dispose();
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
        centerTitle: true,
        title: const Text(
          "Editar Compra",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/compras'),
        ),
        backgroundColor: accentColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildFormCard(),
                  const SizedBox(height: 32),
                  _buildSaveButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          _buildFieldHeader("DADOS DA COMPRA"),
          const SizedBox(height: 20),

          TextFormField(
            initialValue: widget.idCompra.toString(),
            enabled: false,
            decoration: _inputDecoration(
              "ID da Compra (Bloqueado)",
              Icons.fingerprint_rounded,
            ),
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: _qtdController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration(
              "Quantidade",
              Icons.add_shopping_cart_rounded,
            ),
            validator: (value) => (value == null || value.isEmpty)
                ? "Informe a quantidade"
                : null,
          ),

          const SizedBox(height: 20),

          // Seletor de Fornecedor (Visual apenas por enquanto, simulando mesma lógica)
          InkWell(
            onTap: () => _abrirSeletorInformacoes(tipo: "Fornecedor"),
            borderRadius: BorderRadius.circular(12),
            child: _buildReadField(
              "Fornecedor",
              _fornecedorNome,
              Icons.store_rounded,
            ),
          ),

          const SizedBox(height: 20),

          // Seletor de Produto Real
          InkWell(
            onTap: () => _abrirSeletorInformacoes(tipo: "Produto"),
            borderRadius: BorderRadius.circular(12),
            child: _buildReadField(
              "Produto",
              _produtoNome,
              Icons.inventory_2_rounded,
            ),
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: _dataController,
            readOnly: true,
            onTap: _selecionarData,
            decoration: _inputDecoration(
              "Data da Compra",
              Icons.calendar_today_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldHeader(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: primaryColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: accentColor, size: 20),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accentColor, width: 2),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }

  // Novo: Componente para campos de apenas "Leitura/Seleção"
  Widget _buildReadField(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
              ),
              Text(
                value,
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const Spacer(),
          const Icon(Icons.keyboard_arrow_right_rounded, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _salvar,
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: accentColor.withOpacity(0.4),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                "SALVAR ALTERAÇÕES",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
      ),
    );
  }

  // Widget Genérico de Modal de Seleção
  Widget _buildPickerModal({
    required String titulo,
    required List<dynamic> itens,
    required String Function(dynamic) labelTitle,
    required String Function(dynamic) labelSubtitle,
    required Function(dynamic) onSelect,
  }) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              titulo,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: itens.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1, color: Colors.grey.shade100),
              itemBuilder: (context, index) {
                final item = itens[index];
                return ListTile(
                  title: Text(
                    labelTitle(item),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(labelSubtitle(item)),
                  onTap: () => onSelect(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
