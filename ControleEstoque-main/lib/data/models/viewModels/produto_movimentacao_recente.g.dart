// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'produto_movimentacao_recente.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProdutoMovimentacaoRecente _$ProdutoMovimentacaoRecenteFromJson(
  Map<String, dynamic> json,
) => ProdutoMovimentacaoRecente(
  idMovimentacaoEstoque: (json['idMovimentacaoEstoque'] as num).toInt(),
  quantidade: (json['quantidade'] as num).toInt(),
  dataHora: DateTime.parse(json['dataHora'] as String),
  tipoMovimentacao: json['tipoMovimentacao'] as String,
  estoqueNome: json['estoqueNome'] as String,
  solicitadorNome: json['solicitadorNome'] as String,
  autenticadorNome: json['autenticadorNome'] as String?,
);

Map<String, dynamic> _$ProdutoMovimentacaoRecenteToJson(
  ProdutoMovimentacaoRecente instance,
) => <String, dynamic>{
  'idMovimentacaoEstoque': instance.idMovimentacaoEstoque,
  'quantidade': instance.quantidade,
  'dataHora': instance.dataHora.toIso8601String(),
  'tipoMovimentacao': instance.tipoMovimentacao,
  'estoqueNome': instance.estoqueNome,
  'solicitadorNome': instance.solicitadorNome,
  'autenticadorNome': instance.autenticadorNome,
};
