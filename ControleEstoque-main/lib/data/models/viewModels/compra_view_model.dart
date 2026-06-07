import 'package:json_annotation/json_annotation.dart';

part 'compra_view_model.g.dart';

@JsonSerializable()
class CompraViewModel {
  final int idCompra;
  final int idFornecedor;
  final int idProduto;
  final DateTime data;
  final int quantidade;
  final String? cnpj;
  final String? fornecedorNome;
  final String? produtoDescricao;
  final String? codBarras;

  CompraViewModel({
    required this.idCompra,
    required this.idFornecedor,
    required this.idProduto,
    required this.data,
    required this.quantidade,
    this.cnpj,
    this.fornecedorNome,
    this.produtoDescricao,
    this.codBarras,
  });

  factory CompraViewModel.fromJson(Map<String, dynamic> json) => _$CompraViewModelFromJson(json);
  Map<String, dynamic> toJson() => _$CompraViewModelToJson(this);
}
