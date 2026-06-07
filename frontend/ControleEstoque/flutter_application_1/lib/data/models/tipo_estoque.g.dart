// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tipo_estoque.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TipoEstoque _$TipoEstoqueFromJson(Map<String, dynamic> json) => TipoEstoque(
  idTipoEstoque: (json['idTipoEstoque'] as num).toInt(),
  descricao: json['descricao'] as String,
);

Map<String, dynamic> _$TipoEstoqueToJson(TipoEstoque instance) =>
    <String, dynamic>{
      'idTipoEstoque': instance.idTipoEstoque,
      'descricao': instance.descricao,
    };
