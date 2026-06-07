import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/funcionario.dart';
import 'package:flutter_application_1/data/models/viewModels/funcionario_movimentacao_view_model.dart';
import 'package:flutter_application_1/data/repositories/funcionario_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class DetalhesFuncionarioPage extends StatefulWidget {
  final int idFuncionario;
  const DetalhesFuncionarioPage({super.key, required this.idFuncionario});

  @override
  State<DetalhesFuncionarioPage> createState() =>
      _DetalhesFuncionarioPageState();
}

class _DetalhesFuncionarioPageState extends State<DetalhesFuncionarioPage> {
  final _repository = FuncionarioRepository();
  bool _isLoading = true;
  Funcionario? _funcionario;
  List<FuncionarioMovimentacaoViewModel> _movimentacoes = [];
  int _qtdMovimentacoes = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final func = await _repository.getFuncionarioById(widget.idFuncionario);
      final movs = await _repository.getFuncionarioMovimentacao(
        widget.idFuncionario,
      );
      if (mounted) {
        setState(() {
          _funcionario = func;
          _movimentacoes = movs;
          _qtdMovimentacoes = movs.length;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Erro ao carregar dados: $e")));
      }
    }
  }

  void _confirmarExclusao() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _qtdMovimentacoes > 0 ? "Exclusão Bloqueada" : "Remover Funcionário?",
        ),
        content: Text(
          _qtdMovimentacoes > 0
              ? "Não é possível excluir este funcionário pois ele possui $_qtdMovimentacoes movimentação(ões) vinculada(s). Para manter a integridade do sistema, você deve apenas editá-lo."
              : "Esta ação não poderá ser desfeita.",
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text("CANCELAR"),
          ),
          if (_qtdMovimentacoes == 0)
            ElevatedButton(
              onPressed: () => {Navigator.pop(context), _removerFuncionario()},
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

  Future<void> _removerFuncionario() async {
    try {
      final result = await _repository.deleteFuncionario(widget.idFuncionario);
      if (mounted && result) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Funcionário removido com sucesso!"),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Detalhes do Funcionário",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF101C31),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () async {
              await context.push('/funcionario/editar/${widget.idFuncionario}');
              if (mounted) _loadData();
            },
            icon: const Icon(
              Icons.edit_note_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          IconButton(
            onPressed: () => _confirmarExclusao(),
            icon: Icon(
              _qtdMovimentacoes > 0
                  ? Icons.lock_outline_rounded
                  : Icons.delete_outline_rounded,
            ),
            tooltip: "Excluir Funcionário",
            color: _qtdMovimentacoes > 0
                ? Colors.white70
                : const Color(0xFFFFCCCC),
          ),
        ],
        leading: IconButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/funcionarios'),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _funcionario == null
          ? const Center(child: Text("Funcionário não encontrado."))
          : Stack(
              children: [
                Container(
                  height: 120,
                  decoration: const BoxDecoration(
                    color: Color(0xFF101C31),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      if (_qtdMovimentacoes > 0) _buildWarningBanner(),
                      _buildProfileBadge(_funcionario!),

                      const SizedBox(height: 15),

                      _buildSectionHeader("INFORMAÇÕES GERAIS"),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Column(
                          children: [
                            _buildDetailRow(
                              Icons.alternate_email_rounded,
                              "E-mail",
                              _funcionario!.email ?? "---",
                            ),
                            const Divider(height: 24, color: Color(0xFFF1F5F9)),
                            _buildDetailRow(
                              Icons.business_center_outlined,
                              "Setor",
                              _funcionario!.setor ?? "---",
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      _buildSectionHeader("HISTÓRICO DE MOVIMENTAÇÕES"),
                      _buildMovimentacoesSection(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildWarningBanner() {
    const primaryBlue = Color(0xFF101C31);
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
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
                              "Este funcionário possui $_qtdMovimentacoes movimentação(ões) registrada(s). Para preservar o histórico do sistema, a exclusão foi bloqueada.",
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

  Widget _buildProfileBadge(Funcionario funcionario) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF101C31).withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: const Color(0xFFE6F0FF),
            child: Text(
              funcionario.nome?[0].toUpperCase() ?? "?",
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF101C31),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            funcionario.nome ?? "Sem Nome",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F0FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "ID: ${funcionario.idFuncionario} • ${funcionario.setor?.toUpperCase() ?? "SEM SETOR"}",
              style: const TextStyle(
                color: Color(0xFF101C31),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovimentacoesSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: _movimentacoes.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: Text("Sem movimentações recentes")),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _movimentacoes.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (context, index) {
                final mov = _movimentacoes[index];
                bool isEntrada =
                    mov.tipoMovimentacao?.toLowerCase().contains("entrada") ??
                    false;
                Color color = isEntrada
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444);

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.1),
                    radius: 20,
                    child: Icon(
                      isEntrada
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      color: color,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    mov.estoque,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  subtitle: Text(
                    mov.dataHora != null
                        ? DateFormat('dd/MM HH:mm').format(mov.dataHora!)
                        : "---",
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${isEntrada ? '+' : '-'} ${mov.quantidade}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: color,
                        ),
                      ),
                      Text(
                        mov.tipoMovimentacao ?? "",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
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
            title,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF64748B)),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
