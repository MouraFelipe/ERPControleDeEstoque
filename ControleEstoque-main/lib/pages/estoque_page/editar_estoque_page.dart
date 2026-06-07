import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/estoque.dart';
import 'package:flutter_application_1/data/models/tipo_estoque.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:flutter_application_1/data/repositories/tipo_estoque.dart';
import 'package:go_router/go_router.dart';

class EditarEstoquePage extends StatefulWidget {
  final int idEstoque;
  const EditarEstoquePage({super.key, required this.idEstoque});

  @override
  State<EditarEstoquePage> createState() => _EditarEstoquePageState();
}

class _EditarEstoquePageState extends State<EditarEstoquePage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = EstoqueRepository();
  final _tipoRepository = TipoEstoqueRepository();
  
  final _descricaoController = TextEditingController();
  int? _idTipoSelecionado;
  List<TipoEstoque> _tipos = [];
  bool _isLoading = false;
  bool _isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    try {
      final tipos = await _tipoRepository.getTiposEstoque();
      final estoque = await _repository.getEstoqueById(widget.idEstoque);
      
      if (mounted) {
        setState(() {
          _tipos = tipos;
          if (estoque != null) {
            _descricaoController.text = estoque.descricao;
            _idTipoSelecionado = estoque.idTipoEstoque;
          }
          _isInitialLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao carregar dados: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_idTipoSelecionado == null) return;

    setState(() => _isLoading = true);

    final estoqueEditado = Estoque(
      idEstoque: widget.idEstoque,
      idTipoEstoque: _idTipoSelecionado!,
      descricao: _descricaoController.text,
    );

    try {
      final sucesso = await _repository.updateEstoque(estoqueEditado);
      if (sucesso && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Estoque atualizado com sucesso!"), backgroundColor: Colors.green),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF101C31);

    if (_isInitialLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryColor)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Editar Local de Estoque", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            height: 100,
            decoration: const BoxDecoration(
              color: primaryColor,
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
                        color: primaryColor.withOpacity(0.12),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildFieldHeader("DADOS DO LOCAL"),
                        const SizedBox(height: 24),
                        
                        TextFormField(
                          initialValue: widget.idEstoque.toString(),
                          enabled: false,
                          decoration: _buildInputDecoration("ID do Estoque (Bloqueado)", "", Icons.lock_outline_rounded),
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _descricaoController,
                          decoration: _buildInputDecoration(
                            "Descrição do Local",
                            "Ex: Depósito Principal...",
                            Icons.warehouse_rounded,
                          ),
                          validator: (v) => v == null || v.isEmpty ? "Descrição é obrigatória" : null,
                        ),
                        
                        const SizedBox(height: 20),

                        DropdownButtonFormField<int>(
                          value: _idTipoSelecionado,
                          decoration: _buildInputDecoration(
                            "Tipo de Estoque",
                            "",
                            Icons.category_rounded,
                          ),
                          items: _tipos.map((t) {
                            return DropdownMenuItem(
                              value: t.idTipoEstoque,
                              child: Text(t.descricao),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _idTipoSelecionado = val),
                          validator: (val) => val == null ? "Selecione um tipo" : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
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
      height: 55,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _salvar,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF101C31),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                "SALVAR ALTERAÇÕES",
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
      ),
    );
  }

  Widget _buildFieldHeader(String title) {
    return Row(
      children: [
        Container(width: 4, height: 16, decoration: BoxDecoration(color: const Color(0xFF101C31), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(color: Color(0xFF101C31), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF101C31), size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF101C31), width: 2)),
      filled: true,
      fillColor: Colors.white,
    );
  }
}
