import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/pages/reports/report_data.dart';
import 'package:flutter_application_1/pages/reports/report_styles.dart';
import 'package:intl/intl.dart';

class ReportHero extends StatelessWidget {
  final String title;
  final int count;
  final DateFormat dateTimeFormat;

  const ReportHero({
    super.key,
    required this.title,
    required this.count,
    required this.dateTimeFormat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ReportStyles.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ReportStyles.primary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.analytics_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Atualizado em ${dateTimeFormat.format(DateTime.now())}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: ReportStyles.accent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count itens',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportKpiRow extends StatelessWidget {
  final List<ReportMetric> metrics;

  const ReportKpiRow({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        final cards = metrics.map((metric) => ReportMetricCard(metric: metric));

        if (compact) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: cards
                  .map((card) => SizedBox(width: 210, child: card))
                  .toList(),
            ),
          );
        }

        return Row(
          children: cards.map((card) => Expanded(child: card)).toList(),
        );
      },
    );
  }
}

class ReportMetricCard extends StatelessWidget {
  final ReportMetric metric;

  const ReportMetricCard({super.key, required this.metric});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 178),
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ReportStyles.line),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: metric.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(metric.icon, color: metric.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.value,
                  style: TextStyle(
                    color: metric.color,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ReportStyles.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReportFilters extends StatelessWidget {
  final DateTime? from;
  final DateTime? to;
  final DateFormat dateFormat;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onClear;

  const ReportFilters({
    super.key,
    required this.from,
    required this.to,
    required this.dateFormat,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ReportStyles.line),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _DateButton(
            label: from == null ? 'Data inicial' : dateFormat.format(from!),
            icon: Icons.event_available_rounded,
            onPressed: onPickStart,
          ),
          _DateButton(
            label: to == null ? 'Data final' : dateFormat.format(to!),
            icon: Icons.event_rounded,
            onPressed: onPickEnd,
          ),
          TextButton.icon(
            onPressed: from == null && to == null ? null : onClear,
            icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
            label: const Text('Limpar'),
          ),
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _DateButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: ReportStyles.primary,
        side: const BorderSide(color: ReportStyles.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
    );
  }
}

class ReportSectionTitle extends StatelessWidget {
  final String label;

  const ReportSectionTitle({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: ReportStyles.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: ReportStyles.primary,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class ReportTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;
  final List<String> columns;
  final String Function(String key) displayKey;
  final String Function(dynamic value) displayValue;

  const ReportTable({
    super.key,
    required this.rows,
    required this.columns,
    required this.displayKey,
    required this.displayValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ReportStyles.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
            dataRowMinHeight: 54,
            dataRowMaxHeight: 72,
            columnSpacing: 28,
            columns: columns
                .map(
                  (key) => DataColumn(
                    label: Text(
                      displayKey(key).toUpperCase(),
                      style: const TextStyle(
                        color: ReportStyles.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                )
                .toList(),
            rows: rows
                .map(
                  (row) => DataRow(
                    cells: columns
                        .map(
                          (key) => DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 220),
                              child: Text(
                                displayValue(row[key]),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: ReportStyles.text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class ReportMobileCard extends StatefulWidget {
  final Map<String, dynamic> row;
  final String Function(String key) displayKey;
  final String Function(dynamic value) displayValue;

  const ReportMobileCard({
    super.key,
    required this.row,
    required this.displayKey,
    required this.displayValue,
  });

  @override
  State<ReportMobileCard> createState() => _ReportMobileCardState();
}

class _ReportMobileCardState extends State<ReportMobileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final title =
        row['produtoDescricao'] ??
        row['produtoNome'] ??
        row['descricao'] ??
        row['local'] ??
        row['estoqueNome'] ??
        'Registro';
    final subtitle = ReportData.rowSubtitle(row, widget.displayValue);
    final color = ReportData.rowColor(row);
    final quantityText = ReportData.quantityText(row, widget.displayValue);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFFFCFDFE) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered
                ? color.withValues(alpha: 0.42)
                : ReportStyles.line,
          ),
          boxShadow: [
            if (_hovered)
              BoxShadow(
                color: color.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: _hovered ? 0.16 : 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(ReportData.rowIcon(row), color: color, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ReportStyles.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ReportStyles.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (quantityText != null) ...[
                  const SizedBox(width: 10),
                  _QuantityBadge(value: quantityText, color: color),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReportData.visibleEntries(row).take(6).map((entry) {
                return _InfoPill(
                  label: widget.displayKey(entry.key),
                  value: widget.displayValue(entry.value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityBadge extends StatelessWidget {
  final String value;
  final Color color;

  const _QuantityBadge({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final String value;

  const _InfoPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ReportStyles.line),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class ReportEmptyState extends StatelessWidget {
  const ReportEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.manage_search_rounded,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 14),
            const Text(
              'Nenhum registro encontrado',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ReportStyles.primary,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ajuste o periodo ou atualize a pagina para carregar novos dados.',
              textAlign: TextAlign.center,
              style: TextStyle(color: ReportStyles.muted),
            ),
          ],
        ),
      ),
    );
  }
}
