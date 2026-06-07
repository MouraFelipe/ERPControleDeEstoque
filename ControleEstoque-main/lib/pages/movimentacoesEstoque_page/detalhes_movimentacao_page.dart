import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/models/viewModels/movimentacao_estoque_view_model.dart';
import 'package:flutter_application_1/data/repositories/movimentacao_estoque_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class DetalhesMovimentacaoPage extends StatefulWidget {
  final int idMovimentacao;

  const DetalhesMovimentacaoPage({super.key, required this.idMovimentacao});

  @override
  State<DetalhesMovimentacaoPage> createState() =>
      _DetalhesMovimentacaoPageState();
}

class _DetalhesMovimentacaoPageState extends State<DetalhesMovimentacaoPage> {
  final _repository = MovimentacaoEstoqueRepository();

  static const Color _primary = Color(0xFF101C31);
  static const Color _bg = Color(0xFFF1F5F9);

  bool _isLoading = true;
  MovimentacaoEstoqueViewModel? _mov;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final all = await _repository.getAllMovimentacoes();
      final mov = all.firstWhere(
        (m) => m.idMovimentacaoEstoque == widget.idMovimentacao,
      );
      if (mounted) {
        setState(() {
          _mov = mov;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _erro = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  _MovStyle _styleFor(MovimentacaoEstoqueViewModel mov) {
    final tipo = mov.tipoMovimentacao.toLowerCase();
    if (tipo.contains('entrada') || tipo.contains('compra')) {
      return _MovStyle(
        color: const Color(0xFF10B981),
        icon: Icons.arrow_upward_rounded,
        prefix: '+',
      );
    } else if (tipo.contains('saída') ||
        tipo.contains('saida') ||
        tipo.contains('venda') ||
        tipo.contains('descarte')) {
      return _MovStyle(
        color: const Color(0xFFEF4444),
        icon: Icons.arrow_downward_rounded,
        prefix: '-',
      );
    }
    return _MovStyle(
      color: const Color(0xFF6366F1),
      icon: Icons.swap_horiz_rounded,
      prefix: '',
    );
  }

  Future<void> _excluir() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ação Bloqueada'),
        content: const Text('Operação não permitida. Para garantir a rastreabilidade do estoque, o histórico de movimentações não pode ser apagado. Para reverter esta operação, cadastre uma nova movimentação do tipo estorno com a quantidade inversa.'),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _editar() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ação Bloqueada'),
        content: const Text('Operação não permitida. Para garantir a integridade do saldo e o histórico de auditoria, movimentações já registradas não podem ser editadas. Caso tenha ocorrido um erro no lançamento original, por favor, cadastre uma nova movimentação de compensação (estorno) para corrigir o saldo.'),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF101C31)),
        ),
      );
    }

    if (_erro != null || _mov == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: _primary,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text('Detalhes', style: TextStyle(color: Colors.white)),
        ),
        body: Center(child: Text(_erro ?? 'Movimentação não encontrada')),
      );
    }

    final mov = _mov!;
    final style = _styleFor(mov);
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(mov.dataMovimentacao);
    final hasAutenticador =
        mov.funcionarioAutenticador != null &&
        mov.funcionarioAutenticador!.isNotEmpty;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Detalhes da Movimentação',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: _primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/movimentacoesEstoque'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print_rounded, color: Colors.white),
            tooltip: 'Imprimir Comprovante',
            onPressed: () =>
                _imprimirComprovante(mov, style, dateStr, hasAutenticador),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: Colors.white70),
            tooltip: 'Editar',
            onPressed: _editar,
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: Color(0xFFFFCCCC)),
            tooltip: 'Excluir',
            onPressed: _excluir,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Container(
            height: 100,
            decoration: const BoxDecoration(
              color: _primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                _buildStatusCard(mov, style, hasAutenticador),

                const SizedBox(height: 16),

                _buildCard(
                  sectionTitle: 'INFORMAÇÕES DA MOVIMENTAÇÃO',
                  children: [
                    _infoRow(
                      Icons.tag_rounded,
                      'ID',
                      '#${mov.idMovimentacaoEstoque}',
                    ),
                    _divider(),
                    _infoRow(
                      Icons.inventory_2_rounded,
                      'Produto',
                      mov.produtoNome,
                    ),
                    _divider(),
                    _infoRow(
                      Icons.category_rounded,
                      'Tipo de Estoque',
                      mov.tipoEstoqueNome,
                    ),
                    _divider(),
                    _infoRow(
                      Icons.warehouse_rounded,
                      'Estoque (Local)',
                      mov.estoqueNome,
                    ),
                    _divider(),
                    _infoRow(
                      Icons.swap_horiz_rounded,
                      'Tipo de Movimentação',
                      mov.tipoMovimentacao,
                      valueColor: style.color,
                    ),
                    _divider(),
                    _infoRow(
                      Icons.numbers_rounded,
                      'Quantidade',
                      '${style.prefix}${mov.quantidade.toInt()} UN',
                      valueColor: style.color,
                      valueBold: true,
                    ),
                    _divider(),
                    _infoRow(
                      Icons.calendar_today_rounded,
                      'Data / Hora',
                      dateStr,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _buildCard(
                  sectionTitle: 'RESPONSÁVEIS',
                  children: [
                    _infoRow(
                      Icons.person_outline_rounded,
                      'Solicitador',
                      mov.funcionarioSolicitador,
                    ),
                    _divider(),
                    _infoRow(
                      hasAutenticador
                          ? Icons.verified_user_rounded
                          : Icons.pending_outlined,
                      'Autenticador',
                      hasAutenticador
                          ? mov.funcionarioAutenticador!
                          : 'Não autenticado',
                      valueColor: hasAutenticador
                          ? const Color(0xFF10B981)
                          : Colors.orange,
                      badge: _badge(
                        hasAutenticador ? 'AUTENTICADO' : 'PENDENTE',
                        hasAutenticador
                            ? const Color(0xFF10B981)
                            : Colors.orange,
                      ),
                    ),
                  ],
                ),

                if (mov.observacao != null && mov.observacao!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildCard(
                    sectionTitle: 'OBSERVAÇÃO',
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.notes_rounded,
                              size: 16,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              mov.observacao!,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF334155),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String sectionTitle,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  sectionTitle,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    MovimentacaoEstoqueViewModel mov,
    _MovStyle style,
    bool autenticado,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: style.color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: style.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(style.icon, color: style.color, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              mov.produtoNome.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: Color(0xFF1E293B),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              mov.tipoMovimentacao,
                              style: TextStyle(
                                fontSize: 12,
                                color: style.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${style.prefix}${mov.quantidade.toInt()}',
                            style: TextStyle(
                              color: style.color,
                              fontWeight: FontWeight.w900,
                              fontSize: 26,
                            ),
                          ),
                          const Text(
                            'UN',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
    bool valueBold = false,
    Widget? badge,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF64748B)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: valueBold
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: valueColor ?? const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  if (badge != null) badge,
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Divider(height: 1, color: Color(0xFFF1F5F9)),
  );

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Future<void> _imprimirComprovante(
    MovimentacaoEstoqueViewModel mov,
    _MovStyle style,
    String dateStr,
    bool hasAutenticador,
  ) async {
    final pdf = pw.Document();

    final pdfColor = PdfColor.fromInt(style.color.value);
    final primaryColor = PdfColor.fromInt(_primary.value);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: primaryColor,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'COMPROVANTE DE MOVIMENTAÇÃO',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '#${mov.idMovimentacaoEstoque}',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),

              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(8),
                  color: PdfColors.grey100,
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          mov.produtoNome.toUpperCase(),
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          mov.tipoMovimentacao,
                          style: pw.TextStyle(
                            fontSize: 14,
                            color: pdfColor,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      '${style.prefix}${mov.quantidade.toInt()} UN',
                      style: pw.TextStyle(
                        fontSize: 24,
                        color: pdfColor,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),

              _buildPdfSectionTitle('INFORMAÇÕES', primaryColor),
              _buildPdfRow('Produto:', mov.produtoNome),
              _buildPdfRow('Tipo de Estoque:', mov.tipoEstoqueNome),
              _buildPdfRow('Estoque (Local):', mov.estoqueNome),
              _buildPdfRow('Tipo de Movimentação:', mov.tipoMovimentacao),
              _buildPdfRow('Quantidade:', '${mov.quantidade.toInt()} UN'),
              _buildPdfRow('Data / Hora:', dateStr),

              pw.SizedBox(height: 16),

              _buildPdfSectionTitle('RESPONSÁVEIS', primaryColor),
              _buildPdfRow('Solicitador:', mov.funcionarioSolicitador),
              _buildPdfRow(
                'Autenticador:',
                hasAutenticador
                    ? mov.funcionarioAutenticador!
                    : 'Não autenticado',
              ),

              if (mov.observacao != null && mov.observacao!.isNotEmpty) ...[
                pw.SizedBox(height: 16),
                _buildPdfSectionTitle('OBSERVAÇÃO', primaryColor),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 4),
                  child: pw.Text(mov.observacao!),
                ),
              ],

              pw.Spacer(),

              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Gerado em: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey600,
                    ),
                  ),
                  pw.Text(
                    'Controle de Estoque Enterprise',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Comprovante_Movimentacao_${mov.idMovimentacaoEstoque}.pdf',
    );
  }

  pw.Widget _buildPdfSectionTitle(String title, PdfColor color) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.only(bottom: 4),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: color, width: 1)),
      ),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }
}

class _MovStyle {
  final Color color;
  final IconData icon;
  final String prefix;
  const _MovStyle({
    required this.color,
    required this.icon,
    required this.prefix,
  });
}
