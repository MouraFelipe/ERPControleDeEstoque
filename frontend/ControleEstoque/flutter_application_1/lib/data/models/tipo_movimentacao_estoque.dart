import 'package:json_annotation/json_annotation.dart';

part 'tipo_movimentacao_estoque.g.dart';

@JsonSerializable()
class TipoMovimentacaoEstoque {
  final int idTipoMovimentacaoEstoque;
  final String descricao;

  TipoMovimentacaoEstoque({
    required this.idTipoMovimentacaoEstoque,
    required this.descricao,
  });

  // _$TipoMovimentacaoEstoqueFromJson: Função automática gerada para fabricar o objeto a partir de um JSON
  factory TipoMovimentacaoEstoque.fromJson(Map<String, dynamic> json) => _$TipoMovimentacaoEstoqueFromJson(json);

  // 'this': Passa esta instância atual para ser convertida em JSON pela função automática
  Map<String, dynamic> toJson() => _$TipoMovimentacaoEstoqueToJson(this);
}
