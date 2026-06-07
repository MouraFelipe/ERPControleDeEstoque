import 'package:json_annotation/json_annotation.dart';

part 'funcionario_movimentacao_view_model.g.dart';

@JsonSerializable()
class FuncionarioMovimentacaoViewModel {
  final int idMovimentacaoEstoque;
  final int quantidade;
  final DateTime dataHora;
  final String produto;
  final String estoque;
  final String tipoMovimentacao;

  FuncionarioMovimentacaoViewModel({
    required this.idMovimentacaoEstoque,
    required this.quantidade,
    required this.dataHora,
    required this.produto,
    required this.estoque,
    required this.tipoMovimentacao,
  });

  factory FuncionarioMovimentacaoViewModel.fromJson(Map<String, dynamic> json) => _$FuncionarioMovimentacaoViewModelFromJson(json);
  Map<String, dynamic> toJson() => _$FuncionarioMovimentacaoViewModelToJson(this);
}
