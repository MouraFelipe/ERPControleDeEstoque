// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'estoque_view_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EstoqueViewModel _$EstoqueViewModelFromJson(Map<String, dynamic> json) =>
    EstoqueViewModel(
      idEstoque: (json['idEstoque'] as num).toInt(),
      idTipoEstoque: (json['idTipoEstoque'] as num).toInt(),
      descricao: json['descricao'] as String,
      descricaoTiposEstoque: json['descricaoTiposEstoque'] as String?,
    );

Map<String, dynamic> _$EstoqueViewModelToJson(EstoqueViewModel instance) =>
    <String, dynamic>{
      'idEstoque': instance.idEstoque,
      'idTipoEstoque': instance.idTipoEstoque,
      'descricao': instance.descricao,
      'descricaoTiposEstoque': instance.descricaoTiposEstoque,
    };
