import 'package:json_annotation/json_annotation.dart';

part 'produto.g.dart';

@JsonSerializable()
class Produto {
  final int? idProduto;
  final String codBarras;
  final String descricao;

  Produto({this.idProduto, required this.codBarras, required this.descricao});

  // _$ProdutoFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory Produto.fromJson(Map<String, dynamic> json) =>
      _$ProdutoFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$ProdutoToJson(this);
}
