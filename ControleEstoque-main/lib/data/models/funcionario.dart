import 'package:json_annotation/json_annotation.dart';

part 'funcionario.g.dart';

@JsonSerializable()
class Funcionario {
  final int idFuncionario;
  final String nome;
  final String setor;
  final String email;
  final String? senha;

  Funcionario({
    required this.idFuncionario,
    required this.nome,
    required this.setor,
    required this.email,
    this.senha,
  });

  // _$FuncionarioFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory Funcionario.fromJson(Map<String, dynamic> json) =>
      _$FuncionarioFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$FuncionarioToJson(this);
}
