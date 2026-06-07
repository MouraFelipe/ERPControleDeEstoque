import 'package:json_annotation/json_annotation.dart';

part 'fornecedor.g.dart';

@JsonSerializable()
class Fornecedor {
  final int idFornecedor;
  final String cnpj;
  final String nome;

  Fornecedor({
    this.idFornecedor = 0, // Garante que seja 0 se não for passado
    required this.cnpj,
    required this.nome,
  });

  // _$FornecedorFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory Fornecedor.fromJson(Map<String, dynamic> json) =>
      _$FornecedorFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$FornecedorToJson(this);
}
