import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/pesquisa.dart';
import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:flutter_application_1/data/repositories/funcionario_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlterarSenhaPage extends StatefulWidget {
  const AlterarSenhaPage({super.key});

  @override
  State<AlterarSenhaPage> createState() => _AlterarSenhaPageState();
}

class _AlterarSenhaPageState extends State<AlterarSenhaPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaAtualController = TextEditingController();
  final _novaSenhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();
  final _authRepository = AuthRepository();
  final _funcionarioRepository = FuncionarioRepository();

  bool _isLoading = false;
  double _strength = 0;
  String _strengthLabel = "Inexistente";
  Color _strengthColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _carregarEmailSessao();
    _novaSenhaController.addListener(() {
      _checkStrength(_novaSenhaController.text);
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaAtualController.dispose();
    _novaSenhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  Future<void> _carregarEmailSessao() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('UserLogin') ?? '';
    if (!mounted || email.isEmpty) return;
    setState(() => _emailController.text = email);
  }

  void _checkStrength(String password) {
    if (password.isEmpty) {
      setState(() {
        _strength = 0;
        _strengthLabel = "Inexistente";
        _strengthColor = Colors.grey;
      });
      return;
    }

    double strength = 0;
    if (password.length >= 6) strength += 0.2;
    if (password.length >= 10) strength += 0.2;
    if (password.contains(RegExp(r'[A-Z]'))) strength += 0.2;
    if (password.contains(RegExp(r'[0-9]'))) strength += 0.2;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      strength += 0.2;
    }

    setState(() {
      _strength = strength;
      if (strength <= 0.2) {
        _strengthLabel = "Muito Fraca";
        _strengthColor = Colors.red;
      } else if (strength <= 0.4) {
        _strengthLabel = "Fraca";
        _strengthColor = Colors.orange;
      } else if (strength <= 0.6) {
        _strengthLabel = "Media";
        _strengthColor = Colors.amber;
      } else if (strength <= 0.8) {
        _strengthLabel = "Forte";
        _strengthColor = Colors.blue;
      } else {
        _strengthLabel = "Muito Forte";
        _strengthColor = Colors.green;
      }
    });
  }

  Future<void> _alterarSenha() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = _emailController.text.trim();
      final emailSessao = prefs.getString('UserLogin') ?? '';

      if (email.isEmpty) {
        throw "Informe seu e-mail para confirmar a identidade.";
      }

      if (emailSessao.isEmpty) {
        throw "Sessao expirada. Faca login novamente.";
      }

      if (email.toLowerCase() != emailSessao.toLowerCase()) {
        throw "O e-mail informado nao corresponde ao usuario logado.";
      }

      final funcionario = await _funcionarioRepository.getFuncionariosByEmail(
        email,
      );

      if (funcionario == null) {
        throw "Nao foi possivel identificar o usuario logado.";
      }

      final request = AlterarSenhaRequest(
        idFuncionario: funcionario.idFuncionario,
        email: email,
        senhaAtual: _senhaAtualController.text,
        novaSenha: _novaSenhaController.text,
      );

      final sucesso = await _authRepository.alterarSenha(request);
      if (!mounted) return;

      if (sucesso) {
        await _authRepository.logout(clearRememberMe: true);
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Senha alterada com sucesso. Faca login novamente."),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/login');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Alterar Senha",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF101C31),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.canPop() ? context.pop() : context.go('/perfil');
          },
        ),
      ),
      body: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldHeader("Seguranca da conta"),
                        const Text(
                          "Mantenha sua conta segura alterando sua senha",
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _buildInputDecoration(
                            'E-mail',
                            'Digite seu e-mail',
                            Icons.email_outlined,
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (email.isEmpty) {
                              return "Informe seu e-mail";
                            }
                            if (!email.contains('@')) {
                              return "Informe um e-mail valido";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _senhaAtualController,
                          obscureText: true,
                          decoration: _buildInputDecoration(
                            'Senha Atual',
                            'Digite sua senha atual',
                            Icons.lock_outline,
                          ),
                          validator: (value) =>
                              value == null || value.isEmpty
                                  ? "Informe sua senha atual"
                                  : null,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _novaSenhaController,
                          obscureText: true,
                          decoration: _buildInputDecoration(
                            'Nova Senha',
                            'Digite sua nova senha',
                            Icons.lock_reset_rounded,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Informe a nova senha";
                            }
                            if (value.length < 6) {
                              return "A nova senha deve ter ao menos 6 caracteres";
                            }
                            if (value == _senhaAtualController.text) {
                              return "A nova senha deve ser diferente da atual";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildStrengthIndicator(),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _confirmarSenhaController,
                          obscureText: true,
                          decoration: _buildInputDecoration(
                            'Confirmar Nova Senha',
                            'Confirme sua nova senha',
                            Icons.lock_outline,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Confirme a nova senha";
                            }
                            if (value != _novaSenhaController.text) {
                              return "As senhas nao coincidem";
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF101C31),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: const Color(0xFF101C31).withOpacity(0.4),
                    ),
                    onPressed: _isLoading ? null : _alterarSenha,
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'SALVAR ALTERACOES',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrengthIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Forca da senha:",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              _strengthLabel,
              style: TextStyle(
                fontSize: 12,
                color: _strengthColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _strength,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(_strengthColor),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Use 6+ caracteres com letras, numeros e simbolos.",
          style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(
    String label,
    String hint,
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
      fillColor: const Color(0xFFF8FAFC),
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
}
