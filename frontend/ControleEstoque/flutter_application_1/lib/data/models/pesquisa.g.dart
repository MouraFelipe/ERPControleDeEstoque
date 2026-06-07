// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pesquisa.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PesquisaPadrao _$PesquisaPadraoFromJson(Map<String, dynamic> json) =>
    PesquisaPadrao(query: json['query'] as String);

Map<String, dynamic> _$PesquisaPadraoToJson(PesquisaPadrao instance) =>
    <String, dynamic>{'query': instance.query};

PesquisaDescricaoCodBarra _$PesquisaDescricaoCodBarraFromJson(
  Map<String, dynamic> json,
) => PesquisaDescricaoCodBarra(
  descricao: json['descricao'] as String?,
  codBarra: json['codBarra'] as String?,
);

Map<String, dynamic> _$PesquisaDescricaoCodBarraToJson(
  PesquisaDescricaoCodBarra instance,
) => <String, dynamic>{
  'descricao': instance.descricao,
  'codBarra': instance.codBarra,
};

PesquisaFuncionario _$PesquisaFuncionarioFromJson(Map<String, dynamic> json) =>
    PesquisaFuncionario(query: json['query'] as String);

Map<String, dynamic> _$PesquisaFuncionarioToJson(
  PesquisaFuncionario instance,
) => <String, dynamic>{'query': instance.query};

FiltroParaCompra _$FiltroParaCompraFromJson(Map<String, dynamic> json) =>
    FiltroParaCompra(
      dataInicio: json['dataInicio'] == null
          ? null
          : DateTime.parse(json['dataInicio'] as String),
      dataFim: json['dataFim'] == null
          ? null
          : DateTime.parse(json['dataFim'] as String),
      quantidadeMin: (json['quantidadeMin'] as num?)?.toInt(),
      idProduto: (json['idProduto'] as num?)?.toInt(),
      idFornecedor: (json['idFornecedor'] as num?)?.toInt(),
    );

Map<String, dynamic> _$FiltroParaCompraToJson(FiltroParaCompra instance) =>
    <String, dynamic>{
      'dataInicio': instance.dataInicio?.toIso8601String(),
      'dataFim': instance.dataFim?.toIso8601String(),
      'quantidadeMin': instance.quantidadeMin,
      'idProduto': instance.idProduto,
      'idFornecedor': instance.idFornecedor,
    };

SolicitacaoCompra _$SolicitacaoCompraFromJson(
  Map<String, dynamic> json,
) => SolicitacaoCompra(
  idFornecedor: (json['idFornecedor'] as num).toInt(),
  idProduto: (json['idProduto'] as num).toInt(),
  idFuncionarioAutenticador: (json['idFuncionarioAutenticador'] as num).toInt(),
  idFuncionarioSolicitador: (json['idFuncionarioSolicitador'] as num).toInt(),
  quantidade: (json['quantidade'] as num).toInt(),
  data: DateTime.parse(json['data'] as String),
);

Map<String, dynamic> _$SolicitacaoCompraToJson(SolicitacaoCompra instance) =>
    <String, dynamic>{
      'idFornecedor': instance.idFornecedor,
      'idProduto': instance.idProduto,
      'idFuncionarioAutenticador': instance.idFuncionarioAutenticador,
      'idFuncionarioSolicitador': instance.idFuncionarioSolicitador,
      'quantidade': instance.quantidade,
      'data': instance.data.toIso8601String(),
    };

LoginRequest _$LoginRequestFromJson(Map<String, dynamic> json) => LoginRequest(
  email: json['email'] as String,
  senha: json['senha'] as String,
);

Map<String, dynamic> _$LoginRequestToJson(LoginRequest instance) =>
    <String, dynamic>{'email': instance.email, 'senha': instance.senha};

AlterarSenhaRequest _$AlterarSenhaRequestFromJson(Map<String, dynamic> json) =>
    AlterarSenhaRequest(
      idFuncionario: (json['idFuncionario'] as num).toInt(),
      email: json['email'] as String,
      senhaAtual: json['senhaAtual'] as String,
      novaSenha: json['novaSenha'] as String,
    );

Map<String, dynamic> _$AlterarSenhaRequestToJson(
  AlterarSenhaRequest instance,
) => <String, dynamic>{
  'idFuncionario': instance.idFuncionario,
  'email': instance.email,
  'senhaAtual': instance.senhaAtual,
  'novaSenha': instance.novaSenha,
};

PesquisaEstoque _$PesquisaEstoqueFromJson(Map<String, dynamic> json) =>
    PesquisaEstoque(
      idTipoEstoque: (json['idTipoEstoque'] as num).toInt(),
      descricao: json['descricao'] as String,
    );

Map<String, dynamic> _$PesquisaEstoqueToJson(PesquisaEstoque instance) =>
    <String, dynamic>{
      'idTipoEstoque': instance.idTipoEstoque,
      'descricao': instance.descricao,
    };

FiltroParaMovimentacaoEstoque _$FiltroParaMovimentacaoEstoqueFromJson(
  Map<String, dynamic> json,
) => FiltroParaMovimentacaoEstoque(
  idEstoque: (json['idEstoque'] as num?)?.toInt(),
  idProduto: (json['idProduto'] as num?)?.toInt(),
  idTipoMovimentacao: (json['idTipoMovimentacao'] as num?)?.toInt(),
  dataInicio: json['dataInicio'] == null
      ? null
      : DateTime.parse(json['dataInicio'] as String),
  dataFim: json['dataFim'] == null
      ? null
      : DateTime.parse(json['dataFim'] as String),
);

Map<String, dynamic> _$FiltroParaMovimentacaoEstoqueToJson(
  FiltroParaMovimentacaoEstoque instance,
) => <String, dynamic>{
  'idEstoque': instance.idEstoque,
  'idProduto': instance.idProduto,
  'idTipoMovimentacao': instance.idTipoMovimentacao,
  'dataInicio': instance.dataInicio?.toIso8601String(),
  'dataFim': instance.dataFim?.toIso8601String(),
};

TransferenciaEstoqueRequest _$TransferenciaEstoqueRequestFromJson(
  Map<String, dynamic> json,
) => TransferenciaEstoqueRequest(
  idProduto: (json['idProduto'] as num?)?.toInt(),
  idEstoqueOrigem: (json['idEstoqueOrigem'] as num?)?.toInt(),
  idEstoqueDestino: (json['idEstoqueDestino'] as num?)?.toInt(),
  quantidade: (json['quantidade'] as num?)?.toInt(),
  idFuncionarioSolicitador: (json['idFuncionarioSolicitador'] as num).toInt(),
);

Map<String, dynamic> _$TransferenciaEstoqueRequestToJson(
  TransferenciaEstoqueRequest instance,
) => <String, dynamic>{
  'idProduto': instance.idProduto,
  'idEstoqueOrigem': instance.idEstoqueOrigem,
  'idEstoqueDestino': instance.idEstoqueDestino,
  'quantidade': instance.quantidade,
  'idFuncionarioSolicitador': instance.idFuncionarioSolicitador,
};

MovimentacaoProdutoRequest _$MovimentacaoProdutoRequestFromJson(
  Map<String, dynamic> json,
) => MovimentacaoProdutoRequest(
  idProduto: (json['idProduto'] as num?)?.toInt(),
  idEstoque: (json['idEstoque'] as num?)?.toInt(),
  quantidade: (json['quantidade'] as num?)?.toInt(),
  idFuncionarioSolicitador: (json['idFuncionarioSolicitador'] as num).toInt(),
  observacao: json['observacao'] as String?,
);

Map<String, dynamic> _$MovimentacaoProdutoRequestToJson(
  MovimentacaoProdutoRequest instance,
) => <String, dynamic>{
  'idProduto': instance.idProduto,
  'idEstoque': instance.idEstoque,
  'quantidade': instance.quantidade,
  'idFuncionarioSolicitador': instance.idFuncionarioSolicitador,
  'observacao': instance.observacao,
};
