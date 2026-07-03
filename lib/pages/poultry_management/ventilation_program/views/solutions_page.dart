// solutions_page.dart — عرض حلول مشاكل التهوية
import 'package:flutter/material.dart';
import '../ventilation_solutions/ventilation_solutions_db.dart';

class VentilationSolutionsPage extends StatelessWidget {
  const VentilationSolutionsPage({super.key});

  static const _bg   = Color(0xFF0D1B2A);
  static const _card = Color(0xFF162032);
  static const _c2   = Color(0xFF1C2B3A);
  static const _teal = Color(0xFF00838F);
  static const _gr   = Color(0xFF8899AA);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card, elevation: 0,
        title: const Text('🛠️ حلول مشاكل التهوية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: VentilationSolutions.all.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final sol = VentilationSolutions.all[i];
          return _solutionCard(ctx, sol);
        },
      ),
    );
  }

  Widget _solutionCard(BuildContext context, VentilationSolution sol) {
    return GestureDetector(
      onTap: () => _openDetail(context, sol),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: sol.color.withOpacity(0.3)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: sol.color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Text(sol.icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(sol.titleAr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 2),
            Text(sol.title, style: TextStyle(color: sol.color, fontSize: 11)),
            const SizedBox(height: 4),
            Text(sol.description, style: const TextStyle(color: _gr, fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
          ])),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: sol.severityColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(sol.severityLabel, style: TextStyle(color: sol.severityColor, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }

  void _openDetail(BuildContext context, VentilationSolution sol) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SolutionDetailSheet(sol: sol),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Bottom Sheet تفصيلي لكل حل
// ═══════════════════════════════════════════════════════════════════════
class _SolutionDetailSheet extends StatelessWidget {
  final VentilationSolution sol;
  const _SolutionDetailSheet({required this.sol});

  static const _bg   = Color(0xFF0D1B2A);
  static const _card = Color(0xFF162032);
  static const _c2   = Color(0xFF1C2B3A);
  static const _teal = Color(0xFF00838F);
  static const _gr   = Color(0xFF8899AA);

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(controller: scrollCtrl, padding: const EdgeInsets.all(20), children: [
          // Handle
          Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),

          // Header
          Row(children: [
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: sol.color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
              child: Text(sol.icon, style: const TextStyle(fontSize: 32))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(sol.titleAr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
              Text(sol.title, style: TextStyle(color: sol.color, fontSize: 13)),
              const SizedBox(height: 4),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: sol.severityColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                child: Text('شدة: ${sol.severityLabel}', style: TextStyle(color: sol.severityColor, fontSize: 11, fontWeight: FontWeight.bold))),
            ])),
          ]),
          const SizedBox(height: 16),

          // Description
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14)),
            child: Text(sol.description, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.6))),
          const SizedBox(height: 16),

          // الأسباب
          _sectionCard('⚡ الأسباب', sol.causes, Colors.orange),
          const SizedBox(height: 12),

          // الإجراءات الفورية
          _sectionCard('🚀 إجراءات فورية', sol.immediateActions, Colors.red),
          const SizedBox(height: 12),

          // حلول طويلة المدى
          _sectionCard('🔧 حلول طويلة المدى', sol.longTermFixes, _teal),

          // ملاحظة السلالة
          if (sol.breedNote != null) ...[
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.amber.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.amber.withOpacity(0.3))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('🐔', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(child: Text(sol.breedNote!, style: const TextStyle(color: Colors.amber, fontSize: 12, height: 1.5))),
              ])),
          ],
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _sectionCard(String title, List<String> items, Color accent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 10),
        ...List.generate(items.length, (i) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10), border: Border(right: BorderSide(color: accent, width: 3))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${i + 1}', style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(width: 8),
            Expanded(child: Text(items[i], style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.5))),
          ]),
        )),
      ]),
    );
  }
}
