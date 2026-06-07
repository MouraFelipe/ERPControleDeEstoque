import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/navigation/main_wrapper.dart';
import 'package:flutter_application_1/widgets/barcode_scanner_widget.dart';
import 'package:go_router/go_router.dart';

class EditarProdutoPage extends StatefulWidget {
  final int idProduto;
  const EditarProdutoPage({super.key, required this.idProduto});

  @override
  State<EditarProdutoPage> createState() => _EditarProdutoPageState();
}

class _EditarProdutoPageState extends State<EditarProdutoPage> {
  final _formKey = GlobalKey<FormState>();
  final _controllerDescricaoProduto = TextEditingController();
  final _controllerCodBarras = TextEditingController();
  final _repository = ProdutoRepository();
  final _compraRepository = CompraRepository();

  bool _isInitialLoading = true;
  bool _isLoading = false;
  bool _isLocked = false;
  String _lockReason = "";
  int _qtdCompras = 0;

  final Color accentColor = const Color(0xFF101C31);

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  @override
  void dispose() {
    _controllerDescricaoProduto.dispose();
    _controllerCodBarras.dispose();
    super.dispose();
  }

  Future<void> _carregarDados() async {
    try {
      final produto = await _repository.getProdutoById(widget.idProduto);

      if (produto != null && mounted) {
        setState(() {
          _controllerDescricaoProduto.text = produto.descricao;
          _controllerCodBarras.text = produto.codBarras;
        });

        // Verificações de bloqueio: Compras e Movimentações
        final resultados = await Future.wait([
          _compraRepository.getComprasPorProduto(widget.idProduto),
          _repository.getMovimentacoesRecentes(widget.idProduto),
        ]);

        final compras = resultados[0] as List<dynamic>;
        final movs = resultados[1] as List<dynamic>;

        if (mounted) {
          setState(() {
            _qtdCompras = compras.length;
            if (compras.isNotEmpty) {
              _isLocked = true;
              _lockReason = "Este produto possui $maxCompras compra(s) vinculada(s).";
            } else if (movs.isNotEmpty) {
              _isLocked = true;
              _lockReason = "Este produto possui histórico de movimentações.";
            } else {
              _isLocked = false;
              _lockReason = "";
            }
            _isInitialLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isInitialLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isInitialLoading = false);
      debugPrint("Erro ao carregar dados do produto: $e");
    }
  }

  // Helper para facilitar a leitura da variável compras no texto
  get maxCompras => _qtdCompras;

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final produto = Produto(
        idProduto: widget.idProduto,
        codBarras: _controllerCodBarras.text,
        descricao: _controllerDescricaoProduto.text,
      );
      await _repository.updateProduto(produto);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Produto atualizado com sucesso!"),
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
          content: Text("Erro ao atualizar produto: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmarDeletar() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isLocked ? "Exclusão Bloqueada" : "Deletar Produto"),
        content: Text(
          _isLocked
              ? "$_lockReason Para manter a integridade do sistema, você deve apenas editá-lo."
              : "Tem certeza que deseja deletar este produto?",
        ),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text("OK")),
          if (!_isLocked)
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await _deletar();
                if (context.mounted) {
                  refreshNotifier.value++;
                  context.go("/produtos");
                }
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
      await _repository.deleteProduto(widget.idProduto);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Produto deletado com sucesso"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erro ao deletar produto: $e"),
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
        title: const Text(
          "Editar Produto",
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
        actions: [
          IconButton(
            icon: Icon(
              _isLocked ? Icons.lock_outline_rounded : Icons.delete_outline_rounded,
              color: _isLocked ? Colors.white70 : const Color(0xFFFFCCCC),
            ),
            onPressed: _confirmarDeletar,
          ),
        ],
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
                  if (_isLocked) ...[
                    const SizedBox(height: 16),
                    _buildWarningBanner(),
                  ],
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
          TextFormField(
            initialValue: widget.idProduto.toString(),
            enabled: false,
            decoration: _inputDecoration(
              "ID do Produto (Bloqueado)",
              Icons.fingerprint_rounded,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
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
          const SizedBox(height: 20),
          TextFormField(
            controller: _controllerCodBarras,
            decoration: _inputDecoration(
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
              return null;
            },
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
      child: ElevatedButton(
        onPressed: _isLoading ? null : _salvar,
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
                "SALVAR ALTERAÇÕES",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildWarningBanner() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(width: 6, color: accentColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.security_rounded,
                          color: accentColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "INTEGRIDADE DE DADOS",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: accentColor,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "$_lockReason Para preservar a integridade dos dados e o histórico do sistema, a exclusão automática foi bloqueada.",
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1E293B),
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

  Widget _buildPreviewCard() {
    String desc = _controllerDescricaoProduto.text.isEmpty ? "Nome do Produto" : _controllerDescricaoProduto.text;
    String code = _controllerCodBarras.text.isEmpty ? "SKU-00000" : _controllerCodBarras.text;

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
