import 'package:json_annotation/json_annotation.dart';

part 'compra.g.dart';

@JsonSerializable()
class Compra {
  final int idCompra;
  final int idFornecedor;
  final int idProduto;
  final DateTime data;
  final int quantidade;

  Compra({
    required this.idCompra,
    required this.idFornecedor,
    required this.idProduto,
    required this.data,
    required this.quantidade,
  });

  // _$CompraFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory Compra.fromJson(Map<String, dynamic> json) => _$CompraFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$CompraToJson(this);
}
