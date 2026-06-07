// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tipo_movimentacao_estoque.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TipoMovimentacaoEstoque _$TipoMovimentacaoEstoqueFromJson(
  Map<String, dynamic> json,
) => TipoMovimentacaoEstoque(
  idTipoMovimentacaoEstoque: (json['idTipoMovimentacaoEstoque'] as num).toInt(),
  descricao: json['descricao'] as String,
);

Map<String, dynamic> _$TipoMovimentacaoEstoqueToJson(
  TipoMovimentacaoEstoque instance,
) => <String, dynamic>{
  'idTipoMovimentacaoEstoque': instance.idTipoMovimentacaoEstoque,
  'descricao': instance.descricao,
};
