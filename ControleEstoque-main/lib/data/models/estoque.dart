import 'package:json_annotation/json_annotation.dart';

part 'estoque.g.dart';

@JsonSerializable()
class Estoque {
  final int idEstoque;
  final int idTipoEstoque;
  final String descricao;

  Estoque({
    required this.idEstoque,
    required this.idTipoEstoque,
    required this.descricao,
  });

  // _$EstoqueFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory Estoque.fromJson(Map<String, dynamic> json) =>
      _$EstoqueFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$EstoqueToJson(this);
}
