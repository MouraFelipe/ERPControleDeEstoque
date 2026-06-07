import 'package:json_annotation/json_annotation.dart';

part 'movimentacao_estoque.g.dart';

@JsonSerializable()
class MovimentacaoEstoque {
  final int idMovimentacaoEstoque;
  final int? idEstoque;
  final int? idTipoMovimentacaoEstoque;
  final int? idFuncionarioSolicitador;
  final int? idFuncionarioAutenticador;
  final int? idProduto;
  final int? quantidade;
  final DateTime? dataHora;
  final String? observacao;
  final String? senhaFuncionarioAutenticador;

  MovimentacaoEstoque({
    required this.idMovimentacaoEstoque,
    this.idEstoque,
    this.idTipoMovimentacaoEstoque,
    this.idFuncionarioSolicitador,
    this.idFuncionarioAutenticador,
    this.idProduto,
    this.quantidade,
    this.dataHora,
    this.observacao,
    this.senhaFuncionarioAutenticador,
  });

  // _$MovimentacaoEstoqueFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory MovimentacaoEstoque.fromJson(Map<String, dynamic> json) =>
      _$MovimentacaoEstoqueFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$MovimentacaoEstoqueToJson(this);
}
