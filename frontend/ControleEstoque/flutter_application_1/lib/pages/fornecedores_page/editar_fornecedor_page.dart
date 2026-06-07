import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/data/models/fornecedor.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/data/repositories/fornecedor_repository.dart';
import 'package:flutter_application_1/pages/fornecedores_page/criar_fornecedor_page.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:go_router/go_router.dart';

class EditarFornecedorPage extends StatefulWidget {
  final int idFornecedor;

  const EditarFornecedorPage({super.key, required this.idFornecedor});

  @override
  State<EditarFornecedorPage> createState() => _EditarFornecedorPageState();
}

class _EditarFornecedorPageState extends State<EditarFornecedorPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  late TextEditingController _cnpjController;
  final _repository = FornecedorRepository();
  bool _isInitialLoading = true;
  bool _isLoading = false;
  int _qtdComprasVinculadas = 0;
  final FocusNode _cnpjFocusNode = FocusNode();
  final FocusNode _nomeFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController();
    _cnpjController = TextEditingController();
    _carregarDados();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _cnpjController.dispose();
    _nomeFocusNode.dispose();
    _cnpjFocusNode.dispose();
    super.dispose();
  }

  Future<void> _confirmarDeletar() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _qtdComprasVinculadas > 0
              ? "Exclusão Bloqueada"
              : "Deletar Fornecedor",
        ),
        content: Text(
          _qtdComprasVinculadas > 0
              ? "Não é possível excluir este fornecedor pois ele possui $_qtdComprasVinculadas compra(s) vinculada(s). Para manter a integridade do sistema, você deve apenas editá-lo ou inativá-lo."
              : "Tem certeza que deseja deletar este fornecedor?",
        ),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text("OK")),
          if (_qtdComprasVinculadas == 0)
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                _deletar();
                context.pop();
              },
              child: const Text(
                "Deletar",
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _deletar() async {
    setState(() => _isLoading = true);
    try {
      await _repository.deleteFornecedor(widget.idFornecedor);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Fornecedor deletado com sucesso"),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
      throw HandleError.handleSimpleError(e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _salvar() async {
    setState(() => _isLoading = true);
    try {
      if (_formKey.currentState!.validate()) {
        final fornecedor = Fornecedor(
          idFornecedor: widget.idFornecedor,
          nome: _nomeController.text,
          cnpj: _cnpjController.text,
        );
        await _repository.updateFornecedor(widget.idFornecedor, fornecedor);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Fornecedor atualizado com sucesso"),
              backgroundColor: Colors.green,
            ),
          );
          context.pop();
        }
      }
    } catch (e) {
      if (!mounted) return;
      throw HandleError.handleSimpleError(e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _carregarDados() async {
    try {
      final response = await _repository.getFornecedorById(widget.idFornecedor);
      final compras = await CompraRepository().getComprasPorFornecedor(
        widget.idFornecedor,
      );

      if (response != null && mounted) {
        setState(() {
          _nomeController.text = response.nome;
          _cnpjController.text = response.cnpj;
          _qtdComprasVinculadas = compras.length;
          _isInitialLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erro ao carregar fornecedor: ${HandleError.handleSimpleError(e)}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Editar Fornecedor",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF101C31),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/fornecedores'),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _qtdComprasVinculadas > 0
                  ? Icons.lock_outline_rounded
                  : Icons.delete_outline_rounded,
              color: _qtdComprasVinculadas > 0
                  ? Colors.white70
                  : const Color(0xFFFFCCCC),
            ),
            onPressed: () => _confirmarDeletar(),
          ),
        ],
      ),

      body: Stack(
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF101C31),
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
                  const SizedBox(height: 16),
                  _buildFormCard(),
                  const SizedBox(height: 32),
                  _buildSaveButton(),

                  const SizedBox(height: 16),

                  if (_qtdComprasVinculadas > 0) _buildWarningBanner(),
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
          Text("DADOS DO FORNECEDOR"),
          const SizedBox(height: 20),

          TextFormField(
            initialValue: widget.idFornecedor.toString(),
            enabled: false,
            decoration: _inputDecoration(
              "ID do Fornecedor (Bloqueado)",
              Icons.fingerprint_rounded,
              "ID do Fornecedor",
            ),
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: _nomeController,
            focusNode: _nomeFocusNode,
            textInputAction: TextInputAction.next,

            decoration: _inputDecoration(
              "Nome",
              Icons.person_rounded,
              "Nome do Fornecedor",
            ),
            validator: (value) =>
                (value == null || value.isEmpty) ? "Informe o nome" : null,
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: _cnpjController,
            focusNode: _cnpjFocusNode,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _salvar(),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(14),
              CNPJInputFormatter(),
            ],
            decoration: _inputDecoration(
              "CNPJ",
              Icons.business_rounded,
              "CNPJ do Fornecedor",
            ),
            validator: (value) =>
                (value == null || value.isEmpty) ? "Informe o CNPJ" : null,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    String label,
    IconData icon,
    String hintText,
  ) {
    return InputDecoration(
      hintText: hintText,

      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF101C31), size: 20),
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
        borderSide: BorderSide(color: const Color(0xFF101C31), width: 2),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _salvar,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF101C31),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              )
            : const Text(
                "Salvar Alterações",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildWarningBanner() {
    const primaryBlue = Color(0xFF101C31);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC), // Fundo Slate bem clarinho
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Barra Lateral de Acento com a cor do App
              Container(width: 6, color: primaryBlue),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryBlue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.security_rounded,
                          color: primaryBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "INTEGRIDADE DE DADOS",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: primaryBlue,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Este fornecedor possui $_qtdComprasVinculadas compra(s) registrada(s). Para preservar o histórico do estoque, a exclusão automática não é recomendada e foi bloqueada.",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1E293B), // Navy/Slate escuro
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
