// start_cycle_page.dart — V5 (حاسبة الكثافة الحية + 6 سلالات + تصميم التحضين بصرياً بـ RangeSlider)
import 'dart:math' as math;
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
  static const _bg = Color(0xFFF5F7FA);
  static const _card = Colors.white;
  static const _teal = Color(0xFF00838F);
  static const _gr = Color(0xFF8899AA);
  static const _textPrimary = Color(0xFF2C3E50);

  final _pageCtrl = PageController();
  int _currentPage = 0;
  static const _totalPages = 3;

  // Step 1: العنابر + أعداد الطيور
  final Set<int> _selectedBarnIds = {};
  final Map<int, TextEditingController> _birdCountCtrls = {};

  // Step 2: السلالة
  int _breedIndex = 0;
  final _weightCtrl = TextEditingController(text: '44');

  // Step 3: منطقة التحضين
  double _broodStartM = 0.0;
  double _broodEndM = 30.0;
  bool _broodingInitialized = false;
  final Set<int> _broodingSensors = {};
  final Set<int> _broodingHeaters = {};

  bool _submitting = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    _weightCtrl.dispose();
    for (final c in _birdCountCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(VentilationController ctrl) async {
    if (_selectedBarnIds.isEmpty) return;
    setState(() => _submitting = true);
    try {
      final barnIds = _selectedBarnIds.toList();
      final birdCounts = barnIds
          .map((id) => int.tryParse(_birdCountCtrls[id]?.text ?? '') ?? 0)
          .toList();

      final broodLen = math.max(0.0, _broodEndM - _broodStartM);
      await ctrl.startNewCycle(
        barnIds: barnIds,
        birdCounts: birdCounts,
        breedIndex: _breedIndex,
        initialWeightGrams: double.tryParse(_weightCtrl.text) ?? 44,
        broodingZoneLength: broodLen,
        broodingZoneDistanceFromDoor: _broodStartM,
        broodingSensorIds: _broodingSensors.map((s) => s.toString()).join(','),
        broodingHeaterIds: _broodingHeaters.map((h) => h.toString()).join(','),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
    if (mounted) setState(() => _submitting = false);
  }

  void _initBroodingForBarn(BarnData barn, int birds) {
    if (_broodingInitialized) return;
    _broodingInitialized = true;
    final L = barn.barnLength > 0 ? barn.barnLength : 100.0;
    final W = barn.barnWidth > 0 ? barn.barnWidth : 12.0;
    final suggestedLen = birds > 0
        ? (birds / (42.0 * W)).clamp(6.0, L)
        : (L * 0.33).clamp(6.0, L);
    _broodStartM = 0.0;
    _broodEndM = suggestedLen;
    _autoSelectEquipmentInBrooding(barn);
  }

  double _parsePosM(String text, double fallback, double L) {
    final m = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(text);
    if (m == null) return fallback;
    return (double.tryParse(m.group(1)!) ?? fallback).clamp(0.0, L);
  }

  void _autoSelectEquipmentInBrooding(BarnData barn) {
    final L = barn.barnLength > 0 ? barn.barnLength : 100.0;
    _broodingSensors.clear();
    final sPos = barn.tempSensorPositionList;
    for (int i = 0; i < barn.tempSensorCount; i++) {
      final fallback = L * (i + 1) / (barn.tempSensorCount + 1);
      final x = i < sPos.length ? _parsePosM(sPos[i], fallback, L) : fallback;
      if (x >= _broodStartM && x <= _broodEndM) {
        _broodingSensors.add(i + 1);
      }
    }

    _broodingHeaters.clear();
    final hPos = barn.heaterPositionList;
    for (int i = 0; i < barn.heaterCount; i++) {
      final fallback = L * (i + 1) / (barn.heaterCount + 1);
      final x = i < hPos.length ? _parsePosM(hPos[i], fallback, L) : fallback;
      if (x >= _broodStartM && x <= _broodEndM) {
        _broodingHeaters.add(i + 1);
      }
    }
  }

  void _nextPage(VentilationController ctrl) {
    if (_currentPage == 0 && _selectedBarnIds.isEmpty) {
      _showSnack('اختر عنبراً واحداً على الأقل');
      return;
    }
    if (_currentPage == 0) {
      for (final id in _selectedBarnIds) {
        _birdCountCtrls.putIfAbsent(id, () => TextEditingController());
      }
    }
    if (_currentPage == 1) {
      final firstBarn = ctrl.barns.where((b) => _selectedBarnIds.contains(b.id)).firstOrNull;
      if (firstBarn != null) {
        final birds = int.tryParse(_birdCountCtrls[firstBarn.id]?.text ?? '') ?? 0;
        _initBroodingForBarn(firstBarn, birds);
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
        Expanded(
          child: PageView(
            controller: _pageCtrl,
            physics: const NeverScrollableScrollPhysics(),
            children: [_page1(ctrl), _page2(), _page3Brooding(ctrl)],
          ),
        ),
      ]),
      bottomNavigationBar: _buildBottomBar(ctrl),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['العنابر والكثافة', 'السلالة', 'التحضين'];
    return Container(
      color: _card,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: List.generate(steps.length, (i) {
          final isActive = _currentPage == i;
          final isDone = _currentPage > i;
          return Expanded(
            child: Row(children: [
              Expanded(
                child: Column(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone || isActive ? _teal : Colors.grey.shade200,
                      border: Border.all(
                        color: isDone || isActive ? _teal : Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: isDone
                          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                          : Text('${i + 1}',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isActive ? Colors.white : Colors.grey.shade500)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(steps[i],
                      style: TextStyle(
                          fontSize: 10,
                          color: isActive || isDone ? _teal : Colors.grey.shade500,
                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
                ]),
              ),
              if (i < steps.length - 1)
                Container(
                    height: 2,
                    width: 16,
                    margin: const EdgeInsets.only(bottom: 20),
                    color: isDone ? _teal : Colors.grey.shade200),
            ]),
          );
        }),
      ),
    );
  }

  // Page 1: العنابر + حاسبة الكثافة الحية
  Widget _page1(VentilationController ctrl) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('اختر العنابر المشاركة في الدورة'),
            const SizedBox(height: 12),
            if (ctrl.barns.isEmpty)
              _infoBox('⚠️ لا يوجد عنابر مضافة. أضف عنبراً من الصفحة الرئيسية أولاً.', Colors.orange)
            else ...[
              ...ctrl.barns.map((b) => _barnSelectTile(b)),
              if (_selectedBarnIds.isNotEmpty) ...[
                const SizedBox(height: 16),
                _sectionTitle('عدد الطيور وكثافة التسكين'),
                const SizedBox(height: 10),
                ...ctrl.barns.where((b) => _selectedBarnIds.contains(b.id)).map((b) => _birdCountCard(b)),
              ],
            ],
          ],
        ),
      );

  Widget _barnSelectTile(BarnData b) {
    final selected = _selectedBarnIds.contains(b.id);
    return GestureDetector(
      onTap: () => setState(() {
        _broodingInitialized = false;
        if (selected) {
          _selectedBarnIds.remove(b.id);
          _birdCountCtrls[b.id]?.dispose();
          _birdCountCtrls.remove(b.id);
        } else {
          _selectedBarnIds.add(b.id);
          final defaultBirds = (b.floorArea > 0 ? (b.floorArea * 12).round() : 5000);
          _birdCountCtrls[b.id] = TextEditingController(text: defaultBirds.toString());
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? _teal.withValues(alpha: 0.07) : _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? _teal : Colors.grey.shade200, width: selected ? 2 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          Icon(
            selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: selected ? _teal : _gr,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(b.name,
                  style: TextStyle(
                      color: selected ? _textPrimary : Colors.grey.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 14)),
              Text(
                  '${b.barnLength.toStringAsFixed(0)}م × ${b.barnWidth.toStringAsFixed(0)}م (${b.floorArea.toStringAsFixed(0)} م²) • ${b.exhaustFanCount} شفاط',
                  style: const TextStyle(color: _gr, fontSize: 11)),
            ]),
          ),
          if (b.hasTempSensor) const Icon(Icons.sensors_rounded, size: 14, color: _teal),
        ]),
      ),
    );
  }

  Widget _birdCountCard(BarnData b) {
    final c = _birdCountCtrls[b.id]!;
    final count = int.tryParse(c.text) ?? 0;
    final area = math.max(1.0, b.floorArea);
    final birdsPerM2 = count / area;
    final kgAtMarket = birdsPerM2 * 2.3;

    final Color densColor;
    final String densLabel;
    if (birdsPerM2 <= 12.0) {
      densColor = Colors.green;
      densLabel = 'ممتاز صيفاً (10–12 طائر/م²)';
    } else if (birdsPerM2 <= 14.5) {
      densColor = _teal;
      densLabel = 'ممتاز شتاءً (12–14 طائر/م²)';
    } else {
      densColor = Colors.orange.shade800;
      densLabel = '⚠️ كثافة مرتفعة تزيد الإجهاد الحراري';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: c,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() => _broodingInitialized = false),
            style: const TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              labelText: 'عدد الطيور في ${b.name}',
              suffixText: 'طائر',
              labelStyle: const TextStyle(color: _gr, fontSize: 12),
              filled: true,
              fillColor: _bg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.people_alt_rounded, size: 18, color: _teal),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              _densityChip('صيفي 10/م²', (area * 10).round(), c),
              _densityChip('معتدل 12/م²', (area * 12).round(), c),
              _densityChip('شتوي 14/م²', (area * 14).round(), c),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: densColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: densColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              'الكثافة: ${birdsPerM2.toStringAsFixed(1)} طائر/م² (${kgAtMarket.toStringAsFixed(1)} كجم/م² عند التسويق) — $densLabel',
              style: TextStyle(color: densColor, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _densityChip(String label, int targetCount, TextEditingController ctrl) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11, color: _teal, fontWeight: FontWeight.w600)),
      backgroundColor: _teal.withValues(alpha: 0.08),
      side: BorderSide(color: _teal.withValues(alpha: 0.3)),
      onPressed: () => setState(() {
        ctrl.text = targetCount.toString();
        _broodingInitialized = false;
      }),
    );
  }

  // Page 2: السلالة (6 سلالات) + وزن الاستلام
  Widget _page2() => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('نوع السلالة (6 سلالات معتمدة حتى 42 يوم)'),
            const SizedBox(height: 12),
            SizedBox(
              height: 170,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: BreedType.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final b = BreedType.values[i];
                  final guide = BreedGuide.of(b);
                  final isSelected = _breedIndex == i;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _breedIndex = i;
                      _weightCtrl.text = guide.bodyWeightAt(0).toStringAsFixed(0);
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 125,
                      decoration: BoxDecoration(
                        color: isSelected ? _teal.withValues(alpha: 0.08) : _card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? _teal : Colors.grey.shade200,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected ? _teal.withValues(alpha: 0.1) : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Image.asset(
                              b.imagePath,
                              width: 46,
                              height: 46,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(Icons.pets, size: 36, color: Colors.grey),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(b.displayName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? _teal : Colors.grey.shade700)),
                          const SizedBox(height: 2),
                          Text(
                            'ي35: ${guide.bodyWeightAt(35).toStringAsFixed(0)}جم • FCR ${guide.fcrTarget(35).toStringAsFixed(2)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 9.5, color: _gr),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('وزن الكتكوت عند الاستلام (عمر يوم 0)'),
            const SizedBox(height: 8),
            _lightInp(_weightCtrl, 'وزن الاستلام', Icons.scale_rounded, 'جرام'),
          ],
        ),
      );

  // Page 3: تصميم منطقة التحضين بصرياً
  Widget _page3Brooding(VentilationController ctrl) {
    final barn = ctrl.barns.where((b) => _selectedBarnIds.contains(b.id)).firstOrNull;
    if (barn == null) {
      return const Center(child: Text('يرجى اختيار عنبر أولاً'));
    }
    final L = barn.barnLength > 0 ? barn.barnLength : 100.0;
    final W = barn.barnWidth > 0 ? barn.barnWidth : 12.0;
    final birds = int.tryParse(_birdCountCtrls[barn.id]?.text ?? '') ?? 0;
    final suggestedLen = birds > 0 ? (birds / (42.0 * W)).clamp(4.0, L) : L * 0.33;
    final sensorCount = barn.tempSensorCount;
    final heaterCount = barn.heaterCount;
    final start = _broodStartM.clamp(0.0, L - 2.0);
    final end = _broodEndM.clamp(start + 2.0, L);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoBox(
            '🐤 اسحب شريط التحضين لتحديد موقع ستارة الأسبوع الأول. الطول المقترح لـ $birds طائر (42 كتكوت/م²): ${suggestedLen.toStringAsFixed(1)} م.',
            _teal,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: const Icon(Icons.auto_fix_high_rounded, size: 16, color: _teal),
              label: Text('تطبيق المقترح (${suggestedLen.toStringAsFixed(0)} م من الباب)',
                  style: const TextStyle(color: _teal, fontSize: 11, fontWeight: FontWeight.bold)),
              backgroundColor: _teal.withValues(alpha: 0.1),
              onPressed: () => setState(() {
                _broodStartM = 0.0;
                _broodEndM = suggestedLen;
                _autoSelectEquipmentInBrooding(barn);
              }),
            ),
          ),
          const SizedBox(height: 10),

          // مخطط مصغر للعنبر ومنطقة التحضين
          Container(
            height: 64,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _teal.withValues(alpha: 0.4)),
            ),
            child: LayoutBuilder(
              builder: (_, box) {
                final wPx = box.maxWidth;
                final leftFrac = start / L;
                final widthFrac = (end - start) / L;
                return Stack(
                  children: [
                    Positioned(
                      right: leftFrac * wPx,
                      width: math.max(12.0, widthFrac * wPx),
                      top: 6,
                      bottom: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber, width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            'تحضين ${(end - start).toStringAsFixed(0)}م',
                            style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 8,
                      top: 4,
                      child: Text('الباب 0م', style: TextStyle(color: Colors.white54, fontSize: 9)),
                    ),
                    Positioned(
                      left: 8,
                      top: 4,
                      child: Text('الشفاطات ${L.toStringAsFixed(0)}م',
                          style: const TextStyle(color: Colors.white54, fontSize: 9)),
                    ),
                  ],
                );
              },
            ),
          ),
          RangeSlider(
            values: RangeValues(start, end),
            min: 0.0,
            max: L,
            divisions: math.max(5, L.round()),
            activeColor: _teal,
            labels: RangeLabels('${start.toStringAsFixed(0)} م', '${end.toStringAsFixed(0)} م'),
            onChanged: (rv) {
              setState(() {
                _broodStartM = rv.start;
                _broodEndM = math.max(rv.start + 2.0, rv.end);
                _autoSelectEquipmentInBrooding(barn);
              });
            },
          ),
          Text(
            'من ${start.toStringAsFixed(0)} م إلى ${end.toStringAsFixed(0)} م (الطول ${(end - start).toStringAsFixed(0)} م • المساحة ${((end - start) * W).toStringAsFixed(0)} م²)',
            style: const TextStyle(color: _textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          ),

          if (sensorCount > 0) ...[
            const SizedBox(height: 16),
            _sectionTitle('حساسات الحرارة داخل التحضين'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: List.generate(sensorCount, (i) {
                final sel = _broodingSensors.contains(i + 1);
                return FilterChip(
                  label: Text('حساس ${i + 1}', style: TextStyle(color: sel ? _teal : _gr, fontSize: 12)),
                  selected: sel,
                  selectedColor: _teal.withValues(alpha: 0.15),
                  backgroundColor: _card,
                  checkmarkColor: _teal,
                  side: BorderSide(color: sel ? _teal : Colors.grey.shade300),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _broodingSensors.add(i + 1);
                    } else {
                      _broodingSensors.remove(i + 1);
                    }
                  }),
                );
              }),
            ),
          ],

          if (heaterCount > 0) ...[
            const SizedBox(height: 16),
            _sectionTitle('الهيترات داخل التحضين'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: List.generate(heaterCount, (i) {
                final sel = _broodingHeaters.contains(i + 1);
                return FilterChip(
                  label: Text('هيتر ${i + 1}', style: TextStyle(color: sel ? Colors.orange : _gr, fontSize: 12)),
                  selected: sel,
                  selectedColor: Colors.orange.withValues(alpha: 0.15),
                  backgroundColor: _card,
                  checkmarkColor: Colors.orange,
                  side: BorderSide(color: sel ? Colors.orange : Colors.grey.shade300),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _broodingHeaters.add(i + 1);
                    } else {
                      _broodingHeaters.remove(i + 1);
                    }
                  }),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBar(VentilationController ctrl) => SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          decoration: BoxDecoration(
            color: _card,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, -4))],
          ),
          child: Row(children: [
            if (_currentPage > 0) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _prevPage,
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('السابق'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: _teal),
                    foregroundColor: _teal,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : () => _nextPage(ctrl),
                icon: _submitting
                    ? const SizedBox(
                        width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(_currentPage < _totalPages - 1 ? Icons.arrow_forward_rounded : Icons.play_arrow_rounded, size: 18),
                label: Text(_currentPage < _totalPages - 1 ? 'التالي' : 'بدء الدورة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
          ]),
        ),
      );

  Widget _lightInp(TextEditingController c, String l, IconData ic, String u) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: _textPrimary, fontSize: 14),
          decoration: InputDecoration(
            labelText: l,
            suffixText: u,
            labelStyle: TextStyle(color: _teal.withValues(alpha: 0.8), fontSize: 12),
            prefixIcon: Icon(ic, size: 18, color: _teal),
            filled: true,
            fillColor: _card,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      );

  Widget _sectionTitle(String t) =>
      Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: _textPrimary));

  Widget _infoBox(String t, Color c) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.withValues(alpha: 0.3)),
        ),
        child: Text(t, style: TextStyle(color: c, fontSize: 12, height: 1.5)),
      );

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700));
}
