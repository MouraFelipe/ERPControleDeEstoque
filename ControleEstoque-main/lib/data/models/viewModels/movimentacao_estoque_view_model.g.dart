// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movimentacao_estoque_view_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovimentacaoEstoqueViewModel _$MovimentacaoEstoqueViewModelFromJson(
  Map<String, dynamic> json,
) => MovimentacaoEstoqueViewModel(
  idMovimentacaoEstoque: (json['idMovimentacaoEstoque'] as num).toInt(),
  quantidade: (json['quantidade'] as num).toDouble(),
  dataMovimentacao: DateTime.parse(json['dataMovimentacao'] as String),
  tipoMovimentacao: json['tipoMovimentacao'] as String,
  produtoNome: json['produtoNome'] as String,
  estoqueNome: json['estoqueNome'] as String,
  tipoEstoqueNome: json['tipoEstoqueNome'] as String,
  funcionarioSolicitador: json['funcionarioSolicitador'] as String,
  funcionarioAutenticador: json['funcionarioAutenticador'] as String?,
  observacao: json['observacao'] as String?,
);

Map<String, dynamic> _$MovimentacaoEstoqueViewModelToJson(
  MovimentacaoEstoqueViewModel instance,
) => <String, dynamic>{
  'idMovimentacaoEstoque': instance.idMovimentacaoEstoque,
  'quantidade': instance.quantidade,
  'dataMovimentacao': instance.dataMovimentacao.toIso8601String(),
  'tipoMovimentacao': instance.tipoMovimentacao,
  'produtoNome': instance.produtoNome,
  'estoqueNome': instance.estoqueNome,
  'tipoEstoqueNome': instance.tipoEstoqueNome,
  'funcionarioSolicitador': instance.funcionarioSolicitador,
  'funcionarioAutenticador': instance.funcionarioAutenticador,
  'observacao': instance.observacao,
};
