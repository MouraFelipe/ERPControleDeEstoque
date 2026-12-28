import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  final Color primaryColor = const Color(0xFF0B1F3A);
  final Color secondaryColor = const Color(0xFFC5A46D);

  bool _isValidEmail(String email) {
    return RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.,'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    ).hasMatch(email);
  }

  Future<void> _recuperarDadosUsuario() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final loginJson = prefs.getString('RememberMeData');
    if (loginJson != null) {
      final Map<String, dynamic> data = jsonDecode(loginJson);
      setState(() {
        _emailController.text = data['UserLogin'] ?? '';
        _passwordController.text = data['Senha'] ?? '';
        _rememberMe = data['Lembrar'] ?? false;
      });
    }
  }

  Future<void> _salvarDadosUsuario() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      final login = <String, dynamic>{
        'UserLogin': _emailController.text,
        'Senha': _passwordController.text,
        'Lembrar': _rememberMe,
      };

      await prefs.setString('RememberMeData', jsonEncode(login));
    } else {
      await prefs.remove('RememberMeData');
    }
  }

  @override
  void initState() {
    super.initState();
    _recuperarDadosUsuario();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final response = await AuthRepository().login(
          _emailController.text,
          _passwordController.text,
        );
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('UserLogin', _emailController.text);
        // Verificação de segurança para evitar erro de estado
        if (!mounted) return;
        if (response) {
          await _salvarDadosUsuario(); // Salva os dados se o 'Lembrar Me' estiver marcado
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Login realizado com sucesso!"),
              backgroundColor: Colors.green,
            ),
          );
        }

        context.go("/home");
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          if (!isMobile) _buildSidebar(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildBrand(),
                        const SizedBox(height: 50),
                        _buildInputs(),
                        const SizedBox(height: 20),
                        _buildOptions(),
                        const SizedBox(height: 40),
                        _buildButton(),
                        const SizedBox(height: 40),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Expanded(
      child: Container(
        color: primaryColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: 0.4,
              child: Image.network(
                'https://wwd.com/wp-content/uploads/2024/12/photo_by_@conradclifton-964A9771.jpg?w=1000&h=563&crop=1',
                fit: BoxFit.cover,
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(60),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ATELIÊ GOLDEN HORSE',
                    style: TextStyle(
                      color: Color(0xFFC5A46D),
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Gestão de precisão para\no mercado de luxo.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: secondaryColor.withOpacity(0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: secondaryColor.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/logo.png',
                width: 100,
                height: 100,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'GOLDEN HORSE',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w300,
            color: primaryColor,
            letterSpacing: 6,
          ),
        ),

        const SizedBox(height: 8),
        Container(
          height: 1,
          width: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, secondaryColor, Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputs() {
    return Column(
      children: [
        Semantics(
          identifier: 'login-email',
          child: TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _decoration('E-MAIL', 'exemplo@goldenhorse.com'),
            validator: (v) => (v == null || v.isEmpty) ? 'E-MAIL INVÁLIDO' : null,
          ),
        ),
        const SizedBox(height: 30),
        Semantics(
          identifier: 'login-senha',
          child: TextFormField(
            onFieldSubmitted: (_) => _handleLogin(),
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: _decoration('SENHA', '••••••••').copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey.withOpacity(0.5),
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) =>
                (v == null || v.length < 6) ? 'MÍNIMO 6 CARACTERES' : null,
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.grey.withOpacity(0.3),
        fontWeight: FontWeight.w400,
      ),
      labelStyle: TextStyle(
        color: secondaryColor,
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: secondaryColor, width: 2),
      ),
    );
  }

  Widget _buildOptions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Checkbox(
              value: _rememberMe,
              activeColor: primaryColor,
              onChanged: (v) {
                setState(() {
                  _rememberMe = v!;
                });
              },
            ),
            const Text(
              'LEMBRAR',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        TextButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Recuperação de Senha'),
                content: const Text(
                  'Para redefinir sua senha, entre em contato com o administrador do sistema ou acesse a opção "Alterar Senha" no seu perfil após o login.',
                ),
                actions: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0B1F3A),
                    ),
                    child: const Text(
                      'ENTENDIDO',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
          child: Text(
            'ESQUECI A SENHA',
            style: TextStyle(
              color: secondaryColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: Semantics(
        identifier: 'login-entrar',
        child: ElevatedButton(
          onPressed: _isLoading ? null : _handleLogin,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: secondaryColor,
            shape: const StadiumBorder(),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'ENTRAR',
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
                ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        const Text(
          'Não possui acesso? Contate o Administrador',
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
        const SizedBox(height: 50),
        Text(
          '© 2026 GOLDEN HORSE',
          style: TextStyle(
            fontSize: 9,
            color: Colors.grey.withOpacity(0.5),
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}
