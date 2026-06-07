// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'funcionario.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Funcionario _$FuncionarioFromJson(Map<String, dynamic> json) => Funcionario(
  idFuncionario: (json['idFuncionario'] as num).toInt(),
  nome: json['nome'] as String,
  setor: json['setor'] as String,
  email: json['email'] as String,
  senha: json['senha'] as String?,
);

Map<String, dynamic> _$FuncionarioToJson(Funcionario instance) =>
    <String, dynamic>{
      'idFuncionario': instance.idFuncionario,
      'nome': instance.nome,
      'setor': instance.setor,
      'email': instance.email,
      'senha': instance.senha,
    };
