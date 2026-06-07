part of 'fornecedor.dart';

Fornecedor _$FornecedorFromJson(Map<String, dynamic> json) => Fornecedor(
  idFornecedor: (json['idFornecedor'] as num?)?.toInt() ?? 0,
  cnpj: json['cnpj'] as String,
  nome: json['nome'] as String,
);

Map<String, dynamic> _$FornecedorToJson(Fornecedor instance) =>
    <String, dynamic>{
      'idFornecedor': instance.idFornecedor,
      'cnpj': instance.cnpj,
      'nome': instance.nome,
    };
