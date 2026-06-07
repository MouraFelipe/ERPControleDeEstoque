// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'funcionario_movimentacao_view_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FuncionarioMovimentacaoViewModel _$FuncionarioMovimentacaoViewModelFromJson(
  Map<String, dynamic> json,
) => FuncionarioMovimentacaoViewModel(
  idMovimentacaoEstoque: (json['idMovimentacaoEstoque'] as num).toInt(),
  quantidade: (json['quantidade'] as num).toInt(),
  dataHora: DateTime.parse(json['dataHora'] as String),
  produto: json['produto'] as String,
  estoque: json['estoque'] as String,
  tipoMovimentacao: json['tipoMovimentacao'] as String,
);

Map<String, dynamic> _$FuncionarioMovimentacaoViewModelToJson(
  FuncionarioMovimentacaoViewModel instance,
) => <String, dynamic>{
  'idMovimentacaoEstoque': instance.idMovimentacaoEstoque,
  'quantidade': instance.quantidade,
  'dataHora': instance.dataHora.toIso8601String(),
  'produto': instance.produto,
  'estoque': instance.estoque,
  'tipoMovimentacao': instance.tipoMovimentacao,
};
