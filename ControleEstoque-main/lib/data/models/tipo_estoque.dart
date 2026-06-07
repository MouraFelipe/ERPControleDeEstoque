import 'package:json_annotation/json_annotation.dart';

part 'tipo_estoque.g.dart';

@JsonSerializable()
class TipoEstoque {
  final int idTipoEstoque;
  final String descricao;

  TipoEstoque({
    required this.idTipoEstoque,
    required this.descricao,
  });

  // _$TipoEstoqueFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory TipoEstoque.fromJson(Map<String, dynamic> json) => _$TipoEstoqueFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$TipoEstoqueToJson(this);
}
