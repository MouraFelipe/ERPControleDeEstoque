import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/repositories/estoque_repository.dart';
import 'package:flutter_application_1/pages/reports/report_data.dart';
import 'package:flutter_application_1/pages/reports/report_exports.dart';
import 'package:flutter_application_1/pages/reports/report_styles.dart';
import 'package:flutter_application_1/pages/reports/report_widgets.dart';
import 'package:intl/intl.dart';

class ReportPage extends StatefulWidget {
  final String title;
  final List<dynamic>? items;
  final int? idEstoque;

  const ReportPage({
    super.key,
    required this.title,
    this.items,
    this.idEstoque,
  });

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _estoqueRepo = EstoqueRepository();
  final _dateFormat = DateFormat('dd/MM/yyyy');
  final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');

  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  DateTime? _from;
  DateTime? _to;

  bool get _isEstoqueDetailReport => widget.idEstoque != null;

  List<Map<String, dynamic>> get _filteredRows => ReportData.applyFilters(
    rows: _rows,
    from: _from,
    to: _to,
  );

  List<String> get _columns => ReportData.columns(
    rows: _filteredRows,
    isEstoqueDetailReport: _isEstoqueDetailReport,
  );

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    setState(() => _loading = true);

    try {
      if (widget.idEstoque != null) {
        final estoque = await _estoqueRepo.getEstoqueById(widget.idEstoque!);
        final produtos = await _estoqueRepo.getQuantidadeProdutosNoEstoque(
          widget.idEstoque!,
        );
        final movs = await _estoqueRepo.getMovimentacoesRecentes(
          widget.idEstoque!,
        );

        _rows = [
          ...produtos.map(
            (produto) => ReportData.normalizeEstoqueProduto(produto, estoque),
          ),
          ...movs.map(
            (mov) => ReportData.normalizeEstoqueMovimentacao(mov, estoque),
          ),
        ];
      } else if (widget.items != null) {
        _rows = widget.items!.map(ReportData.normalizeItem).toList();
      } else {
        _rows = [];
      }
    } catch (e) {
      _rows = [
        {'erro': e.toString()},
      ];
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _copyReport() async {
    await ReportExports.copyReport(
      title: widget.title,
      rows: _filteredRows,
      dateFormat: _dateFormat,
      dateTimeFormat: _dateTimeFormat,
    );
    if (!mounted) return;
    _showSnack('Relatorio copiado para a area de transferencia');
  }

  Future<void> _generatePdfAndShare() async {
    await ReportExports.sharePdf(
      title: widget.title,
      rows: _filteredRows,
      columns: _columns,
      dateFormat: _dateFormat,
      dateTimeFormat: _dateTimeFormat,
    );
  }

  Future<void> _exportCsv() async {
    if (_filteredRows.isEmpty) {
      _showSnack('Nenhum item para exportar');
      return;
    }

    await ReportExports.copyCsv(
      rows: _filteredRows,
      columns: _columns,
      dateFormat: _dateFormat,
      dateTimeFormat: _dateTimeFormat,
    );

    if (!mounted) return;
    _showSnack('CSV copiado para a area de transferencia');
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initialDate = isStart
        ? (_from ?? DateTime.now().subtract(const Duration(days: 30)))
        : (_to ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;
    setState(() {
      if (isStart) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _from = null;
      _to = null;
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _displayValue(dynamic value) {
    return ReportData.displayValue(
      value,
      dateFormat: _dateFormat,
      dateTimeFormat: _dateTimeFormat,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredRows;
    final metrics = ReportData.metrics(
      rows: _rows,
      filteredCount: items.length,
      isEstoqueDetailReport: _isEstoqueDetailReport,
    );
    final isWide = MediaQuery.of(context).size.width >= 760;

    return Scaffold(
      backgroundColor: ReportStyles.surface,
      appBar: AppBar(
        title: const Text('Relatorios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            tooltip: 'Exportar PDF',
            onPressed: _loading || items.isEmpty ? null : _generatePdfAndShare,
          ),
          IconButton(
            icon: const Icon(Icons.table_view_rounded),
            tooltip: 'Copiar CSV',
            onPressed: _loading || items.isEmpty ? null : _exportCsv,
          ),
          IconButton(
            icon: const Icon(Icons.copy_all_rounded),
            tooltip: 'Copiar relatorio',
            onPressed: _loading || items.isEmpty ? null : _copyReport,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: ReportStyles.primary),
            )
          : RefreshIndicator(
              onRefresh: _prepare,
              color: ReportStyles.primary,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ReportHero(
                            title: widget.title,
                            count: items.length,
                            dateTimeFormat: _dateTimeFormat,
                          ),
                          const SizedBox(height: 14),
                          ReportKpiRow(metrics: metrics),
                          const SizedBox(height: 14),
                          ReportFilters(
                            from: _from,
                            to: _to,
                            dateFormat: _dateFormat,
                            onPickStart: () => _pickDate(isStart: true),
                            onPickEnd: () => _pickDate(isStart: false),
                            onClear: _clearFilters,
                          ),
                          const SizedBox(height: 16),
                          ReportSectionTitle(label: _sectionTitle(items.length)),
                        ],
                      ),
                    ),
                  ),
                  if (items.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: ReportEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      sliver: isWide
                          ? SliverToBoxAdapter(
                              child: ReportTable(
                                rows: items,
                                columns: _columns,
                                displayKey: ReportData.displayKey,
                                displayValue: _displayValue,
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => ReportMobileCard(
                                  row: items[index],
                                  displayKey: ReportData.displayKey,
                                  displayValue: _displayValue,
                                ),
                                childCount: items.length,
                              ),
                            ),
                    ),
                ],
              ),
            ),
    );
  }

  String _sectionTitle(int count) {
    if (_isEstoqueDetailReport) return 'PRODUTOS E MOVIMENTACOES ($count)';
    return 'DADOS DO RELATORIO ($count)';
  }
}
