part of 'estoque.dart';

Estoque _$EstoqueFromJson(Map<String, dynamic> json) => Estoque(
  idEstoque: (json['idEstoque'] as num).toInt(),
  idTipoEstoque: (json['idTipoEstoque'] as num).toInt(),
  descricao: json['descricao'] as String,
);

Map<String, dynamic> _$EstoqueToJson(Estoque instance) => <String, dynamic>{
  'idEstoque': instance.idEstoque,
  'idTipoEstoque': instance.idTipoEstoque,
  'descricao': instance.descricao,
};
