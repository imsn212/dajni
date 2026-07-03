// start_cycle_page.dart — V4 (PageView أفقي + ألوان فاتحة + مسافة الباب)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dajn/pages/rates/breeds/breed_guide.dart';
import '../controllers/ventilation_controller.dart';
import '../models/barn_data.dart';

class StartCyclePage extends StatefulWidget {
  const StartCyclePage({super.key});
  @override
  State<StartCyclePage> createState() => _StartCyclePageState();
}

class _StartCyclePageState extends State<StartCyclePage> {
  // ── ثيم فاتح موحد مع barn_setup_page ──
  static const _bg   = Color(0xFFF5F7FA);
  static const _card = Colors.white;
  static const _teal = Color(0xFF00838F);
  static const _gr   = Color(0xFF8899AA);
  static const _textPrimary = Color(0xFF2C3E50);

  final _pageCtrl = PageController();
  int _currentPage = 0;
  static const _totalPages = 3;

  // ── Step 1: عنابر ──
  final Set<int> _selectedBarnIds = {};
  final Map<int, TextEditingController> _birdCountCtrls = {};

  // ── Step 2: السلالة ──
  int _breedIndex = 0;
  final _weightCtrl = TextEditingController(text: '42');

  // ── Step 3: منطقة التحضين ──
  final _broodingLengthCtrl    = TextEditingController();
  final _broodingDoorDistCtrl  = TextEditingController();
  final Set<int> _broodingSensors = {};
  final Set<int> _broodingHeaters = {};

  bool _submitting = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    _weightCtrl.dispose();
    _broodingLengthCtrl.dispose();
    _broodingDoorDistCtrl.dispose();
    for (final c in _birdCountCtrls.values) { c.dispose(); }
    super.dispose();
  }

  // ════════════════════════════════════════
  // Submit
  // ════════════════════════════════════════
  Future<void> _submit(VentilationController ctrl) async {
    if (_selectedBarnIds.isEmpty) return;
    setState(() => _submitting = true);
    try {
      final barnIds    = _selectedBarnIds.toList();
      final birdCounts = barnIds.map((id) => int.tryParse(_birdCountCtrls[id]?.text ?? '') ?? 0).toList();

      await ctrl.startNewCycle(
        barnIds: barnIds,
        birdCounts: birdCounts,
        breedIndex: _breedIndex,
        initialWeightGrams: double.tryParse(_weightCtrl.text) ?? 42,
        broodingZoneLength: double.tryParse(_broodingLengthCtrl.text) ?? 0,
        broodingZoneDistanceFromDoor: double.tryParse(_broodingDoorDistCtrl.text) ?? 0,
        broodingSensorIds: _broodingSensors.map((s) => s.toString()).join(','),
        broodingHeaterIds: _broodingHeaters.map((h) => h.toString()).join(','),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
    }
    if (mounted) setState(() => _submitting = false);
  }

  void _nextPage(VentilationController ctrl) {
    if (_currentPage == 0 && _selectedBarnIds.isEmpty) {
      _showSnack('اختر عنباراً واحداً على الأقل');
      return;
    }
    if (_currentPage == 0) {
      for (final id in _selectedBarnIds) {
        _birdCountCtrls.putIfAbsent(id, () => TextEditingController());
      }
    }
    if (_currentPage < _totalPages - 1) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _currentPage++);
    } else {
      _submit(ctrl);
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageCtrl.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _currentPage--);
    }
  }

  // ════════════════════════════════════════
  // Build
  // ════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VentilationController>();
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _card,
        elevation: 0,
        foregroundColor: _textPrimary,
        title: const Text('🚀 بدء دورة جديدة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: _textPrimary)),
        centerTitle: true,
      ),
      body: Column(children: [
        _buildStepIndicator(),
        Expanded(child: PageView(
          controller: _pageCtrl,
          physics: const NeverScrollableScrollPhysics(),
          children: [_page1(ctrl), _page2(), _page3Brooding(ctrl)],
        )),
      ]),
      bottomNavigationBar: _buildBottomBar(ctrl),
    );
  }

  // ── مؤشر الخطوات الأفقي ──
  Widget _buildStepIndicator() {
    final steps = ['العنابر', 'السلالة', 'التحضين'];
    return Container(
      color: _card,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(children: List.generate(steps.length, (i) {
        final isActive = _currentPage == i;
        final isDone   = _currentPage > i;
        return Expanded(child: Row(children: [
          Expanded(child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? _teal : (isActive ? _teal : Colors.grey.shade200),
                border: Border.all(color: isDone || isActive ? _teal : Colors.grey.shade300, width: 1.5),
              ),
              child: Center(child: isDone
                  ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                  : Text('${i + 1}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold,
                      color: isActive ? Colors.white : Colors.grey.shade500))),
            ),
            const SizedBox(height: 4),
            Text(steps[i], style: TextStyle(fontSize: 10,
                color: isActive || isDone ? _teal : Colors.grey.shade500,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
          ])),
          if (i < steps.length - 1)
            Container(height: 2, width: 16, margin: const EdgeInsets.only(bottom: 20),
                color: isDone ? _teal : Colors.grey.shade200),
        ]));
      })),
    );
  }

  // ════════════════════════════════════════
  // Page 1: اختيار عنابر + عدد طيور
  // ════════════════════════════════════════
  Widget _page1(VentilationController ctrl) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionTitle('اختر العنابر المشاركة في الدورة'),
      const SizedBox(height: 12),
      if (ctrl.barns.isEmpty)
        _infoBox('⚠️ لا يوجد عنابر مضافة. أضف عنباراً من الصفحة الرئيسية أولاً.', Colors.orange)
      else ...[
        ...ctrl.barns.map((b) => _barnSelectTile(b)),
        if (_selectedBarnIds.isNotEmpty) ...[
          const SizedBox(height: 20),
          _sectionTitle('عدد الطيور لكل عنبر'),
          const SizedBox(height: 10),
          ...ctrl.barns.where((b) => _selectedBarnIds.contains(b.id)).map((b) => _birdCountField(b)),
        ],
      ],
    ]),
  );

  Widget _barnSelectTile(BarnData b) {
    final selected = _selectedBarnIds.contains(b.id);
    return GestureDetector(
      onTap: () => setState(() {
        if (selected) { _selectedBarnIds.remove(b.id); _birdCountCtrls[b.id]?.dispose(); _birdCountCtrls.remove(b.id); }
        else { _selectedBarnIds.add(b.id); _birdCountCtrls[b.id] = TextEditingController(); }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? _teal.withOpacity(0.07) : _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? _teal : Colors.grey.shade200, width: selected ? 2 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: selected ? _teal : _gr, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(b.name, style: TextStyle(color: selected ? _textPrimary : Colors.grey.shade700,
                fontWeight: FontWeight.bold, fontSize: 14)),
            Text('${b.barnLength.toStringAsFixed(0)}م × ${b.barnWidth.toStringAsFixed(0)}م • ${b.exhaustFanCount} شفاط',
                style: TextStyle(color: _gr, fontSize: 11)),
          ])),
          if (b.hasTempSensor) Icon(Icons.sensors_rounded, size: 14, color: _teal),
        ]),
      ),
    );
  }

  Widget _birdCountField(BarnData b) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: _birdCountCtrls[b.id],
      keyboardType: TextInputType.number,
      style: const TextStyle(color: _textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: 'عدد الطيور في ${b.name}', suffixText: 'طائر',
        labelStyle: TextStyle(color: _gr, fontSize: 12),
        filled: true, fillColor: _card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _teal, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        prefixIcon: const Icon(Icons.people_alt_rounded, size: 18, color: _teal),
      ),
    ),
  );

  // ════════════════════════════════════════
  // Page 2: السلالة + الوزن (أفقي بالصور)
  // ════════════════════════════════════════
  Widget _page2() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionTitle('نوع السلالة'),
      const SizedBox(height: 12),
      SizedBox(height: 150, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: BreedType.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final b = BreedType.values[i];
          final isSelected = _breedIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _breedIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 110,
              decoration: BoxDecoration(
                color: isSelected ? _teal.withOpacity(0.08) : _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isSelected ? _teal : Colors.grey.shade200, width: isSelected ? 2 : 1),
                boxShadow: [BoxShadow(color: isSelected ? _teal.withOpacity(0.15) : Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              padding: const EdgeInsets.all(12),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? _teal.withOpacity(0.1) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset(b.imagePath, width: 50, height: 50, fit: BoxFit.contain,
                      errorBuilder: (c, o, s) => const Icon(Icons.broken_image, size: 40, color: Colors.grey)),
                ),
                const SizedBox(height: 10),
                Text(b.displayName, textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? _teal : Colors.grey.shade700)),
              ]),
            ),
          );
        },
      )),
      const SizedBox(height: 20),
      _sectionTitle('وزن الكتكوت عند الاستلام'),
      const SizedBox(height: 8),
      _lightInp(_weightCtrl, 'وزن الاستلام', Icons.scale_rounded, 'جرام'),
    ]),
  );

  // ════════════════════════════════════════
  // Page 3: منطقة التحضين
  // ════════════════════════════════════════
  Widget _page3Brooding(VentilationController ctrl) {
    final barn = ctrl.barns.where((b) => _selectedBarnIds.contains(b.id)).firstOrNull;
    final sensorCount = barn?.tempSensorCount ?? 0;
    final heaterCount = barn?.heaterCount     ?? 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _infoBox('🐤 حدد منطقة التحضين لأول 14 يوم — الحساسات والهيترات اللي فيها وموقعها.', _teal),
        const SizedBox(height: 16),
        _sectionTitle('أبعاد منطقة التحضين'),
        const SizedBox(height: 8),
        _lightInp(_broodingLengthCtrl, 'طول منطقة التحضين', Icons.straighten_rounded, 'متر'),
        const SizedBox(height: 8),
        _lightInp(_broodingDoorDistCtrl, 'المسافة من الباب الأمامي لبداية التحضين', Icons.door_front_door_rounded, 'متر',
            hint: 'مثال: 0 لو في البداية، 60 لو في المنتصف'),
        if (barn != null) ...[
          const SizedBox(height: 4),
          _barnPositionHint(barn),
        ],
        if (sensorCount > 0) ...[
          const SizedBox(height: 16),
          _sectionTitle('حساسات الحرارة في منطقة التحضين'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: List.generate(sensorCount, (i) {
            final sel = _broodingSensors.contains(i + 1);
            return FilterChip(
              label: Text('حساس ${i + 1}', style: TextStyle(color: sel ? _teal : _gr, fontSize: 12)),
              selected: sel,
              selectedColor: _teal.withOpacity(0.15),
              backgroundColor: _card,
              checkmarkColor: _teal,
              side: BorderSide(color: sel ? _teal : Colors.grey.shade300),
              onSelected: (v) => setState(() { if (v) { _broodingSensors.add(i + 1); } else { _broodingSensors.remove(i + 1); } }),
            );
          })),
        ],
        if (heaterCount > 0) ...[
          const SizedBox(height: 16),
          _sectionTitle('الهيترات في منطقة التحضين'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: List.generate(heaterCount, (i) {
            final sel = _broodingHeaters.contains(i + 1);
            return FilterChip(
              label: Text('هيتر ${i + 1}', style: TextStyle(color: sel ? Colors.orange : _gr, fontSize: 12)),
              selected: sel,
              selectedColor: Colors.orange.withOpacity(0.15),
              backgroundColor: _card,
              checkmarkColor: Colors.orange,
              side: BorderSide(color: sel ? Colors.orange : Colors.grey.shade300),
              onSelected: (v) => setState(() { if (v) { _broodingHeaters.add(i + 1); } else { _broodingHeaters.remove(i + 1); } }),
            );
          })),
        ],
      ]),
    );
  }

  Widget _barnPositionHint(BarnData barn) {
    final dist  = double.tryParse(_broodingDoorDistCtrl.text) ?? 0;
    final len   = double.tryParse(_broodingLengthCtrl.text)   ?? 0;
    final total = barn.barnLength;
    if (total <= 0) return const SizedBox.shrink();
    String pos = '';
    if (dist == 0) {
      pos = 'بداية العنبر';
    } else if (dist + len >= total * 0.85) {
      pos = 'نهاية العنبر';
    } else if ((dist + len / 2) > total * 0.4 && (dist + len / 2) < total * 0.6) {
      pos = 'منتصف العنبر';
    } else {
      pos = 'داخل العنبر';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: _teal.withOpacity(0.07), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        const Icon(Icons.location_on_rounded, size: 16, color: _teal),
        const SizedBox(width: 8),
        Text('موقع التحضين: $pos — طول العنبر الكلي ${total.toStringAsFixed(0)} م',
            style: const TextStyle(fontSize: 12, color: _teal)),
      ]),
    );
  }

  // ════════════════════════════════════════
  // Bottom Bar
  // ════════════════════════════════════════
  Widget _buildBottomBar(VentilationController ctrl) => SafeArea(
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      decoration: BoxDecoration(color: _card,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -4))]),
      child: Row(children: [
        if (_currentPage > 0) ...[
          Expanded(child: OutlinedButton.icon(
            onPressed: _prevPage,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('السابق'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              side: const BorderSide(color: _teal), foregroundColor: _teal),
          )),
          const SizedBox(width: 12),
        ],
        Expanded(flex: 2, child: ElevatedButton.icon(
          onPressed: _submitting ? null : () => _nextPage(ctrl),
          icon: _submitting
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Icon(_currentPage < _totalPages - 1 ? Icons.arrow_forward_rounded : Icons.play_arrow_rounded, size: 18),
          label: Text(_currentPage < _totalPages - 1 ? 'التالي' : 'بدء الدورة'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _teal, foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
        )),
      ]),
    ),
  );

  // ════════════════════════════════════════
  // Widgets مساعدة
  // ════════════════════════════════════════
  Widget _lightInp(TextEditingController c, String l, IconData ic, String u, {Color? accent, String? hint}) =>
    Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(
      controller: c,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: _textPrimary, fontSize: 14),
      decoration: InputDecoration(
        labelText: l, suffixText: u, hintText: hint,
        labelStyle: TextStyle(color: (accent ?? _teal).withOpacity(0.8), fontSize: 12),
        prefixIcon: Icon(ic, size: 18, color: accent ?? _teal),
        filled: true, fillColor: _card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: accent ?? _teal, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
    ));

  Widget _sectionTitle(String t) => Text(t,
    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: _textPrimary));

  Widget _infoBox(String t, Color c) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.withOpacity(0.3))),
    child: Text(t, style: TextStyle(color: c, fontSize: 12, height: 1.5)));

  void _showSnack(String msg) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700));
}
