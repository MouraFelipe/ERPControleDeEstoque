import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/widgets/barcode_scanner_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_application_1/navigation/main_wrapper.dart';

class CriarNovoProduto extends StatefulWidget {
  const CriarNovoProduto({super.key});

  @override
  State<CriarNovoProduto> createState() => _CriarNovoProdutoState();
}

class _CriarNovoProdutoState extends State<CriarNovoProduto> {
  final _controllerDescricaoProduto = TextEditingController();
  final _controllerCodBarras = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final Color accentColor = const Color(0xFF101C31);

  @override
  void initState() {
    super.initState();
    _controllerDescricaoProduto.addListener(() => setState(() {}));
    _controllerCodBarras.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controllerDescricaoProduto.dispose();
    _controllerCodBarras.dispose();
    super.dispose();
  }

  Future<void> _cadastrarProduto(Produto produto) async {
    try {
      setState(() => _isLoading = true);
      await ProdutoRepository().createProduto(produto);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Produto cadastrado com sucesso!"),
            backgroundColor: Colors.green,
          ),
        );
        refreshNotifier.value++;
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erro ao cadastrar produto: $e"),
          backgroundColor: Colors.red,
        ),
      );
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
        setState(() {
          _controllerCodBarras.text = res;
        });
      }
    } catch (e) {
      debugPrint("Erro ao escanear: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Cadastrar Produto",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: accentColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            context.canPop() ? context.pop() : context.go("/produtos");
          },
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: 120,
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
                  _buildPreviewCard(),
                  const SizedBox(height: 24),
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
          _buildSectionHeader("Informações do Produto"),
          const SizedBox(height: 24),

          Semantics(
            identifier: 'produto-descricao',
            child: TextFormField(
              controller: _controllerDescricaoProduto,
              decoration: _inputDecoration(
                "Descrição do Produto",
                Icons.description_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor, informe a descrição.';
                }
                return null;
              },
            ),
          ),

          const SizedBox(height: 20),

          Semantics(
            identifier: 'produto-codigo-barras',
            child: TextFormField(
              maxLength: 13,

              controller: _controllerCodBarras,
              decoration:
                  _inputDecoration(
                    "Código de Barras",
                    Icons.qr_code_rounded,
                  ).copyWith(
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F0FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: InkWell(
                        onTap: _escanearCodigoDeBarras,
                        borderRadius: BorderRadius.circular(8),
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.qr_code_scanner_rounded,
                            color: Color(0xFF101C31),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor, informe o código de barras.';
                }
                final cleaned = value.trim();
                // Aceita EAN-8 (8 dígitos), EAN-13 (13 dígitos) ou código interno alfanumérico
                final isNumericEan = RegExp(r'^\d{8}$|^\d{13}$').hasMatch(cleaned);
                final isAlphanumeric = RegExp(r'^[a-zA-Z0-9\-]{1,13}$').hasMatch(cleaned);
                if (!isNumericEan && !isAlphanumeric) {
                  return 'Use EAN-8 (8 dígitos), EAN-13 (13 dígitos) ou código alfanumérico';
                }
                return null;
              },
            ),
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
            color: accentColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: TextStyle(
            color: accentColor,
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

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Semantics(
        identifier: 'produto-salvar',
        child: ElevatedButton(
          onPressed: _isLoading
              ? null
              : () async {
                  if (_formKey.currentState!.validate()) {
                    final produto = Produto(
                      idProduto: 0,
                      codBarras: _controllerCodBarras.text,
                      descricao: _controllerDescricaoProduto.text,
                    );
                    await _cadastrarProduto(produto);
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text(
                  "SALVAR PRODUTO",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildPreviewCard() {
    String desc = _controllerDescricaoProduto.text.isEmpty
        ? "Nome do Produto"
        : _controllerDescricaoProduto.text;
    String code = _controllerCodBarras.text.isEmpty
        ? "SKU-00000"
        : _controllerCodBarras.text;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF101C31), Color(0xFF0044BB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF101C31).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "PRÉ-VISUALIZAÇÃO",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  desc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.qr_code,
                      size: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      code,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
