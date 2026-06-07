import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/produto.dart';
import 'package:flutter_application_1/data/models/funcionario.dart';
import 'package:flutter_application_1/data/models/viewModels/estoque_view_model.dart';
import 'package:flutter_application_1/data/models/tipo_movimentacao_estoque.dart';
import 'package:flutter_application_1/data/models/movimentacao_estoque.dart';
import 'package:flutter_application_1/data/repositories/produto_repository.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:flutter_application_1/data/repositories/funcionario_repository.dart';
import 'package:flutter_application_1/data/repositories/tipo_movimentacao_estoque_repository.dart';
import 'package:flutter_application_1/data/repositories/movimentacao_estoque_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/pages/movimentacoesEstoque_page/widgets/autenticacao_gestor_bottom_sheet.dart';
import 'package:flutter_application_1/pages/movimentacoesEstoque_page/widgets/seletor_bottom_sheet.dart';

class CriarMovimentacaoPage extends StatefulWidget {
  const CriarMovimentacaoPage({super.key});

  @override
  State<CriarMovimentacaoPage> createState() => _CriarMovimentacaoPageState();
}

class _CriarMovimentacaoPageState extends State<CriarMovimentacaoPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = MovimentacaoEstoqueRepository();

  bool _isLoadingData = true;
  bool _isSaving = false;

  // Listas para os dropdowns
  List<Produto> _produtos = [];
  List<EstoqueViewModel> _estoques = [];
  List<TipoMovimentacaoEstoque> _tiposMovimentacao = [];

  // Valores selecionados
  String _tipoOperacao = 'Venda'; // Venda, Descarte, Transferência, Genérica
  int? _idProduto;
  int? _idEstoque;
  int? _idEstoqueDestino; // Apenas para transferência
  int? _idFuncionario; // Solicitante (obtido da sessão)
  int? _idTipoMovimentacao; // Apenas para Genérica
  final TextEditingController _quantidadeController = TextEditingController();
  final TextEditingController _observacaoController = TextEditingController();

  final Color primaryColor = const Color(0xFF101C31);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _quantidadeController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userEmail = prefs.getString('UserLogin') ?? '';

      final results = await Future.wait([
        ProdutoRepository().getProdutos(),
        EstoqueRepository().getEstoques(),
        TipoMovimentacaoEstoqueRepository().getTipos(),
        if (userEmail.isNotEmpty)
          FuncionarioRepository().getFuncionariosByEmail(userEmail)
        else
          Future.value(null),
      ]);

      setState(() {
        _produtos = results[0] as List<Produto>;
        _estoques = results[1] as List<EstoqueViewModel>;
        _tiposMovimentacao = results[2] as List<TipoMovimentacaoEstoque>;
        final Funcionario? loggedUser = results.length > 3
            ? results[3] as Funcionario?
            : null;
        _idFuncionario = loggedUser?.idFuncionario;
        _isLoadingData = false;
      });
    } catch (e) {
      setState(() => _isLoadingData = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao carregar os dados: $e")),
        );
      }
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final autenticacao = await AutenticacaoGestorBottomSheet.show(
      context: context,
      mensagem: "Um gestor deve validar esta movimentação de estoque.",
      primaryColor: primaryColor,
    );
    if (autenticacao == null) return; // O usuario cancelou a autenticacao

    setState(() => _isSaving = true);
    try {
      bool success = false;
      final int quantidade = int.parse(_quantidadeController.text);
      final String observacao = _observacaoController.text;
      final int idAutenticador = autenticacao.idFuncionario;
      final String senhaAutenticador = autenticacao.senha;

      if (_tipoOperacao == 'Venda') {
        success = await _repository.venderProduto({
          "idProduto": _idProduto,
          "idEstoque": _idEstoque,
          "quantidade": quantidade,
          "idFuncionarioSolicitador": _idFuncionario,
          "idFuncionarioAutenticador": idAutenticador,
          "senhaFuncionarioAutenticador": senhaAutenticador,
          "observacao": observacao,
        });
      } else if (_tipoOperacao == 'Descarte') {
        success = await _repository.descartarProduto({
          "idProduto": _idProduto,
          "idEstoque": _idEstoque,
          "quantidade": quantidade,
          "idFuncionarioSolicitador": _idFuncionario,
          "idFuncionarioAutenticador": idAutenticador,
          "senhaFuncionarioAutenticador": senhaAutenticador,
          "observacao": observacao,
        });
      } else if (_tipoOperacao == 'Transferência') {
        success = await _repository.transferirProduto({
          "idProduto": _idProduto,
          "idEstoqueOrigem": _idEstoque,
          "idEstoqueDestino": _idEstoqueDestino,
          "quantidade": quantidade,
          "idFuncionarioSolicitador": _idFuncionario,
          "idFuncionarioAutenticador": idAutenticador,
          "senhaFuncionarioAutenticador": senhaAutenticador,
          "observacao": observacao,
        });
      } else if (_tipoOperacao == 'Genérica') {
        final movimentacao = MovimentacaoEstoque(
          idMovimentacaoEstoque: 0,
          idEstoque: _idEstoque!,
          idTipoMovimentacaoEstoque: _idTipoMovimentacao!,
          idProduto: _idProduto!,
          quantidade: quantidade,
          idFuncionarioSolicitador: _idFuncionario!,
          idFuncionarioAutenticador: idAutenticador,
          dataHora: DateTime.now(),
          observacao: observacao,
          senhaFuncionarioAutenticador: senhaAutenticador,
        );
        success = await _repository.createMovimentacaoGenerica(movimentacao);
      }

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Movimentação registrada com sucesso!"),
            backgroundColor: Colors.green,
          ),
        );
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao registrar movimentação: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF101C31)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Nova Movimentação",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/movimentacoesEstoque'),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTypeSelector(),
                        const SizedBox(height: 24),
                        _buildFormFields(),
                        const SizedBox(height: 32),
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 4,
                            ),
                            onPressed: _isSaving ? null : _salvar,
                            child: _isSaving
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "REGISTRAR MOVIMENTAÇÃO",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "TIPO DE OPERAÇÃO",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _tipoOperacao,
            decoration: _inputDecoration(
              "Selecione a Operação",
              Icons.swap_horiz_rounded,
            ),
            items: ['Venda', 'Descarte', 'Transferência', 'Genérica'].map((
              String value,
            ) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              );
            }).toList(),
            onChanged: (newValue) {
              setState(() {
                _tipoOperacao = newValue!;
                _idEstoqueDestino = null;
                _idTipoMovimentacao = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "DETALHES DA MOVIMENTAÇÃO",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 24),

          InkWell(
            onTap: () => SeletorBottomSheet.show(
              context: context,
              primaryColor: primaryColor,
              titulo: "Selecionar Produto",
              itens: _produtos
                  .map(
                    (p) => {
                      "id": p.idProduto,
                      "nome": p.descricao,
                      "subtitle": "Cód Barras: ${p.codBarras}",
                    },
                  )
                  .toList(),
              aoSelecionar: (id) => setState(() => _idProduto = id),
              idSelecionado: _idProduto,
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
                    if (_idProduto == null) return "";
                    var achado = _produtos.where(
                      (p) => p.idProduto == _idProduto,
                    );
                    return achado.isNotEmpty ? achado.first.descricao : "";
                  })(),
                ),
                validator: (val) => _idProduto == null ? "Obrigatório" : null,
              ),
            ),
          ),
          const SizedBox(height: 16),

          InkWell(
            onTap: () => SeletorBottomSheet.show(
              context: context,
              primaryColor: primaryColor,
              titulo: _tipoOperacao == 'Transferência'
                  ? "Selecionar Estoque de Origem"
                  : "Selecionar Estoque",
              itens: _estoques
                  .map((e) => {"id": e.idEstoque, "nome": e.descricao})
                  .toList(),
              aoSelecionar: (id) => setState(() => _idEstoque = id),
              idSelecionado: _idEstoque,
            ),
            child: IgnorePointer(
              child: TextFormField(
                decoration:
                    _inputDecoration(
                      _tipoOperacao == 'Transferência'
                          ? "Estoque de Origem"
                          : "Estoque",
                      Icons.store_rounded,
                    ).copyWith(
                      suffixIcon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        size: 30,
                      ),
                    ),
                controller: TextEditingController(
                  text: (() {
                    if (_idEstoque == null) return "";
                    var achado = _estoques.where(
                      (e) => e.idEstoque == _idEstoque,
                    );
                    return achado.isNotEmpty ? achado.first.descricao : "";
                  })(),
                ),
                validator: (val) => _idEstoque == null ? "Obrigatório" : null,
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (_tipoOperacao == 'Transferência') ...[
            InkWell(
              onTap: () => SeletorBottomSheet.show(
                context: context,
                primaryColor: primaryColor,
                titulo: "Selecionar Estoque de Destino",
                itens: _estoques
                    .map((e) => {"id": e.idEstoque, "nome": e.descricao})
                    .toList(),
                aoSelecionar: (id) => setState(() => _idEstoqueDestino = id),
                idSelecionado: _idEstoqueDestino,
              ),
              child: IgnorePointer(
                child: TextFormField(
                  decoration:
                      _inputDecoration(
                        "Estoque de Destino",
                        Icons.storefront_rounded,
                      ).copyWith(
                        suffixIcon: const Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 30,
                        ),
                      ),
                  controller: TextEditingController(
                    text: (() {
                      if (_idEstoqueDestino == null) return "";
                      var achado = _estoques.where(
                        (e) => e.idEstoque == _idEstoqueDestino,
                      );
                      return achado.isNotEmpty ? achado.first.descricao : "";
                    })(),
                  ),
                  validator: (val) {
                    if (_idEstoqueDestino == null) return "Obrigatório";
                    if (_idEstoqueDestino == _idEstoque)
                      return "Origem e destino não podem ser iguais";
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (_tipoOperacao == 'Genérica') ...[
            InkWell(
              onTap: () => SeletorBottomSheet.show(
                context: context,
                primaryColor: primaryColor,
                titulo: "Selecionar Tipo de Movimentação",
                itens: _tiposMovimentacao
                    .map(
                      (t) => {
                        "id": t.idTipoMovimentacaoEstoque,
                        "nome": t.descricao ?? "",
                      },
                    )
                    .toList(),
                aoSelecionar: (id) => setState(() => _idTipoMovimentacao = id),
                idSelecionado: _idTipoMovimentacao,
              ),
              child: IgnorePointer(
                child: TextFormField(
                  decoration:
                      _inputDecoration(
                        "Tipo de Movimentação",
                        Icons.category_rounded,
                      ).copyWith(
                        suffixIcon: const Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 30,
                        ),
                      ),
                  controller: TextEditingController(
                    text: (() {
                      if (_idTipoMovimentacao == null) return "";
                      var achado = _tiposMovimentacao.where(
                        (t) =>
                            t.idTipoMovimentacaoEstoque == _idTipoMovimentacao,
                      );
                      return achado.isNotEmpty ? achado.first.descricao : "";
                    })(),
                  ),
                  validator: (val) =>
                      _idTipoMovimentacao == null ? "Obrigatório" : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          TextFormField(
            controller: _quantidadeController,
            decoration: _inputDecoration("Quantidade", Icons.numbers_rounded),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) return "Obrigatório";
              if (int.tryParse(value) == null || int.parse(value) <= 0)
                return "Inválido";
              return null;
            },
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _observacaoController,
            decoration: _inputDecoration(
              "Observação / Descrição",
              Icons.notes_rounded,
            ),
            maxLines: 3,
            validator: (value) {
              if (_tipoOperacao == 'Genérica' &&
                  (value == null || value.isEmpty)) {
                return "Descrição obrigatória para entrada genérica";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.blueGrey),
      prefixIcon: Icon(icon, color: primaryColor.withOpacity(0.7)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }
}
