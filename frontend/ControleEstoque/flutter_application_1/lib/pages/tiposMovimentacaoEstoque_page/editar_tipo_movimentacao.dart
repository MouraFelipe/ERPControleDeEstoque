import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/tipo_movimentacao_estoque.dart';
import 'package:flutter_application_1/data/repositories/tipo_movimentacao_estoque_repository.dart';
import 'package:flutter_application_1/utils/handleError.dart';
import 'package:go_router/go_router.dart';

class EditarTipoMovimentacaoPage extends StatefulWidget {
  final int idTipo;
  const EditarTipoMovimentacaoPage({super.key, required this.idTipo});

  @override
  State<EditarTipoMovimentacaoPage> createState() =>
      _EditarTipoMovimentacaoPageState();
}

class _EditarTipoMovimentacaoPageState
    extends State<EditarTipoMovimentacaoPage> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _repository = TipoMovimentacaoEstoqueRepository();

  bool _isInitialLoading = true;
  bool _isLoading = false;
  int _qtdMovimentacoesVinculadas = 0;

  final Color primaryColor = const Color(0xFF101C31);

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _carregarDados() async {
    try {
      final tipo = await _repository.getTipoById(widget.idTipo);
      final qtd = await _repository.getQuantidadeMovimentacoes(widget.idTipo);

      if (mounted) {
        setState(() {
          _descricaoController.text = tipo.descricao;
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

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final tipo = TipoMovimentacaoEstoque(
        idTipoMovimentacaoEstoque: widget.idTipo,
        descricao: _descricaoController.text,
      );
      await _repository.update(tipo);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tipo atualizado com sucesso"),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) throw HandleError.handleSimpleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmarDeletar() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _qtdMovimentacoesVinculadas > 0
              ? "Exclusão Bloqueada"
              : "Deletar Tipo",
        ),
        content: Text(
          _qtdMovimentacoesVinculadas > 0
              ? "Não é possível excluir este tipo pois existem $_qtdMovimentacoesVinculadas movimentação(ões) vinculada(s). Você deve apenas editá-lo."
              : "Tem certeza que deseja deletar este tipo de movimentação?",
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("CANCELAR"),
          ),
          if (_qtdMovimentacoesVinculadas == 0)
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                context.pop();
                _deletar();
              },
              child: const Text(
                "DELETAR",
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
      await _repository.delete(widget.idTipo);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tipo deletado com sucesso"),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
        context.pop();
      }
    } catch (e) {
      if (mounted) throw HandleError.handleSimpleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
        title: const Text(
          "Editar Tipo de Mov.",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF101C31),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () => _confirmarDeletar(),
            icon: Icon(
              _qtdMovimentacoesVinculadas > 0
                  ? Icons.lock_outline_rounded
                  : Icons.delete_outline_rounded,
            ),
            tooltip: "Excluir",
            color: _qtdMovimentacoesVinculadas > 0
                ? Colors.white70
                : const Color(0xFFEF4444),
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
              _buildFormCard(),
              const SizedBox(height: 32),
              _buildSaveButton(),
              const SizedBox(height: 16),
              if (_qtdMovimentacoesVinculadas > 0) _buildWarningBanner(),
            ],
          ),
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
          TextFormField(
            enabled: false,
            initialValue: widget.idTipo.toString(),
            decoration: _inputDecoration(
              "ID do tipo de estoque",
              Icons.fingerprint_rounded,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Informe o ID";
              }
              if (int.tryParse(value) == null) {
                return "Informe um número válido";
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
            ),
            validator: (value) =>
                (value == null || value.isEmpty) ? "Informe a descrição" : null,
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryColor, size: 20),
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
        borderSide: BorderSide(color: primaryColor, width: 2),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _salvar,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
              Container(width: 6, color: primaryColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.security_rounded,
                          color: primaryColor,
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
                                color: Color(0xFF1E293B),
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Este tipo de movimentação possui $_qtdMovimentacoesVinculadas registro(s) no sistema. Para preservar o histórico, a exclusão foi bloqueada.",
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
