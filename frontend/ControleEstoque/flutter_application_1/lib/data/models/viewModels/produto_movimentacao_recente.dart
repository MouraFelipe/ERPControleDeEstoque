import 'package:json_annotation/json_annotation.dart';

part 'produto_movimentacao_recente.g.dart';

@JsonSerializable()
class ProdutoMovimentacaoRecente {
  final int idMovimentacaoEstoque;
  final int quantidade;
  final DateTime dataHora;
  final String tipoMovimentacao;
  final String estoqueNome;
  final String solicitadorNome;
  final String? autenticadorNome;

  ProdutoMovimentacaoRecente({
    required this.idMovimentacaoEstoque,
    required this.quantidade,
    required this.dataHora,
    required this.tipoMovimentacao,
    required this.estoqueNome,
    required this.solicitadorNome,
    this.autenticadorNome,
  });

  factory ProdutoMovimentacaoRecente.fromJson(Map<String, dynamic> json) =>
      _$ProdutoMovimentacaoRecenteFromJson(json);

  Map<String, dynamic> toJson() => _$ProdutoMovimentacaoRecenteToJson(this);
}
