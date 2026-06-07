import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/tipo_estoque.dart';
import 'package:flutter_application_1/data/repositories/tipo_estoque.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:go_router/go_router.dart';

class EditarTipoEstoquePage extends StatefulWidget {
  final int idTipoEstoque;
  const EditarTipoEstoquePage({super.key, required this.idTipoEstoque});

  @override
  State<EditarTipoEstoquePage> createState() => _EditarTipoEstoquePageState();
}

class _EditarTipoEstoquePageState extends State<EditarTipoEstoquePage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = TipoEstoqueRepository();
  bool _isLoading = false;
  bool _isInitialLoading = true;
  late TextEditingController _descricaoController;
  int _qtdMovimentacoes = 0;
  int _qtdEstoquesVinculados = 0;

  bool get _isBloqueado {
    if (_qtdMovimentacoes > 0) return true;
    if (_qtdEstoquesVinculados > 0) return true;
    return false;
  }

  @override
  void initState() {
    super.initState();
    _descricaoController = TextEditingController();
    _carregarDados();
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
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
      final qtdVinculados = estoques
          .where((e) => e.idTipoEstoque == widget.idTipoEstoque)
          .length;

      if (mounted) {
        setState(() {
          _descricaoController.text = response.descricao;
          _qtdMovimentacoes = qtd;
          _qtdEstoquesVinculados = qtdVinculados;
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

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final tipoEstoque = TipoEstoque(
        idTipoEstoque: widget.idTipoEstoque,
        descricao: _descricaoController.text,
      );

      await _repository.updateTipoEstoque(tipoEstoque);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tipo de estoque atualizado com sucesso"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(HandleError.handleSimpleError(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _excluirTipoEstoque() async {
    setState(() => _isLoading = true);
    try {
      await _repository.deleteTipoEstoque(widget.idTipoEstoque);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tipo de estoque excluído com sucesso"),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
        context.pop();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(HandleError.handleSimpleError(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _confirmarExclusao() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _isBloqueado ? "Exclusão Bloqueada" : "Remover Tipo de Estoque?",
        ),
        content: Text(
          _isBloqueado
              ? (_qtdMovimentacoes > 0
                    ? "Não é possível excluir este tipo de estoque pois ele possui $_qtdMovimentacoes movimentação(ões) vinculada(s). Para manter a integridade do sistema, você deve apenas editá-lo."
                    : "Não é possível excluir pois existem $_qtdEstoquesVinculados local(is) de estoque utilizando este tipo. Remova o vínculo primeiro.")
              : "Esta ação não poderá ser desfeita.",
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("CANCELAR"),
          ),
          if (!_isBloqueado)
            ElevatedButton(
              onPressed: () async {
                context.pop();
                await _excluirTipoEstoque();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                "REMOVER",
                style: TextStyle(color: Colors.white),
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
        title: const Text(
          "Editar Tipo de Estoque",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF101C31),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/tiposEstoque'),
          icon: Icon(Icons.arrow_back),
          color: Colors.white,
        ),
        actions: [
          IconButton(
            onPressed: () => _confirmarExclusao(),
            icon: Icon(
              _isBloqueado
                  ? Icons.lock_outline_rounded
                  : Icons.delete_outline_rounded,
            ),
            tooltip: "Excluir",
            color: _isBloqueado ? Colors.white70 : const Color(0xFFEF4444),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldHeader("Dados Gerais"),
              const SizedBox(height: 16),
              _buildCard(),
              const SizedBox(height: 32),
              _buildSaveButton(),
              const SizedBox(height: 16),
              if (_isBloqueado) _buildWarningBanner(),
            ],
          ),
        ),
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
        borderSide: const BorderSide(color: Color(0xFF101C31), width: 2),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            enabled: false,
            initialValue: widget.idTipoEstoque.toString(),
            decoration: _inputDecoration(
              "ID do tipo de estoque",
              Icons.fingerprint_rounded,
              "ID do tipo de estoque bloqueado",
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Digite o ID do tipo de estoque";
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descricaoController,
            decoration: _inputDecoration(
              "Descrição",
              Icons.description_rounded,
              "Digite a descrição do tipo de estoque",
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Digite a descrição do tipo de estoque";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner() {
    const primaryBlue = Color(0xFF101C31);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.03),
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
                          color: primaryBlue.withValues(alpha: 0.1),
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
                              _qtdMovimentacoes > 0
                                  ? "Este tipo de estoque possui $_qtdMovimentacoes movimentação(ões) registrada(s). Para preservar o histórico, a exclusão foi bloqueada."
                                  : "Este tipo está sendo utilizado por $_qtdEstoquesVinculados local(is) de estoque ativo(s). A exclusão foi bloqueada para manter a integridade.",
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
}
