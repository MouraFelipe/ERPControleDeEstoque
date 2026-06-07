// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compra_view_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompraViewModel _$CompraViewModelFromJson(Map<String, dynamic> json) =>
    CompraViewModel(
      idCompra: (json['idCompra'] as num).toInt(),
      idFornecedor: (json['idFornecedor'] as num).toInt(),
      idProduto: (json['idProduto'] as num).toInt(),
      data: DateTime.parse(json['data'] as String),
      quantidade: (json['quantidade'] as num).toInt(),
      cnpj: json['cnpj'] as String?,
      fornecedorNome: json['fornecedorNome'] as String?,
      produtoDescricao: json['produtoDescricao'] as String?,
      codBarras: json['codBarras'] as String?,
    );

Map<String, dynamic> _$CompraViewModelToJson(CompraViewModel instance) =>
    <String, dynamic>{
      'idCompra': instance.idCompra,
      'idFornecedor': instance.idFornecedor,
      'idProduto': instance.idProduto,
      'data': instance.data.toIso8601String(),
      'quantidade': instance.quantidade,
      'cnpj': instance.cnpj,
      'fornecedorNome': instance.fornecedorNome,
      'produtoDescricao': instance.produtoDescricao,
      'codBarras': instance.codBarras,
    };
