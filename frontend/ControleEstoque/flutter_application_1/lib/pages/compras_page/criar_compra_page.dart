import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/data/models/compra.dart';
import 'package:flutter_application_1/data/models/pesquisa.dart';
import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
import 'package:flutter_application_1/data/repositories/compra_repository.dart';
import 'package:flutter_application_1/data/repositories/fornecedor_repository.dart';
import 'package:flutter_application_1/data/repositories/funcionario_repository.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:flutter_application_1/data/models/funcionario.dart';
import 'package:flutter_application_1/navigation/main_wrapper.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CriarCompraPage extends StatefulWidget {
  const CriarCompraPage({super.key});

  @override
  State<CriarCompraPage> createState() => _CriarCompraPageState();
}

class _CriarCompraPageState extends State<CriarCompraPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = CompraRepository();
  final _quantidadeController = TextEditingController();
  bool _isSmartMode = true;
  bool _isLoading = false;
  bool _isInitialLoading = true;
  int? _idProdutoSelecionado;
  int? _idFornecedorSelecionado;

  List<dynamic> _produtos = [];
  List<dynamic> _fornecedores = [];

  int? _idFuncionarioLogado;

  final Color accentColor = const Color(0xFF101C31);

  @override
  void initState() {
    super.initState();
    _carregarDependentes();
  }

  Future<void> _carregarDependentes() async {
    try {
      final resProdutos = await ProdutoRepository().getProdutos();
      final resFornecedores = await FornecedorRepository().getAllFornecedores();

      if (mounted) {
        setState(() {
          _produtos = resProdutos;
          _fornecedores = resFornecedores;
          _isInitialLoading = false;
        });
      }

      try {
        final prefs = await SharedPreferences.getInstance();
        final userEmail = prefs.getString('UserLogin') ?? '';
        if (userEmail.isNotEmpty) {
          final loggedUser = await FuncionarioRepository()
              .getFuncionariosByEmail(userEmail);
          if (mounted && loggedUser != null) {
            setState(() {
              _idFuncionarioLogado = loggedUser.idFuncionario;
            });
          }
        }
      } catch (e) {
        debugPrint("Erro ao buscar usuário logado (usará ID default): $e");
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isInitialLoading = false);
        HandleError.handleSimpleError(e);
      }
    }
  }

  Future<int?> _showAuthBottomSheet() async {
    final emailController = TextEditingController();
    final senhaController = TextEditingController();
    bool isAuthLoading = false;
    final _authFormKey = GlobalKey<FormState>();
    String? modalErrorMessage;

    return await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 32,
            left: 24,
            right: 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Form(
            key: _authFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                const Icon(
                  Icons.security_rounded,
                  color: Color(0xFF101C31),
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  "Autenticação do Gestor",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Um gestor deve validar esta operação inteligente.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blueGrey, fontSize: 13),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: emailController,
                  decoration: _inputDecoration(
                    "E-mail do Gestor",
                    Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value != null && value.isEmpty)
                      return "Informe o e-mail";

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: senhaController,
                  obscureText: true,
                  decoration: _inputDecoration("Senha", Icons.lock_outline),
                  validator: (v) => v!.isEmpty ? "Informe a senha" : null,
                ),
                // ..[] - if ternário para mostrar mensagem de erro, engloba os blocos seguintes em uma única expressão para evitar repetição de código
                if (modalErrorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            modalErrorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isAuthLoading
                        ? null
                        : () async {
                            if (!_authFormKey.currentState!.validate()) return;
                            setModalState(() {
                              isAuthLoading = true;
                              modalErrorMessage = null;
                            });
                            try {
                              final gestor = await AuthRepository()
                                  .validarCredenciais(
                                    emailController.text,
                                    senhaController.text,
                                  );
                              if (context.mounted)
                                Navigator.pop(context, gestor.idFuncionario);
                            } catch (e) {
                              setModalState(() {
                                isAuthLoading = false;
                                modalErrorMessage =
                                    HandleError.handleSimpleError(e);
                              });
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF101C31),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: isAuthLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "AUTENTICAR E FINALIZAR",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_idProdutoSelecionado == null || _idFornecedorSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecione o produto e o fornecedor")),
      );
      return;
    }

    int? idAutenticador;
    if (_isSmartMode) {
      idAutenticador = await _showAuthBottomSheet();
      if (idAutenticador == null) return;
    }

    setState(() => _isLoading = true);

    try {
      bool sucesso = false;

      if (_isSmartMode) {
        final solicitacao = SolicitacaoCompra(
          idFornecedor: _idFornecedorSelecionado!,
          idProduto: _idProdutoSelecionado!,
          idFuncionarioSolicitador: _idFuncionarioLogado ?? 1,
          idFuncionarioAutenticador: idAutenticador!,
          quantidade: int.parse(_quantidadeController.text),
          data: DateTime.now(),
        );
        sucesso = await _repository.createCompraInteligente(solicitacao);
      } else {
        final novaCompra = Compra(
          idCompra: 0,
          idProduto: _idProdutoSelecionado!,
          idFornecedor: _idFornecedorSelecionado!,
          quantidade: int.parse(_quantidadeController.text),
          data: DateTime.now(),
        );
        sucesso = await _repository.createCompra(novaCompra);
      }

      if (sucesso && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isSmartMode
                  ? "Compra e Entrada de Estoque realizadas com sucesso!"
                  : "Compra registrada com sucesso!",
            ),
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
            content: Text(HandleError.handleSimpleError(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Nova Compra",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: accentColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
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
                  _buildModeSelector(),
                  const SizedBox(height: 20),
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

  Widget _buildModeSelector() {
    return Row(
      children: [
        Expanded(
          child: _modeCard(
            title: "Simples",
            subtitle: "Apenas registro",
            icon: Icons.receipt_long_rounded,
            isSelected: !_isSmartMode,
            onTap: () => setState(() => _isSmartMode = false),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _modeCard(
            title: "Inteligente",
            subtitle: "Compra + Estoque",
            icon: Icons.auto_awesome_rounded,
            isSelected: _isSmartMode,
            onTap: () => setState(() => _isSmartMode = true),
          ),
        ),
      ],
    );
  }

  Widget _modeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accentColor : Colors.black54,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? accentColor : Colors.black54,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? accentColor : Colors.black54,
                fontSize: 16,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: isSelected ? Colors.grey : Colors.black54,
                fontSize: 10,
              ),
            ),
          ],
        ),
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
          _buildFieldHeader("Detalhes da Transação/Compra"),
          const SizedBox(height: 24),

          // Seletor de Produto
          InkWell(
            onTap: () => _abrirSeletor(
              titulo: "Selecionar Produto",
              itens: _produtos
                  .map((p) => {"id": p.idProduto, "nome": p.descricao})
                  .toList(),
              aoSelecionar: (id) => setState(() => _idProdutoSelecionado = id),
              idSelecionado: _idProdutoSelecionado,
            ),
            child: IgnorePointer(
              child: TextFormField(
                decoration:
                    _inputDecoration(
                      "Produto",
                      Icons.inventory_2_rounded,
                    ).copyWith(
                      suffixIcon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 30,
                      ),
                    ),
                controller: TextEditingController(
                  text: (() {
                    if (_idProdutoSelecionado == null) return "";
                    var achado = _produtos.where(
                      (p) => p.idProduto == _idProdutoSelecionado,
                    );
                    return achado.isNotEmpty ? achado.first.descricao : "";
                  })(),
                ),
                validator: (val) => _idProdutoSelecionado == null
                    ? "Selecione um produto"
                    : null,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Seletor de Fornecedor
          InkWell(
            onTap: () => _abrirSeletor(
              titulo: "Selecionar Fornecedor",
              itens: _fornecedores
                  .map(
                    (f) => {
                      "id": f.idFornecedor,
                      "nome": f.nome,
                      "subtitulo": "CNPJ: ${f.cnpj}",
                    },
                  )
                  .toList(),
              aoSelecionar: (id) =>
                  setState(() => _idFornecedorSelecionado = id),
              idSelecionado: _idFornecedorSelecionado,
            ),
            child: IgnorePointer(
              child: TextFormField(
                decoration: _inputDecoration("Fornecedor", Icons.store_rounded)
                    .copyWith(
                      suffixIcon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 30,
                      ),
                    ),
                controller: TextEditingController(
                  text: (() {
                    if (_idFornecedorSelecionado == null) return "";
                    var achado = _fornecedores.where(
                      (f) => f.idFornecedor == _idFornecedorSelecionado,
                    );
                    return achado.isNotEmpty ? achado.first.nome : "";
                  })(),
                ),
                validator: (val) => _idFornecedorSelecionado == null
                    ? "Selecione um fornecedor"
                    : null,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Quantidade
          TextFormField(
            controller: _quantidadeController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _inputDecoration(
              "Quantidade",
              Icons.add_shopping_cart_rounded,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return "Informe a quantidade";
              final parsed = double.tryParse(value);
              if (parsed == null || parsed <= 0) {
                return "A quantidade deve ser maior que 0";
              }
              return null;
            },
          ),

          if (_isSmartMode) ...[
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
            _buildFieldHeader("Entrada Automática"),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: accentColor, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "A entrada de estoque será processada automaticamente no Estoque Principal.",
                      style: TextStyle(fontSize: 11, color: accentColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _abrirSeletor({
    required String titulo,
    required List<Map<String, dynamic>> itens,
    required Function(int) aoSelecionar,
    int? idSelecionado,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                titulo,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: itens.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = itens[index];
                  final isSelected = item['id'] == idSelecionado;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    title: Text(
                      item['nome'],
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected ? accentColor : Colors.black87,
                      ),
                    ),
                    subtitle: item['subtitulo'] != null
                        ? Text(
                            item['subtitulo'],
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? accentColor.withOpacity(0.7)
                                  : Colors.grey.shade600,
                            ),
                          )
                        : null,
                    trailing: isSelected
                        ? Icon(Icons.check_circle_rounded, color: accentColor)
                        : null,
                    onTap: () {
                      aoSelecionar(item['id']);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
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
            ? const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              )
            : Text(
                _isSmartMode ? "FINALIZAR E DAR ENTRADA" : "REGISTRAR COMPRA",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
