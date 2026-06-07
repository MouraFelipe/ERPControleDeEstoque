import 'package:json_annotation/json_annotation.dart';

part 'pesquisa.g.dart';

// PesquisaPadrao
@JsonSerializable()
class PesquisaPadrao {
  final String query;

  PesquisaPadrao({required this.query});

  factory PesquisaPadrao.fromJson(Map<String, dynamic> json) =>
      _$PesquisaPadraoFromJson(json);
  Map<String, dynamic> toJson() => _$PesquisaPadraoToJson(this);
}

// PesquisaDescricaoCodBarra
@JsonSerializable()
class PesquisaDescricaoCodBarra {
  final String? descricao;
  final String? codBarra;

  PesquisaDescricaoCodBarra({this.descricao, this.codBarra});

  factory PesquisaDescricaoCodBarra.fromJson(Map<String, dynamic> json) =>
      _$PesquisaDescricaoCodBarraFromJson(json);
  Map<String, dynamic> toJson() => _$PesquisaDescricaoCodBarraToJson(this);
}

// PesquisaFuncionario
@JsonSerializable()
class PesquisaFuncionario {
  final String query;

  PesquisaFuncionario({required this.query});

  factory PesquisaFuncionario.fromJson(Map<String, dynamic> json) =>
      _$PesquisaFuncionarioFromJson(json);
  Map<String, dynamic> toJson() => _$PesquisaFuncionarioToJson(this);
}

// FiltroParaCompra
@JsonSerializable()
class FiltroParaCompra {
  final DateTime? dataInicio;
  final DateTime? dataFim;
  final int? quantidadeMin;
  final int? idProduto;
  final int? idFornecedor;

  FiltroParaCompra({
    this.dataInicio,
    this.dataFim,
    this.quantidadeMin,
    this.idProduto,
    this.idFornecedor,
  });

  factory FiltroParaCompra.fromJson(Map<String, dynamic> json) =>
      _$FiltroParaCompraFromJson(json);
  Map<String, dynamic> toJson() => _$FiltroParaCompraToJson(this);
}

// SolicitacaoCompra
@JsonSerializable()
class SolicitacaoCompra {
  final int idFornecedor;
  final int idProduto;
  final int idFuncionarioSolicitador;
  final int idFuncionarioAutenticador;
  final int quantidade;
  final DateTime data;

  SolicitacaoCompra({
    required this.idFornecedor,
    required this.idProduto,
    required this.idFuncionarioSolicitador,
    required this.idFuncionarioAutenticador,
    required this.quantidade,
    required this.data,
  });

  factory SolicitacaoCompra.fromJson(Map<String, dynamic> json) =>
      _$SolicitacaoCompraFromJson(json);
  Map<String, dynamic> toJson() => _$SolicitacaoCompraToJson(this);
}

// LoginRequest
@JsonSerializable()
class LoginRequest {
  final String email;
  final String senha;

  LoginRequest({required this.email, required this.senha});

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}

// AlterarSenhaRequest
@JsonSerializable()
class AlterarSenhaRequest {
  final int idFuncionario;
  final String email;
  final String senhaAtual;
  final String novaSenha;

  AlterarSenhaRequest({
    required this.idFuncionario,
    required this.email,
    required this.senhaAtual,
    required this.novaSenha,
  });

  factory AlterarSenhaRequest.fromJson(Map<String, dynamic> json) =>
      _$AlterarSenhaRequestFromJson(json);
  Map<String, dynamic> toJson() => _$AlterarSenhaRequestToJson(this);
}

// PesquisaEstoque
@JsonSerializable()
class PesquisaEstoque {
  final int idTipoEstoque;
  final String descricao;

  PesquisaEstoque({required this.idTipoEstoque, required this.descricao});

  factory PesquisaEstoque.fromJson(Map<String, dynamic> json) =>
      _$PesquisaEstoqueFromJson(json);
  Map<String, dynamic> toJson() => _$PesquisaEstoqueToJson(this);
}

// FiltroParaMovimentacaoEstoque
@JsonSerializable()
class FiltroParaMovimentacaoEstoque {
  final int? idEstoque;
  final int? idProduto;
  final int? idTipoMovimentacao;
  final DateTime? dataInicio;
  final DateTime? dataFim;

  FiltroParaMovimentacaoEstoque({
    this.idEstoque,
    this.idProduto,
    this.idTipoMovimentacao,
    this.dataInicio,
    this.dataFim,
  });

  factory FiltroParaMovimentacaoEstoque.fromJson(Map<String, dynamic> json) =>
      _$FiltroParaMovimentacaoEstoqueFromJson(json);
  Map<String, dynamic> toJson() => _$FiltroParaMovimentacaoEstoqueToJson(this);
}

// TransferenciaEstoqueRequest
@JsonSerializable()
class TransferenciaEstoqueRequest {
  final int? idProduto;
  final int? idEstoqueOrigem;
  final int? idEstoqueDestino;
  final int? quantidade;
  final int idFuncionarioSolicitador;

  TransferenciaEstoqueRequest({
    this.idProduto,
    this.idEstoqueOrigem,
    this.idEstoqueDestino,
    this.quantidade,
    required this.idFuncionarioSolicitador,
  });

  factory TransferenciaEstoqueRequest.fromJson(Map<String, dynamic> json) =>
      _$TransferenciaEstoqueRequestFromJson(json);
  Map<String, dynamic> toJson() => _$TransferenciaEstoqueRequestToJson(this);
}

// MovimentacaoProdutoRequest
@JsonSerializable()
class MovimentacaoProdutoRequest {
  final int? idProduto;
  final int? idEstoque;
  final int? quantidade;
  final int idFuncionarioSolicitador;
  final String? observacao;

  MovimentacaoProdutoRequest({
    this.idProduto,
    this.idEstoque,
    this.quantidade,
    required this.idFuncionarioSolicitador,
    this.observacao,
  });

  factory MovimentacaoProdutoRequest.fromJson(Map<String, dynamic> json) =>
      _$MovimentacaoProdutoRequestFromJson(json);
  Map<String, dynamic> toJson() => _$MovimentacaoProdutoRequestToJson(this);
}
