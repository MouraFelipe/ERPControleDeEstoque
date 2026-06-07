import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/funcionario.dart';
import 'package:flutter_application_1/data/repositories/funcionario_repository.dart';
import 'package:go_router/go_router.dart';

class EditarFuncionarioPage extends StatefulWidget {
  final int idFuncionario;

  const EditarFuncionarioPage({super.key, required this.idFuncionario});

  @override
  State<EditarFuncionarioPage> createState() => _EditarFuncionarioPageState();
}

class _EditarFuncionarioPageState extends State<EditarFuncionarioPage> {
  final _repository = FuncionarioRepository();
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _setorController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _isLoading = false;
  bool isInitialLoading = true;

  @override
  void dispose() {
    _nomeController.dispose();
    _setorController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _carregarFuncionario();
  }

  Future<void> _carregarFuncionario() async {
    final funcionario = await _repository.getFuncionarioById(
      widget.idFuncionario,
    );
    if (funcionario != null && mounted) {
      setState(() {
        _nomeController.text = funcionario.nome;
        _setorController.text = funcionario.setor;
        _emailController.text = funcionario.email;
        _senhaController.text = funcionario.senha ?? '';
        isInitialLoading = false;
      });
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final funcionario = Funcionario(
      idFuncionario: widget.idFuncionario,
      nome: _nomeController.text,
      setor: _setorController.text,
      email: _emailController.text,
      senha: _senhaController.text,
    );

    try {
      final sucesso = await _repository.updateFuncionario(funcionario);
      if (sucesso && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text("Funcionário atualizado com sucesso!"),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erro: ${e.toString()}"),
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
    if (isInitialLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF101C31)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xFF101C31),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Editar Funcionário",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/funcionarios'),
        ),
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: 100,
            decoration: const BoxDecoration(
              color: Color(0xFF101C31),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildFieldHeader("Dados do Funcionário"),
                        const SizedBox(height: 32),

                        TextFormField(
                          textInputAction: TextInputAction.next,
                          initialValue: widget.idFuncionario.toString(),
                          enabled: false,
                          decoration: _buildInputDecoration(
                            "ID do Funcionário (Bloqueado)",
                            null,
                            Icons.person_outline_rounded,
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? "Campo obrigatório"
                              : null,
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          textInputAction: TextInputAction.next,
                          controller: _nomeController,
                          decoration: _buildInputDecoration(
                            "Nome Completo",
                            "Digite o nome do funcionário",
                            Icons.person_outline_rounded,
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? "Campo obrigatório"
                              : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _setorController,
                          textInputAction: TextInputAction.next,
                          decoration: _buildInputDecoration(
                            "Setor",
                            "Ex: Logística, Vendas...",
                            Icons.business_center_outlined,
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? "Campo obrigatório"
                              : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          textInputAction: TextInputAction.next,
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _buildInputDecoration(
                            "E-mail",
                            "exemplo@empresa.com",
                            Icons.alternate_email_rounded,
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? "Campo obrigatório"
                              : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _senhaController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _salvar(),
                          decoration: _buildInputDecoration(
                            "Senha Inicial",
                            "Mínimo 6 caracteres",
                            Icons.lock_outline_rounded,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return "Campo obrigatório";
                            if (value.length < 6) return "Mínimo 6 caracteres";
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                _buildSaveButton(),
              ],
            ),
          ),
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
          backgroundColor: const Color(0xFF101C31),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: const Color(0xFF101C31).withOpacity(0.4),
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
            color: Color(0xFF101C31),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(
    String label,
    String? hint,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF101C31), size: 20),
      hintStyle: TextStyle(
        color: Colors.grey.shade400,
        fontWeight: FontWeight.w400,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF101C31), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }
}
