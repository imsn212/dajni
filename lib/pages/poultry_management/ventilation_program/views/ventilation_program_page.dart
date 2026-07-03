// ventilation_program_page.dart
// ═══════════════════════════════════════════════════════════════════════
// الصفحة الرئيسية لبرنامج التهوية — V2 (نظام الدورات)
// - لو لا توجد دورة نشطة → عرض العنابر + زر بدء دورة
// - لو توجد دورة نشطة → عرض لوحة التحكم
// ═══════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/barn_data.dart';
import '../controllers/ventilation_controller.dart';
import 'barn_setup_page.dart';
import 'start_cycle_page.dart';
import 'cycle_dashboard_page.dart';

/// الصفحة الرئيسية لبرنامج التهوية
class VentilationProgramPage extends StatefulWidget {
  const VentilationProgramPage({super.key});
  @override
  State<VentilationProgramPage> createState() => _VentilationProgramPageState();
}

class _VentilationProgramPageState extends State<VentilationProgramPage> {
  final _controller = VentilationController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _controller.loadAll();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('برنامج التهوية',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        elevation: 0,
        centerTitle: true,
        actions: [
          if (_controller.activeCycle != null) ...[
            // قائمة خيارات الدورة
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, size: 22),
              onSelected: _handleMenuAction,
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'add_barn', child: ListTile(dense: true, leading: Icon(Icons.add_home_work_rounded), title: Text('إضافة عنبر'))),
                const PopupMenuItem(value: 'end_cycle', child: ListTile(dense: true, leading: Icon(Icons.stop_circle_rounded, color: Colors.orange), title: Text('إنهاء الدورة'))),
                const PopupMenuItem(value: 'delete_cycle', child: ListTile(dense: true, leading: Icon(Icons.delete_rounded, color: Colors.red), title: Text('حذف الدورة'))),
              ],
            ),
          ] else ...[
            IconButton(
              icon: const Icon(Icons.add_home_work_rounded, size: 22),
              tooltip: 'إضافة عنبر جديد',
              onPressed: _addBarn,
            ),
          ],
        ],
      ),
      body: _controller.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00838F)))
          : ChangeNotifierProvider<VentilationController>.value(
              value: _controller,
              child: _controller.activeCycle != null
                  ? const CycleDashboardPage()
                  : Builder(builder: (ctx) => _buildNoCycleView()),
            ),
    );
  }

  // ═══ لو لا توجد دورة نشطة ═══
  Widget _buildNoCycleView() {
    if (_controller.barns.isEmpty) {
      return _buildEmptyState();
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // زر بدء دورة جديدة (بارز)
        _buildStartCycleButton(),
        const SizedBox(height: 20),
        // قائمة العنابر
        _buildBarnsSection(),
      ],
    );
  }

  // ═══ زر بدء دورة جديدة ═══
  Widget _buildStartCycleButton() {
    return GestureDetector(
      onTap: _startCycle,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF00838F), Color(0xFF00ACC1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00838F).withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.play_circle_filled_rounded,
                  color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('بدء دورة جديدة',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    'اختر العنبر والسلالة وابدأ متابعة التهوية لمدة 35 يوم',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.85), fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white70, size: 20),
          ],
        ),
      ),
    );
  }

  // ═══ حالة عدم وجود عنابر ═══
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF00838F).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.home_work_rounded,
                  size: 40, color: Color(0xFF00838F)),
            ),
            const SizedBox(height: 20),
            const Text('لم تُسجل أي عنابر بعد',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50))),
            const SizedBox(height: 8),
            const Text(
                'أضف بيانات عنابرك أولاً ثم ابدأ دورة تهوية ذكية',
                style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addBarn,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة عنبر'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00838F),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══ قسم العنابر ═══
  Widget _buildBarnsSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.home_work_rounded,
                  size: 18, color: Color(0xFF00838F)),
              const SizedBox(width: 8),
              const Text('العنابر المحفوظة',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF2C3E50))),
              const Spacer(),
              Text('${_controller.barns.length} عنبر',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF95A5A6))),
            ],
          ),
          const SizedBox(height: 12),
          ..._controller.barns.map((barn) => _buildBarnTile(barn)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addBarn,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('إضافة عنبر جديد'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00838F),
                side: const BorderSide(color: Color(0xFF00838F)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══ بطاقة عنبر واحد ═══
  Widget _buildBarnTile(BarnData barn) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF00838F).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              barn.barnType == BarnType.closed
                  ? Icons.warehouse_rounded
                  : Icons.home_rounded,
              color: const Color(0xFF00838F),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(barn.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  '${barn.barnType == BarnType.closed ? "مغلق" : "مفتوح"} • ${barn.floorArea.toStringAsFixed(0)} م² • ${barn.equipmentSummary}',
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF7F8C8D)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, size: 18),
            color: const Color(0xFF00838F),
            onPressed: () => _editBarn(barn),
            tooltip: 'تعديل',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            color: const Color(0xFFE74C3C),
            onPressed: () => _deleteBarn(barn),
            tooltip: 'حذف',
          ),
        ],
      ),
    );
  }

  // ═══ عمليات ═══

  void _handleMenuAction(String action) {
    switch (action) {
      case 'add_barn':
        _addBarn();
        break;
      case 'end_cycle':
        _endCycle();
        break;
      case 'delete_cycle':
        _deleteActiveCycle();
        break;
    }
  }

  Future<void> _addBarn() async {
    final result = await Navigator.push<BarnData>(
      context,
      MaterialPageRoute(builder: (_) => const BarnSetupPage()),
    );
    if (result != null) {
      await _controller.addBarn(result);
    }
  }

  Future<void> _editBarn(BarnData barn) async {
    final result = await Navigator.push<BarnData>(
      context,
      MaterialPageRoute(builder: (_) => BarnSetupPage(existingBarn: barn)),
    );
    if (result != null) {
      await _controller.updateBarn(result);
    }
  }

  Future<void> _deleteBarn(BarnData barn) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف العنبر'),
        content: Text('هل أنت متأكد من حذف "${barn.name}"؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف',
                  style: TextStyle(color: Color(0xFFE74C3C)))),
        ],
      ),
    );
    if (confirm == true) {
      await _controller.deleteBarn(barn.id);
    }
  }

  Future<void> _startCycle() async {
    if (_controller.barns.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف عنبر أولاً قبل بدء الدورة')),
      );
      return;
    }
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider<VentilationController>.value(
            value: _controller,
            child: const StartCyclePage(),
          )),
    );
    if (result == true) {
      await _controller.loadAll();
    }
  }

  Future<void> _endCycle() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إنهاء الدورة'),
        content: const Text(
            'هل تريد إنهاء الدورة الحالية؟ يمكنك بدء دورة جديدة بعدها.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('إنهاء',
                  style: TextStyle(color: Colors.orange))),
        ],
      ),
    );
    if (confirm == true) {
      await _controller.endActiveCycle();
    }
  }

  Future<void> _deleteActiveCycle() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الدورة'),
        content: const Text(
            '⚠️ سيتم حذف الدورة وكل بيانات الحرارة المرتبطة بها نهائياً.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف نهائياً',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await _controller.deleteActiveCycle();
    }
  }
}
