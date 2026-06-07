import 'package:json_annotation/json_annotation.dart';

part 'estoque_view_model.g.dart';

@JsonSerializable()
class EstoqueViewModel {
  final int idEstoque;
  final int idTipoEstoque;
  final String descricao;
  final String? descricaoTiposEstoque;

  EstoqueViewModel({
    required this.idEstoque,
    required this.idTipoEstoque,
    required this.descricao,
    this.descricaoTiposEstoque,
  });

  factory EstoqueViewModel.fromJson(Map<String, dynamic> json) =>
      _$EstoqueViewModelFromJson(json);
  Map<String, dynamic> toJson() => _$EstoqueViewModelToJson(this);
}
