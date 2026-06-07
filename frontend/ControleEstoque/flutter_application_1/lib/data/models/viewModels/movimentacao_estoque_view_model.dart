import 'package:json_annotation/json_annotation.dart';

part 'movimentacao_estoque_view_model.g.dart';

@JsonSerializable()
class MovimentacaoEstoqueViewModel {
  final int idMovimentacaoEstoque;
  final double quantidade;
  final DateTime dataMovimentacao;
  final String tipoMovimentacao;
  final String produtoNome;
  final String estoqueNome;
  final String tipoEstoqueNome;
  final String funcionarioSolicitador;
  final String? funcionarioAutenticador;
  final String? observacao;
  final String? codBarras;

  MovimentacaoEstoqueViewModel({
    required this.idMovimentacaoEstoque,
    required this.quantidade,
    required this.dataMovimentacao,
    required this.tipoMovimentacao,
    required this.produtoNome,
    required this.estoqueNome,
    required this.tipoEstoqueNome,
    required this.funcionarioSolicitador,
    this.funcionarioAutenticador,
    this.observacao,
    this.codBarras,
  });

  factory MovimentacaoEstoqueViewModel.fromJson(Map<String, dynamic> json) {
    return MovimentacaoEstoqueViewModel(
      idMovimentacaoEstoque: json['idMovimentacaoEstoque'] ?? 0,
      quantidade: (json['quantidade'] ?? 0).toDouble(),
      dataMovimentacao: json['dataMovimentacao'] != null 
          ? DateTime.parse(json['dataMovimentacao']) 
          : DateTime.now(),
      tipoMovimentacao: json['tipoMovimentacao']?.toString() ?? '',
      produtoNome: json['produtoNome']?.toString() ?? '',
      estoqueNome: json['estoqueNome']?.toString() ?? '',
      tipoEstoqueNome: json['tipoEstoqueNome']?.toString() ?? '',
      funcionarioSolicitador: json['funcionarioSolicitador']?.toString() ?? '',
      funcionarioAutenticador: json['funcionarioAutenticador']?.toString(),
      observacao: json['observacao']?.toString(),
      codBarras: json['codBarras']?.toString() ?? json['CodBarras']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMovimentacaoEstoque': idMovimentacaoEstoque,
      'quantidade': quantidade,
      'dataMovimentacao': dataMovimentacao.toIso8601String(),
      'tipoMovimentacao': tipoMovimentacao,
      'produtoNome': produtoNome,
      'estoqueNome': estoqueNome,
      'tipoEstoqueNome': tipoEstoqueNome,
      'funcionarioSolicitador': funcionarioSolicitador,
      'funcionarioAutenticador': funcionarioAutenticador,
      'observacao': observacao,
      'codBarras': codBarras,
    };
  }
}
