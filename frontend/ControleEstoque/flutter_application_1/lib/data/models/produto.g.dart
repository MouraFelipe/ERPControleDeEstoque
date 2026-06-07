// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'produto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Produto _$ProdutoFromJson(Map<String, dynamic> json) => Produto(
  idProduto: (json['idProduto'] as num?)?.toInt(),
  codBarras: json['codBarras'] as String,
  descricao: json['descricao'] as String,
);

Map<String, dynamic> _$ProdutoToJson(Produto instance) => <String, dynamic>{
  'idProduto': instance.idProduto,
  'codBarras': instance.codBarras,
  'descricao': instance.descricao,
};
