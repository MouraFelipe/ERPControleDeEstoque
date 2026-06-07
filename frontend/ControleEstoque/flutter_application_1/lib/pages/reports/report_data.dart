import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/compra_view_model.dart';
import 'package:flutter_application_1/data/models/viewModels/estoque_view_model.dart';
import 'package:flutter_application_1/pages/reports/report_styles.dart';
import 'package:intl/intl.dart';

class ReportMetric {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const ReportMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class ReportData {
  static Map<String, dynamic> normalizeItem(dynamic item) {
    if (item is CompraViewModel) return item.toJson();
    if (item is EstoqueViewModel) return item.toJson();
    if (item is Map) return Map<String, dynamic>.from(item);
    return {'item': item.toString()};
  }

  static Map<String, dynamic> normalizeEstoqueProduto(
    dynamic item,
    EstoqueViewModel? estoque,
  ) {
    final map = _stringKeyMap(item);

    return _compactRow({
      'categoria': 'Produto',
      'produtoDescricao': _valueFor(map, [
        'produtoDescricao',
        'Descricao',
        'descricao',
        'Produto',
        'produto',
      ]),
      'codBarras': _valueFor(map, ['codBarras', 'CodBarras', 'codigoBarras']),
      'quantidadeDisponivel': _valueFor(map, [
        'quantidadeDisponivel',
        'QuantidadeFinal',
        'quantidadeFinal',
        'quantidade',
        'Quantidade',
      ]),
      'local': estoque?.descricao,
      'tipoEstoque': estoque?.descricaoTiposEstoque,
    });
  }

  static Map<String, dynamic> normalizeEstoqueMovimentacao(
    dynamic item,
    EstoqueViewModel? estoque,
  ) {
    final map = _stringKeyMap(item);

    return _compactRow({
      'categoria': 'Movimentacao',
      'produtoDescricao': _valueFor(map, [
        'produtoDescricao',
        'Produto',
        'produto',
        'Descricao',
        'descricao',
      ]),
      'tipoMovimentacao': _valueFor(map, [
        'tipoMovimentacao',
        'TipoMovimentacao',
      ]),
      'quantidade': _valueFor(map, ['quantidade', 'Quantidade']),
      'data': _valueFor(map, ['data', 'DataHora', 'dataHora']),
      'local': estoque?.descricao,
      'solicitador': _valueFor(map, ['solicitadorNome', 'SolicitadorNome']),
      'autenticador': _valueFor(map, ['autenticadorNome', 'AutenticadorNome']),
    });
  }

  static List<Map<String, dynamic>> applyFilters({
    required List<Map<String, dynamic>> rows,
    required DateTime? from,
    required DateTime? to,
  }) {
    if (from == null && to == null) return rows;

    final start = from ?? DateTime.fromMillisecondsSinceEpoch(0);
    final end = to == null
        ? DateTime.now().add(const Duration(days: 1))
        : DateTime(to.year, to.month, to.day, 23, 59, 59);

    return rows.where((row) {
      final date = extractDate(row);
      if (date == null) return true;
      return !date.isBefore(start) && !date.isAfter(end);
    }).toList();
  }

  static DateTime? extractDate(Map<String, dynamic> row) {
    for (final key in row.keys) {
      if (key.toString().toLowerCase().contains('data')) {
        final parsed = parseDate(row[key]);
        if (parsed != null) return parsed;
      }
    }

    final values = row.values.map((v) => v?.toString() ?? '').join(' ');
    final isoMatch = RegExp(r'\d{4}-\d{2}-\d{2}').firstMatch(values);
    if (isoMatch != null) return parseDate(isoMatch.group(0));
    return null;
  }

  static DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  static String displayKey(String key) {
    const labels = {
      'idCompra': 'Compra',
      'idFornecedor': 'Fornecedor ID',
      'idProduto': 'Produto ID',
      'data': 'Data',
      'quantidade': 'Qtd.',
      'cnpj': 'CNPJ',
      'fornecedorNome': 'Fornecedor',
      'produtoDescricao': 'Produto',
      'codBarras': 'Cod. Barras',
      'descricao': 'Descricao',
      'tipo': 'Tipo',
      'categoria': 'Categoria',
      'idEstoque': 'Estoque',
      'local': 'Local',
      'tipoEstoque': 'Tipo do local',
      'quantidadeDisponivel': 'Qtd. disponivel',
      'tipoMovimentacao': 'Movimentacao',
      'dataHora': 'Data/Hora',
      'solicitador': 'Solicitador',
      'autenticador': 'Autenticador',
      'idMovimentacaoEstoque': 'Movimentacao',
      'dataMovimentacao': 'Data/Hora',
      'produtoNome': 'Produto',
      'estoqueNome': 'Estoque',
      'tipoEstoqueNome': 'Tipo de estoque',
      'funcionarioSolicitador': 'Solicitador',
      'funcionarioAutenticador': 'Autenticador',
      'observacao': 'Observacao',
    };
    return labels[key] ?? key;
  }

  static String displayValue(
    dynamic value, {
    required DateFormat dateFormat,
    required DateFormat dateTimeFormat,
  }) {
    final date = parseDate(value);
    if (date != null && value.toString().contains('-')) {
      final raw = value.toString();
      return raw.contains(':') || raw.contains('T')
          ? dateTimeFormat.format(date)
          : dateFormat.format(date);
    }
    if (value is num) {
      final isInteger = value % 1 == 0;
      return isInteger ? value.toInt().toString() : value.toString();
    }
    return (value ?? '-').toString();
  }

  static bool isMovimentacaoReport(List<Map<String, dynamic>> rows) {
    return rows.any(
      (row) =>
          row.containsKey('idMovimentacaoEstoque') ||
          row.containsKey('dataMovimentacao') ||
          row.containsKey('tipoEstoqueNome'),
    );
  }

  static bool isMovement(Map<String, dynamic> row) {
    final category = row['categoria']?.toString().toLowerCase() ?? '';
    return category.contains('movimenta') || row.containsKey('tipoMovimentacao');
  }

  static bool isEntrada(Map<String, dynamic> row) {
    final tipo = row['tipoMovimentacao']?.toString().toLowerCase() ?? '';
    return tipo.contains('entrada') || tipo.contains('compra');
  }

  static List<String> columns({
    required List<Map<String, dynamic>> rows,
    required bool isEstoqueDetailReport,
  }) {
    final movimentacaoReport = isMovimentacaoReport(rows);
    final List<String> priority;

    if (isEstoqueDetailReport) {
      priority = [
        'categoria',
        'produtoDescricao',
        'codBarras',
        'quantidadeDisponivel',
        'tipoMovimentacao',
        'quantidade',
        'data',
        'local',
      ];
    } else if (movimentacaoReport) {
      priority = [
        'idMovimentacaoEstoque',
        'produtoNome',
        'tipoMovimentacao',
        'quantidade',
        'dataMovimentacao',
        'estoqueNome',
        'tipoEstoqueNome',
        'funcionarioSolicitador',
      ];
    } else {
      priority = [
        'idCompra',
        'categoria',
        'produtoDescricao',
        'fornecedorNome',
        'local',
        'tipoEstoque',
        'quantidadeDisponivel',
        'quantidade',
        'data',
        'tipoMovimentacao',
        'codBarras',
        'tipo',
        'descricao',
      ];
    }

    final keys = <String>{};
    for (final row in rows) {
      keys.addAll(row.keys.map((k) => k.toString()));
    }
    final ordered = priority.where(keys.contains).toList();
    ordered.addAll(keys.where((key) => !ordered.contains(key)));
    return ordered.take(8).toList();
  }

  static List<ReportMetric> metrics({
    required List<Map<String, dynamic>> rows,
    required int filteredCount,
    required bool isEstoqueDetailReport,
  }) {
    final movimentacaoReport = isMovimentacaoReport(rows);

    if (isEstoqueDetailReport) {
      return [
        ReportMetric(
          label: 'Produtos',
          value: _produtosNoRelatorio(rows).toString(),
          icon: Icons.inventory_2_rounded,
          color: ReportStyles.primary,
        ),
        ReportMetric(
          label: 'Unidades',
          value: _totalQuantidade(rows, isEstoqueDetailReport).toString(),
          icon: Icons.numbers_rounded,
          color: ReportStyles.accent,
        ),
        ReportMetric(
          label: 'Movimentacoes',
          value: rows.where(isMovement).length.toString(),
          icon: Icons.sync_alt_rounded,
          color: ReportStyles.indigo,
        ),
      ];
    }

    if (movimentacaoReport) {
      return [
        ReportMetric(
          label: 'Registros',
          value: filteredCount.toString(),
          icon: Icons.swap_horiz_rounded,
          color: ReportStyles.primary,
        ),
        ReportMetric(
          label: 'Unidades',
          value: _totalQuantidade(rows, isEstoqueDetailReport).toString(),
          icon: Icons.inventory_2_rounded,
          color: ReportStyles.accent,
        ),
        ReportMetric(
          label: 'Estoques',
          value: _estoquesUnicos(rows).toString(),
          icon: Icons.warehouse_rounded,
          color: ReportStyles.indigo,
        ),
      ];
    }

    return [
      ReportMetric(
        label: 'Registros',
        value: filteredCount.toString(),
        icon: Icons.receipt_long_rounded,
        color: ReportStyles.primary,
      ),
      ReportMetric(
        label: 'Unidades',
        value: _totalQuantidade(rows, isEstoqueDetailReport).toString(),
        icon: Icons.inventory_2_rounded,
        color: ReportStyles.accent,
      ),
      ReportMetric(
        label: 'Fornecedores',
        value: _fornecedoresUnicos(rows).toString(),
        icon: Icons.business_rounded,
        color: ReportStyles.indigo,
      ),
    ];
  }

  static String rowSubtitle(
    Map<String, dynamic> row,
    String Function(dynamic value) displayValue,
  ) {
    final parts = <String>[
      if (row['tipoMovimentacao'] != null) displayValue(row['tipoMovimentacao']),
      if (row['codBarras'] != null) displayValue(row['codBarras']),
      if (row['data'] != null) displayValue(row['data']),
      if (row['dataMovimentacao'] != null) displayValue(row['dataMovimentacao']),
      if (row['local'] != null) displayValue(row['local']),
      if (row['estoqueNome'] != null) displayValue(row['estoqueNome']),
    ];
    return parts.take(2).join(' - ');
  }

  static Color rowColor(Map<String, dynamic> row) {
    if (isMovement(row)) {
      return isEntrada(row) ? ReportStyles.accent : ReportStyles.danger;
    }
    return ReportStyles.primary;
  }

  static IconData rowIcon(Map<String, dynamic> row) {
    if (isMovement(row)) {
      return isEntrada(row)
          ? Icons.arrow_downward_rounded
          : Icons.arrow_upward_rounded;
    }
    return Icons.inventory_2_rounded;
  }

  static String? quantityText(
    Map<String, dynamic> row,
    String Function(dynamic value) displayValue,
  ) {
    final value = row['quantidadeDisponivel'] ?? row['quantidade'];
    if (value == null) return null;

    final formatted = displayValue(value);
    if (!isMovement(row)) return '$formatted un.';

    final prefix = isEntrada(row) ? '+' : '-';
    return '$prefix $formatted';
  }

  static Iterable<MapEntry<String, dynamic>> visibleEntries(
    Map<String, dynamic> row,
  ) {
    const hidden = {
      'produtoDescricao',
      'produtoNome',
      'descricao',
      'quantidade',
      'quantidadeDisponivel',
    };
    return row.entries.where((entry) => !hidden.contains(entry.key));
  }

  static Map<String, dynamic> _stringKeyMap(dynamic item) {
    if (item is! Map) return {};
    return item.map((key, value) => MapEntry(key.toString(), value));
  }

  static dynamic _valueFor(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (map.containsKey(key)) return map[key];
    }

    final lowerKeys = {
      for (final entry in map.entries) entry.key.toLowerCase(): entry.value,
    };
    for (final key in keys) {
      final value = lowerKeys[key.toLowerCase()];
      if (value != null) return value;
    }
    return null;
  }

  static Map<String, dynamic> _compactRow(Map<String, dynamic> row) {
    row.removeWhere((key, value) {
      if (value == null) return true;
      if (value is String) return value.trim().isEmpty;
      return false;
    });
    return row;
  }

  static int _totalQuantidade(
    List<Map<String, dynamic>> rows,
    bool isEstoqueDetailReport,
  ) {
    return rows.fold<int>(0, (sum, row) {
      if (isEstoqueDetailReport && isMovement(row)) return sum;
      final value = row['quantidadeDisponivel'] ?? row['quantidade'];
      if (value is int) return sum + value;
      if (value is num) return sum + value.toInt();
      final text = value?.toString().split('.').first ?? '';
      return sum + (int.tryParse(text) ?? 0);
    });
  }

  static int _produtosNoRelatorio(List<Map<String, dynamic>> rows) {
    return rows.where((row) {
      final category = row['categoria']?.toString().toLowerCase() ?? '';
      return category.contains('produto');
    }).length;
  }

  static int _fornecedoresUnicos(List<Map<String, dynamic>> rows) {
    return rows
        .map((row) => row['fornecedorNome'] ?? row['idFornecedor'])
        .where((value) => value != null && value.toString().trim().isNotEmpty)
        .toSet()
        .length;
  }

  static int _estoquesUnicos(List<Map<String, dynamic>> rows) {
    return rows
        .map((row) => row['estoqueNome'] ?? row['local'] ?? row['idEstoque'])
        .where((value) => value != null && value.toString().trim().isNotEmpty)
        .toSet()
        .length;
  }
}
