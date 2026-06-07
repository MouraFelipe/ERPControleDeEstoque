// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movimentacao_estoque.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovimentacaoEstoque _$MovimentacaoEstoqueFromJson(Map<String, dynamic> json) =>
    MovimentacaoEstoque(
      idMovimentacaoEstoque: (json['idMovimentacaoEstoque'] as num).toInt(),
      idEstoque: (json['idEstoque'] as num?)?.toInt(),
      idTipoMovimentacaoEstoque: (json['idTipoMovimentacaoEstoque'] as num?)
          ?.toInt(),
      idFuncionarioSolicitador: (json['idFuncionarioSolicitador'] as num?)
          ?.toInt(),
      idFuncionarioAutenticador: (json['idFuncionarioAutenticador'] as num?)
          ?.toInt(),
      idProduto: (json['idProduto'] as num?)?.toInt(),
      quantidade: (json['quantidade'] as num?)?.toInt(),
      dataHora: json['dataHora'] == null
          ? null
          : DateTime.parse(json['dataHora'] as String),
      observacao: json['observacao'] as String?,
      senhaFuncionarioAutenticador:
          json['senhaFuncionarioAutenticador'] as String?,
    );

Map<String, dynamic> _$MovimentacaoEstoqueToJson(
  MovimentacaoEstoque instance,
) => <String, dynamic>{
  'idMovimentacaoEstoque': instance.idMovimentacaoEstoque,
  'idEstoque': instance.idEstoque,
  'idTipoMovimentacaoEstoque': instance.idTipoMovimentacaoEstoque,
  'idFuncionarioSolicitador': instance.idFuncionarioSolicitador,
  'idFuncionarioAutenticador': instance.idFuncionarioAutenticador,
  'idProduto': instance.idProduto,
  'quantidade': instance.quantidade,
  'dataHora': instance.dataHora?.toIso8601String(),
  'observacao': instance.observacao,
  'senhaFuncionarioAutenticador': instance.senhaFuncionarioAutenticador,
};
