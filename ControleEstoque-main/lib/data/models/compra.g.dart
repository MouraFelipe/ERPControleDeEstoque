part of 'compra.dart';

Compra _$CompraFromJson(Map<String, dynamic> json) => Compra(
  idCompra: (json['idCompra'] as num).toInt(),
  idFornecedor: (json['idFornecedor'] as num).toInt(),
  idProduto: (json['idProduto'] as num).toInt(),
  data: DateTime.parse(json['data'] as String),
  quantidade: (json['quantidade'] as num).toInt(),
);

Map<String, dynamic> _$CompraToJson(Compra instance) => <String, dynamic>{
  'idCompra': instance.idCompra,
  'idFornecedor': instance.idFornecedor,
  'idProduto': instance.idProduto,
  'data': instance.data.toIso8601String(),
  'quantidade': instance.quantidade,
};
