import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/repositories/auth_repository.dart';
import 'package:flutter_application_1/utils/handleError.dart';

class AutenticacaoGestorResultado {
  final int idFuncionario;
  final String senha;

  const AutenticacaoGestorResultado({
    required this.idFuncionario,
    required this.senha,
  });
}

class AutenticacaoGestorBottomSheet {
  static Future<AutenticacaoGestorResultado?> show({
    required BuildContext context,
    required String mensagem,
    Color primaryColor = const Color(0xFF101C31),
  }) async {
    final emailController = TextEditingController();
    final senhaController = TextEditingController();
    bool isAuthLoading = false;
    final authFormKey = GlobalKey<FormState>();
    String? modalErrorMessage;

    return await showModalBottomSheet<AutenticacaoGestorResultado>(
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
            key: authFormKey,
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
                Icon(
                  Icons.security_rounded,
                  color: primaryColor,
                  size: 48,
                ),
                const SizedBox(height: 16),
                const Text(
                  "Autenticação do Gestor",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  mensagem,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 13),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "E-mail do Gestor",
                    prefixIcon: Icon(Icons.email_outlined, color: primaryColor.withOpacity(0.7), size: 20),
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
                  ),
                  validator: (value) {
                    if (value != null && value.isEmpty) return "Informe o e-mail";
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: senhaController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Senha",
                    prefixIcon: Icon(Icons.lock_outline, color: primaryColor.withOpacity(0.7), size: 20),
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
                  ),
                  validator: (v) => v!.isEmpty ? "Informe a senha" : null,
                ),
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
                            if (!authFormKey.currentState!.validate()) return;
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
                              if (context.mounted) {
                                Navigator.pop(
                                  context,
                                  AutenticacaoGestorResultado(
                                    idFuncionario: gestor.idFuncionario,
                                    senha: senhaController.text,
                                  ),
                                );
                              }
                            } catch (e) {
                              setModalState(() {
                                isAuthLoading = false;
                                modalErrorMessage = HandleError.handleSimpleError(e);
                                senhaController.clear();
                              });
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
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
}
