// barn_setup_page.dart — V4 (8 خطوات)
import 'package:flutter/material.dart';
import '../models/barn_data.dart';
import 'unit_info_dialog.dart';

class BarnSetupPage extends StatefulWidget {
  final BarnData? existingBarn;
  const BarnSetupPage({super.key, this.existingBarn});
  @override
  State<BarnSetupPage> createState() => _BarnSetupPageState();
}

class _BarnSetupPageState extends State<BarnSetupPage> {
  int _step = 0;
  static const _teal = Color(0xFF00838F);

  // Step 1: نوع العنبر
  BarnType _barnType = BarnType.closed;
  FarmingType _farmingType = FarmingType.floor;
  InsulationLevel _insulationLevel = InsulationLevel.average;
  final _nameCtrl = TextEditingController();

  // Step 2: أبعاد
  final _lengthCtrl = TextEditingController();
  final _widthCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  // Step 3: شفاطات + تقليب
  final _exhCountCtrl = TextEditingController();
  final _exhCapCtrl = TextEditingController();
  final _exhEffCtrl = TextEditingController(text: '100');
  bool _hasVariableCap = false;
  List<TextEditingController> _exhCapCtrls = [];
  // طريقة إدخال قدرة الشفاط: قدرة مباشرة (م³/ساعة) أو قياس بالسم
  bool _useExhSizeInput = false;
  final _exhSizeCtrl = TextEditingController();
  final List<TextEditingController> _exhSizeCtrls = [];
  final _circCountCtrl = TextEditingController();
  final _circCapCtrl = TextEditingController();
  List<TextEditingController> _circFanPosCtrls = [];

  // Step 4: هيترات (منفصلة)
  final _heaterCountCtrl = TextEditingController();
  final _heaterCapCtrl = TextEditingController();
  List<TextEditingController> _heaterPosCtrls = [];

  // Step 5: شبابيك (منفصلة)
  final _winCountCtrl = TextEditingController();
  final _winWidthCtrl = TextEditingController();
  final _winHeightCtrl = TextEditingController();
  WindowDistribution _winDist = WindowDistribution.equal;

  // Step 6: خلايا تبريد
  bool _hasCoolingPad = false;
  final _cpLengthCtrl = TextEditingController();
  final _cpHeightCtrl = TextEditingController();
  final _cpThicknessCtrl = TextEditingController(text: '15');
  CoolingPadPlacement _cpPlacement = CoolingPadPlacement.bothSides;

  // Step 7: حساسات
  bool _hasTempSensor = false;
  final _tempSensorCountCtrl = TextEditingController();
  List<TextEditingController> _tempSensorPosCtrls = [];

  bool _hasHumiditySensor = false;
  final _humSensorCountCtrl = TextEditingController();
  List<TextEditingController> _humSensorPosCtrls = [];

  // حساسات إضافية
  bool _hasPressureSensor = false;
  final _pressureSensorCountCtrl = TextEditingController();
  List<TextEditingController> _pressureSensorPosCtrls = [];

  bool _hasAirSpeedSensor = false;
  final _airSpeedSensorCountCtrl = TextEditingController();
  List<TextEditingController> _airSpeedSensorPosCtrls = [];

  bool get _isEditing => widget.existingBarn != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) _loadExisting();
    _heaterCountCtrl.addListener(_syncHeaterPositions);
    _tempSensorCountCtrl.addListener(_syncTempSensorPositions);
    _humSensorCountCtrl.addListener(_syncHumSensorPositions);
    _pressureSensorCountCtrl.addListener(_syncPressureSensorPositions);
    _airSpeedSensorCountCtrl.addListener(_syncAirSpeedSensorPositions);
    _exhCountCtrl.addListener(_syncExhaustCapCtrls);
    _circCountCtrl.addListener(_syncCircFanPositions);
  }

  void _syncCircFanPositions() {
    final count = int.tryParse(_circCountCtrl.text) ?? 0;
    while (_circFanPosCtrls.length < count) { _circFanPosCtrls.add(TextEditingController()); }
    setState(() {});
  }

  void _syncHeaterPositions() {
    final count = int.tryParse(_heaterCountCtrl.text) ?? 0;
    while (_heaterPosCtrls.length < count) { _heaterPosCtrls.add(TextEditingController()); }
    setState(() {});
  }

  void _syncTempSensorPositions() {
    final count = int.tryParse(_tempSensorCountCtrl.text) ?? 0;
    while (_tempSensorPosCtrls.length < count) { _tempSensorPosCtrls.add(TextEditingController()); }
    setState(() {});
  }

  void _syncHumSensorPositions() {
    final count = int.tryParse(_humSensorCountCtrl.text) ?? 0;
    while (_humSensorPosCtrls.length < count) { _humSensorPosCtrls.add(TextEditingController()); }
    setState(() {});
  }

  void _syncPressureSensorPositions() {
    final count = int.tryParse(_pressureSensorCountCtrl.text) ?? 0;
    while (_pressureSensorPosCtrls.length < count) { _pressureSensorPosCtrls.add(TextEditingController()); }
    setState(() {});
  }

  void _syncAirSpeedSensorPositions() {
    final count = int.tryParse(_airSpeedSensorCountCtrl.text) ?? 0;
    while (_airSpeedSensorPosCtrls.length < count) { _airSpeedSensorPosCtrls.add(TextEditingController()); }
    setState(() {});
  }

  void _syncExhaustCapCtrls() {
    if (!_hasVariableCap) return;
    final count = int.tryParse(_exhCountCtrl.text) ?? 0;
    while (_exhCapCtrls.length < count) { _exhCapCtrls.add(TextEditingController()); }
    while (_exhSizeCtrls.length < count) { _exhSizeCtrls.add(TextEditingController()); }
    setState(() {});
  }

  // حساب قدرة الشفاط من قياسه بالسم: Q = 2.3 × D²
  double _sizeToCapacity(double sizeCm) => sizeCm > 0 ? 2.3 * sizeCm * sizeCm : 0;

  void _loadExisting() {
    final b = widget.existingBarn!;
    _barnType = b.barnType;
    _farmingType = b.farmingType;
    _insulationLevel = b.insulationLevel;
    _nameCtrl.text = b.name;
    _lengthCtrl.text = b.barnLength > 0 ? b.barnLength.toString() : '';
    _widthCtrl.text = b.barnWidth > 0 ? b.barnWidth.toString() : '';
    _heightCtrl.text = b.barnHeight > 0 ? b.barnHeight.toString() : '';
    _exhCountCtrl.text = b.exhaustFanCount > 0 ? b.exhaustFanCount.toString() : '';
    _exhCapCtrl.text = b.exhaustFanCapacity > 0 ? b.exhaustFanCapacity.toString() : '';
    _exhEffCtrl.text = b.exhaustFanEfficiency.toString();
    _circCountCtrl.text = b.circulationFanCount > 0 ? b.circulationFanCount.toString() : '';
    _circCapCtrl.text = b.circulationFanCapacity > 0 ? b.circulationFanCapacity.toString() : '';
    final cPositions = b.circulationFanPositionList;
    _circFanPosCtrls = cPositions.map((p) => TextEditingController(text: p)).toList();
    _heaterCountCtrl.text = b.heaterCount > 0 ? b.heaterCount.toString() : '';
    _heaterCapCtrl.text = b.heaterCapacityBTU > 0 ? b.heaterCapacityBTU.toString() : '';
    final hPositions = b.heaterPositionList;
    _heaterPosCtrls = hPositions.map((p) => TextEditingController(text: p)).toList();
    _winCountCtrl.text = b.windowCount > 0 ? b.windowCount.toString() : '';
    _winWidthCtrl.text = b.windowWidth > 0 ? b.windowWidth.toString() : '';
    _winHeightCtrl.text = b.windowHeight > 0 ? b.windowHeight.toString() : '';
    _winDist = b.windowDistribution;
    _hasCoolingPad = b.hasCoolingPad;
    _cpPlacement = b.coolingPadPlacement;
    _cpLengthCtrl.text = b.coolingPadLength > 0 ? b.coolingPadLength.toString() : '';
    _cpHeightCtrl.text = b.coolingPadHeight > 0 ? b.coolingPadHeight.toString() : '';
    _cpThicknessCtrl.text = b.coolingPadThickness > 0 ? b.coolingPadThickness.toString() : '15';
    _hasTempSensor = b.hasTempSensor;
    _tempSensorCountCtrl.text = b.tempSensorCount > 0 ? b.tempSensorCount.toString() : '';
    _tempSensorPosCtrls = b.tempSensorPositionList.map((p) => TextEditingController(text: p)).toList();
    _hasHumiditySensor = b.hasHumiditySensor;
    _humSensorCountCtrl.text = b.humiditySensorCount > 0 ? b.humiditySensorCount.toString() : '';
    _humSensorPosCtrls = b.humiditySensorPositionList.map((p) => TextEditingController(text: p)).toList();
    // Variable exhaust capacities
    _hasVariableCap = b.hasVariableExhaustCapacity;
    _exhCapCtrls = b.exhaustCapacitiesList.map((c) => TextEditingController(text: c.toStringAsFixed(0))).toList();
    // New sensors
    _hasPressureSensor = b.hasPressureSensor;
    _pressureSensorCountCtrl.text = b.pressureSensorCount > 0 ? b.pressureSensorCount.toString() : '';
    _pressureSensorPosCtrls = b.pressureSensorPositionList.map((p) => TextEditingController(text: p)).toList();
    _hasAirSpeedSensor = b.hasAirSpeedSensor;
    _airSpeedSensorCountCtrl.text = b.airSpeedSensorCount > 0 ? b.airSpeedSensorCount.toString() : '';
    _airSpeedSensorPosCtrls = b.airSpeedSensorPositionList.map((p) => TextEditingController(text: p)).toList();
  }

  BarnData _buildBarn() {
    final barn = widget.existingBarn ?? BarnData();
    barn.name = _nameCtrl.text.trim().isEmpty ? 'عنبر ${DateTime.now().millisecondsSinceEpoch % 1000}' : _nameCtrl.text.trim();
    barn.barnType = _barnType;
    barn.farmingType = _farmingType;
    barn.insulationLevel = _insulationLevel;
    barn.barnLength = double.tryParse(_lengthCtrl.text) ?? 0;
    barn.barnWidth = double.tryParse(_widthCtrl.text) ?? 0;
    barn.barnHeight = double.tryParse(_heightCtrl.text) ?? 0;
    barn.exhaustFanCount = int.tryParse(_exhCountCtrl.text) ?? 0;
    // حساب قدرة الشفاط (من القياس أو مباشرة)
    if (_useExhSizeInput) {
      final sizeCm = double.tryParse(_exhSizeCtrl.text) ?? 0;
      barn.exhaustFanCapacity = _sizeToCapacity(sizeCm);
    } else {
      barn.exhaustFanCapacity = double.tryParse(_exhCapCtrl.text) ?? 0;
    }
    barn.exhaustFanEfficiency = double.tryParse(_exhEffCtrl.text) ?? 100;
    barn.hasVariableExhaustCapacity = _hasVariableCap;
    if (_hasVariableCap) {
      if (_useExhSizeInput) {
        barn.setExhaustCapacities(_exhSizeCtrls.map((c) => _sizeToCapacity(double.tryParse(c.text) ?? 0)).toList());
      } else {
        barn.setExhaustCapacities(_exhCapCtrls.map((c) => double.tryParse(c.text) ?? 0).toList());
      }
    }
    barn.circulationFanCount = int.tryParse(_circCountCtrl.text) ?? 0;
    barn.circulationFanCapacity = double.tryParse(_circCapCtrl.text) ?? 0;
    barn.setCirculationFanPositions(_circFanPosCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList());
    barn.heaterCount = int.tryParse(_heaterCountCtrl.text) ?? 0;
    barn.heaterCapacityBTU = double.tryParse(_heaterCapCtrl.text) ?? 0;
    barn.setHeaterPositions(_heaterPosCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList());
    barn.windowCount = int.tryParse(_winCountCtrl.text) ?? 0;
    barn.windowWidth = double.tryParse(_winWidthCtrl.text) ?? 0;
    barn.windowHeight = double.tryParse(_winHeightCtrl.text) ?? 0;
    barn.windowDistribution = _winDist;
    barn.hasCoolingPad = _hasCoolingPad;
    barn.coolingPadPlacement = _cpPlacement;
    barn.coolingPadLength = double.tryParse(_cpLengthCtrl.text) ?? 0;
    barn.coolingPadHeight = double.tryParse(_cpHeightCtrl.text) ?? 0;
    barn.coolingPadThickness = double.tryParse(_cpThicknessCtrl.text) ?? 15;
    barn.hasTempSensor = _hasTempSensor;
    barn.tempSensorCount = int.tryParse(_tempSensorCountCtrl.text) ?? 0;
    barn.setTempSensorPositions(_tempSensorPosCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList());
    barn.hasHumiditySensor = _hasHumiditySensor;
    barn.humiditySensorCount = int.tryParse(_humSensorCountCtrl.text) ?? 0;
    barn.setHumiditySensorPositions(_humSensorPosCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList());
    barn.hasPressureSensor = _hasPressureSensor;
    barn.pressureSensorCount = int.tryParse(_pressureSensorCountCtrl.text) ?? 0;
    barn.setPressureSensorPositions(_pressureSensorPosCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList());
    barn.hasAirSpeedSensor = _hasAirSpeedSensor;
    barn.airSpeedSensorCount = int.tryParse(_airSpeedSensorCountCtrl.text) ?? 0;
    barn.setAirSpeedSensorPositions(_airSpeedSensorPosCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList());
    barn.updatedAt = DateTime.now();
    return barn;
  }

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل بيانات العنبر' : 'إعداد عنبر جديد', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.white, foregroundColor: const Color(0xFF2C3E50), elevation: 0, centerTitle: true,
      ),
      body: Theme(
        data: Theme.of(context).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: _teal)),
        child: Stepper(currentStep: _step, type: StepperType.vertical, controlsBuilder: (ctx, _) => const SizedBox.shrink(), onStepTapped: (i) => setState(() => _step = i), steps: steps),
      ),
      bottomNavigationBar: _buildBottomBar(steps.length),
    );
  }

  Widget _buildBottomBar(int total) => SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: Row(children: [
    if (_step > 0) Expanded(child: OutlinedButton.icon(onPressed: () => setState(() => _step--), icon: const Icon(Icons.arrow_back_rounded, size: 18), label: const Text('السابق'),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), side: const BorderSide(color: _teal), foregroundColor: _teal))),
    if (_step > 0) const SizedBox(width: 12),
    Expanded(flex: 2, child: ElevatedButton.icon(
      onPressed: () { if (_step < total - 1) { setState(() => _step++); } else { Navigator.pop(context, _buildBarn()); } },
      icon: Icon(_step < total - 1 ? Icons.arrow_forward_rounded : Icons.check_rounded, size: 18), label: Text(_step < total - 1 ? 'التالي' : 'حفظ العنبر'),
      style: ElevatedButton.styleFrom(backgroundColor: _teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0))),
  ])));

  List<Step> _buildSteps() => [
    // 1: نوع العنبر + نوع التربية (مصلح: يظهر للمغلق والمفتوح)
    Step(title: const Text('نوع العنبر', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${_barnType == BarnType.closed ? "مغلق" : "مفتوح"} — ${_farmingType == FarmingType.floor ? "أرضي" : "بطاريات"}'),
      isActive: _step >= 0, state: _step > 0 ? StepState.complete : StepState.indexed,
      content: Column(children: [
        _inp(_nameCtrl, 'اسم العنبر', Icons.home_rounded, hint: 'مثال: عنبر 1'),
        const SizedBox(height: 12),
        _lbl('نوع العنبر:'),
        Row(children: [_choice('مغلق', Icons.door_sliding_rounded, _barnType == BarnType.closed, () => setState(() => _barnType = BarnType.closed)), const SizedBox(width: 10), _choice('مفتوح', Icons.door_back_door_rounded, _barnType == BarnType.open, () => setState(() => _barnType = BarnType.open))]),
        const SizedBox(height: 16),
        // ✅ نوع التربية + شرح الفرق
        Row(children: [Expanded(child: _lbl('نوع التربية:')), UnitInfoButton(info: UnitInfoData.farmingType)]),
        Row(children: [_choice('أرضي', Icons.grass_rounded, _farmingType == FarmingType.floor, () => setState(() => _farmingType = FarmingType.floor)), const SizedBox(width: 10), _choice('بطاريات', Icons.view_column_rounded, _farmingType == FarmingType.battery, () => setState(() => _farmingType = FarmingType.battery))]),
        if (_farmingType == FarmingType.battery) Padding(padding: const EdgeInsets.only(top: 8), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.orange.withOpacity(0.08), borderRadius: BorderRadius.circular(10)), child: const Text('💡 البطاريات تحتاج تهوية أكثر بـ 15% بسبب كثافة التربية ومقاومة الهواء', style: TextStyle(fontSize: 11, color: Colors.orange)))),
        const SizedBox(height: 16),
        // ✅ مستوى عزل العنبر
        _lbl('مستوى عزل العنبر:'),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Row(children: [
            _insulationChoice(
              label: '⭐ ممتاز',
              sublabel: 'U=0.3',
              selected: _insulationLevel == InsulationLevel.excellent,
              color: const Color(0xFF10B981),
              onTap: () => setState(() => _insulationLevel = InsulationLevel.excellent),
            ),
            _insulationChoice(
              label: '🔷 متوسط',
              sublabel: 'U=0.5',
              selected: _insulationLevel == InsulationLevel.average,
              color: const Color(0xFFF59E0B),
              onTap: () => setState(() => _insulationLevel = InsulationLevel.average),
            ),
            _insulationChoice(
              label: '❌ ضعيف',
              sublabel: 'U=0.8',
              selected: _insulationLevel == InsulationLevel.weak,
              color: const Color(0xFFEF4444),
              onTap: () => setState(() => _insulationLevel = InsulationLevel.weak),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blueGrey.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _insulationLevel == InsulationLevel.excellent
                  ? '✅ عزل ممتاز: جدران ساندويتش + سقف معزول جيد — أقل فقد حراري وتوفير في التدفئة'
                  : _insulationLevel == InsulationLevel.weak
                      ? '⚠️ عزل ضعيف: جدران بسيطة — تحتاج هيترات أكثر في الشتاء'
                      : '🔷 عزل متوسط: جدران عادية — موازنة بين الكفاءة والتكلفة',
              style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
            ),
          ),
        ),
      ])),

    // 2: أبعاد
    Step(title: const Text('أبعاد العنبر', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('طول × عرض × ارتفاع'),
      isActive: _step >= 1, state: _step > 1 ? StepState.complete : StepState.indexed,
      content: Column(children: [_inp(_lengthCtrl, 'طول العنبر', Icons.straighten_rounded, unit: 'متر'), _inp(_widthCtrl, 'عرض العنبر', Icons.straighten_rounded, unit: 'متر'), _inp(_heightCtrl, 'ارتفاع العنبر', Icons.height_rounded, unit: 'متر')])),

    // 3: شفاطات + تقليب
    Step(title: const Text('الشفاطات والمراوح', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(_hasVariableCap ? 'قدرات مختلفة' : 'شفاطات + تقليب'),
      isActive: _step >= 2, state: _step > 2 ? StepState.complete : StepState.indexed,
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sec('الشفاطات (Exhaust Fans)', Icons.air_rounded),
        _inp(_exhCountCtrl, 'عدد الشفاطات', Icons.numbers_rounded, isInt: true),
        // Toggle: طريقة إدخال القدرة
        _lbl('طريقة إدخال القدرة:'),
        Row(children: [
          Expanded(child: _inputModeChoice('قدرة م³/ساعة', Icons.speed_rounded, !_useExhSizeInput, () => setState(() => _useExhSizeInput = false))),
          const SizedBox(width: 10),
          Expanded(child: _inputModeChoice('قياس بالسم', Icons.straighten_rounded, _useExhSizeInput, () => setState(() => _useExhSizeInput = true))),
        ]),
        const SizedBox(height: 8),
        // Toggle: قدرات مختلفة
        SwitchListTile(
          title: const Text('الشفاطات بقدرات مختلفة؟', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          subtitle: const Text('فعّل لو عندك شفاطات بأحجام مختلفة', style: TextStyle(fontSize: 11)),
          value: _hasVariableCap, activeColor: _teal,
          onChanged: (v) => setState(() { _hasVariableCap = v; if (v) _syncExhaustCapCtrls(); }),
        ),
        if (!_hasVariableCap) ...[
          if (!_useExhSizeInput) ...[
            Row(children: [Expanded(child: _inp(_exhCapCtrl, 'قدرة الشفاط', Icons.speed_rounded, unit: 'م³/ساعة')), const SizedBox(width: 6), UnitInfoButton(info: UnitInfoData.exhaustCapacity(barnVolume: (double.tryParse(_lengthCtrl.text) ?? 0) * (double.tryParse(_widthCtrl.text) ?? 0) * (double.tryParse(_heightCtrl.text) ?? 0)))]),
          ] else ...[
            _inp(_exhSizeCtrl, 'قُطر الشفاط', Icons.straighten_rounded, unit: 'سم', hint: 'مثال: 127 سم (50 بوصة)'),
            if ((_exhSizeCtrl.text.isNotEmpty)) _computedCapWidget(_exhSizeCtrl.text),
          ],
        ] else ...[
          ..._buildPerFanCapacityFields(),
        ],
        Row(children: [Expanded(child: _inp(_exhEffCtrl, 'كفاءة الشفاط', Icons.percent_rounded, unit: '%')), const SizedBox(width: 6), const UnitInfoButton(info: UnitInfoData.exhaustEfficiency)]),
        const SizedBox(height: 16), _sec('مراوح التقليب', Icons.wind_power_rounded),
        _inp(_circCountCtrl, 'عدد مراوح التقليب', Icons.numbers_rounded, isInt: true), _inp(_circCapCtrl, 'قدرة المروحة', Icons.speed_rounded, unit: 'م³/ساعة'),
        ..._buildCirculationFanPositionFields(),
      ])),

    // 4: الهيترات (منفصلة + مواقع)
    Step(title: const Text('الهيترات', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${_heaterCountCtrl.text.isEmpty ? "0" : _heaterCountCtrl.text} هيتر'),
      isActive: _step >= 3, state: _step > 3 ? StepState.complete : StepState.indexed,
      content: Column(children: [
        _sec('🔥 الهيترات (Heaters)', Icons.local_fire_department_rounded),
        _inp(_heaterCountCtrl, 'عدد الهيترات', Icons.numbers_rounded, isInt: true),
        Row(children: [Expanded(child: _inp(_heaterCapCtrl, 'قدرة الهيتر', Icons.bolt_rounded, unit: 'BTU')), const SizedBox(width: 6), const UnitInfoButton(info: UnitInfoData.heaterBTU)]),
        ..._buildHeaterPositionFields(),
      ])),

    // 5: الشبابيك (منفصلة)
    Step(title: const Text('الشبابيك / الفتحات', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${_winCountCtrl.text.isEmpty ? "0" : _winCountCtrl.text} شباك'),
      isActive: _step >= 4, state: _step > 4 ? StepState.complete : StepState.indexed,
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sec('🪟 الشبابيك / الفتحات', Icons.window_rounded),
        _inp(_winCountCtrl, 'عدد الشبابيك', Icons.numbers_rounded, isInt: true),
        _inp(_winWidthCtrl, 'عرض الشباك', Icons.straighten_rounded, unit: 'متر'),
        _inp(_winHeightCtrl, 'ارتفاع الشباك', Icons.height_rounded, unit: 'متر'),
        const SizedBox(height: 12),
        _lbl('توزيع الشبابيك على الجدران:'),
        Row(children: [
          _choice('متساوي', Icons.swap_horiz_rounded, _winDist == WindowDistribution.equal, () => setState(() => _winDist = WindowDistribution.equal)),
          const SizedBox(width: 8),
          _choice('يمين فقط', Icons.align_horizontal_right_rounded, _winDist == WindowDistribution.rightOnly, () => setState(() => _winDist = WindowDistribution.rightOnly)),
          const SizedBox(width: 8),
          _choice('شمال فقط', Icons.align_horizontal_left_rounded, _winDist == WindowDistribution.leftOnly, () => setState(() => _winDist = WindowDistribution.leftOnly)),
        ]),
        Padding(padding: const EdgeInsets.only(top: 8), child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: _teal.withOpacity(0.06), borderRadius: BorderRadius.circular(10)),
          child: Text(_winDist == WindowDistribution.equal
            ? '💡 الشبابيك موزعة بالتساوي: ${((int.tryParse(_winCountCtrl.text) ?? 0) / 2).ceil()} يمين + ${((int.tryParse(_winCountCtrl.text) ?? 0) / 2).floor()} شمال'
            : _winDist == WindowDistribution.rightOnly
              ? '💡 كل الشبابيك على الجنب الأيمن: ${_winCountCtrl.text.isEmpty ? "0" : _winCountCtrl.text} شباك'
              : '💡 كل الشبابيك على الجنب الشمال: ${_winCountCtrl.text.isEmpty ? "0" : _winCountCtrl.text} شباك',
            style: const TextStyle(fontSize: 11, color: _teal)))),
      ])),

    // 6: خلايا تبريد
    Step(title: const Text('خلايا التبريد', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(_hasCoolingPad ? 'متوفرة' : 'غير متوفرة'),
      isActive: _step >= 5, state: _step > 5 ? StepState.complete : StepState.indexed,
      content: Column(children: [
        SwitchListTile(title: const Text('يوجد خلايا تبريد', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), value: _hasCoolingPad, activeColor: _teal, onChanged: (v) => setState(() => _hasCoolingPad = v)),
        if (_hasCoolingPad) ...[
          const SizedBox(height: 12), _lbl('موقع خلايا التبريد:'),
          Row(children: [
            Expanded(child: _choice('الجنبين', Icons.swap_horiz, _cpPlacement == CoolingPadPlacement.bothSides, () => setState(() => _cpPlacement = CoolingPadPlacement.bothSides))),
            const SizedBox(width: 4),
            Expanded(child: _choice('يمين', Icons.align_horizontal_right, _cpPlacement == CoolingPadPlacement.rightSide, () => setState(() => _cpPlacement = CoolingPadPlacement.rightSide))),
            const SizedBox(width: 4),
            Expanded(child: _choice('شمال', Icons.align_horizontal_left, _cpPlacement == CoolingPadPlacement.leftSide, () => setState(() => _cpPlacement = CoolingPadPlacement.leftSide))),
            const SizedBox(width: 4),
            Expanded(child: _choice('الواجهة', Icons.vertical_align_top, _cpPlacement == CoolingPadPlacement.front, () => setState(() => _cpPlacement = CoolingPadPlacement.front))),
          ]),
          const SizedBox(height: 12),
          _inp(_cpLengthCtrl, 'الطول الإجمالي', Icons.straighten_rounded, unit: 'متر'),
          _inp(_cpHeightCtrl, 'الارتفاع', Icons.height_rounded, unit: 'متر'),
          Row(children: [Expanded(child: _inp(_cpThicknessCtrl, 'السُمك', Icons.layers_rounded, unit: 'سم')), const SizedBox(width: 6), const UnitInfoButton(info: UnitInfoData.coolingPadThickness)]),
        ],
      ])),

    // 7: الحساسات (حرارة + رطوبة + مواقع)
    Step(title: const Text('الحساسات', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(_hasTempSensor || _hasHumiditySensor ? 'مُفعّلة' : 'غير مُفعّلة'),
      isActive: _step >= 6, state: _step > 6 ? StepState.complete : StepState.indexed,
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // حساسات الحرارة
        Row(children: [Expanded(child: SwitchListTile(title: const Text('حساسات الحرارة 🌡️', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), value: _hasTempSensor, activeColor: _teal, onChanged: (v) => setState(() => _hasTempSensor = v))), const UnitInfoButton(info: UnitInfoData.tempSensor)]),
        if (_hasTempSensor) ...[
          _inp(_tempSensorCountCtrl, 'عدد حساسات الحرارة', Icons.numbers_rounded, isInt: true),
          ..._buildSensorPositionFields(_tempSensorPosCtrls, 'حساس الحرارة', '20م من الباب'),
        ],
        const Divider(height: 24),
        // حساسات الرطوبة
        Row(children: [Expanded(child: SwitchListTile(title: const Text('حساسات الرطوبة 💧', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), value: _hasHumiditySensor, activeColor: _teal, onChanged: (v) => setState(() => _hasHumiditySensor = v))), const UnitInfoButton(info: UnitInfoData.humiditySensor)]),
        if (_hasHumiditySensor) ...[
          _inp(_humSensorCountCtrl, 'عدد حساسات الرطوبة', Icons.numbers_rounded, isInt: true),
          ..._buildSensorPositionFields(_humSensorPosCtrls, 'حساس الرطوبة', '50م من الباب'),
        ],
        const Divider(height: 24),
        // حساس ضغط الهواء
        Row(children: [Expanded(child: SwitchListTile(title: const Text('حساس ضغط الهواء 📊', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), value: _hasPressureSensor, activeColor: _teal, onChanged: (v) => setState(() => _hasPressureSensor = v))), const UnitInfoButton(info: UnitInfoData.staticPressure)]),
        if (_hasPressureSensor) ...[
          _inp(_pressureSensorCountCtrl, 'عدد حساسات الضغط', Icons.numbers_rounded, isInt: true),
          ..._buildSensorPositionFields(_pressureSensorPosCtrls, 'حساس الضغط', 'عند الفتحات'),
        ],
        const Divider(height: 24),
        // حساس سرعة الهواء
        Row(children: [Expanded(child: SwitchListTile(title: const Text('حساس سرعة الهواء 🌀', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), value: _hasAirSpeedSensor, activeColor: _teal, onChanged: (v) => setState(() => _hasAirSpeedSensor = v))), const UnitInfoButton(info: UnitInfoData.airSpeed)]),
        if (_hasAirSpeedSensor) ...[
          _inp(_airSpeedSensorCountCtrl, 'عدد حساسات السرعة', Icons.numbers_rounded, isInt: true),
          ..._buildSensorPositionFields(_airSpeedSensorPosCtrls, 'حساس السرعة', 'منتصف العنبر'),
        ],
      ])),
  ];

  // ── حقول قدرة كل شفاط على حدة ──
  List<Widget> _buildPerFanCapacityFields() {
    final count = int.tryParse(_exhCountCtrl.text) ?? 0;
    if (count == 0) return [const Padding(padding: EdgeInsets.all(8), child: Text('حدد عدد الشفاطات أولاً', style: TextStyle(fontSize: 12, color: Colors.grey)))];
    if (_useExhSizeInput) {
      return [
        _lbl('قُطر كل شفاط (سم):'),
        ...List.generate(count.clamp(0, 20), (i) {
          final ctrl = i < _exhSizeCtrls.length ? _exhSizeCtrls[i] : null;
          final sizeCm = double.tryParse(ctrl?.text ?? '') ?? 0;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(bottom: 4), child: TextField(
              controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: 'شفاط ${i + 1}', hintText: 'مثال: 127', prefixIcon: const Icon(Icons.straighten_rounded, size: 18, color: _teal),
                suffixText: 'سم', filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _teal, width: 1.5)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), labelStyle: const TextStyle(fontSize: 12)),
            )),
            if (sizeCm > 0) Padding(padding: const EdgeInsets.only(bottom: 8, right: 4), child: _computedCapWidget(ctrl?.text ?? '')),
          ]);
        }),
      ];
    }
    return [
      _lbl('قدرة كل شفاط (م³/ساعة):'),
      ...List.generate(count.clamp(0, 20), (i) => Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(
        controller: i < _exhCapCtrls.length ? _exhCapCtrls[i] : null,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: 'شفاط ${i + 1}', hintText: 'مثال: 35000', prefixIcon: const Icon(Icons.air_rounded, size: 18, color: _teal),
          suffixText: 'م³/س', filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _teal, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), labelStyle: const TextStyle(fontSize: 12)),
      ))),
    ];
  }

  // ── حقول مواقع مراوح التقليب الديناميكية ──
  List<Widget> _buildCirculationFanPositionFields() {
    final count = int.tryParse(_circCountCtrl.text) ?? 0;
    if (count == 0) return [];
    return [
      const SizedBox(height: 12), _lbl('مواقع مراوح التقليب:'),
      ...List.generate(count.clamp(0, 20), (i) => Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(
        controller: i < _circFanPosCtrls.length ? _circFanPosCtrls[i] : null,
        decoration: InputDecoration(labelText: 'مروحة تقليب ${i + 1}', hintText: 'مثال: ${(i + 1) * 20}م من الباب', prefixIcon: const Icon(Icons.wind_power_rounded, size: 18, color: Colors.blue),
          filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blue, width: 1.5)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), labelStyle: const TextStyle(fontSize: 12)),
      ))),
    ];
  }

  // ── حقول مواقع الهيترات الديناميكية ──
  List<Widget> _buildHeaterPositionFields() {
    final count = int.tryParse(_heaterCountCtrl.text) ?? 0;
    if (count == 0) return [];
    return [
      const SizedBox(height: 12), _lbl('مواقع الهيترات في العنبر:'),
      ...List.generate(count.clamp(0, 20), (i) => Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(
        controller: i < _heaterPosCtrls.length ? _heaterPosCtrls[i] : null,
        decoration: InputDecoration(labelText: 'هيتر ${i + 1}', hintText: 'مثال: ${(i + 1) * 30}م من الباب', prefixIcon: const Icon(Icons.location_on_rounded, size: 18, color: Colors.orange),
          filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.orange, width: 1.5)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), labelStyle: const TextStyle(fontSize: 12)),
      ))),
    ];
  }

  // ── حقول مواقع الحساسات الديناميكية ──
  List<Widget> _buildSensorPositionFields(List<TextEditingController> ctrls, String label, String hint) {
    final count = ctrls.length;
    if (count == 0) return [];
    return [
      const SizedBox(height: 8), _lbl('مواقع الحساسات:'),
      ...List.generate(count.clamp(0, 10), (i) => Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(
        controller: ctrls[i],
        decoration: InputDecoration(labelText: '$label ${i + 1}', hintText: 'مثال: $hint', prefixIcon: const Icon(Icons.sensors_rounded, size: 18, color: _teal),
          filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _teal, width: 1.5)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), labelStyle: const TextStyle(fontSize: 12)),
      ))),
    ];
  }

  // ── Widgets مساعدة ──
  Widget _inp(TextEditingController c, String l, IconData ic, {String? unit, String? hint, bool isInt = false}) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: c, keyboardType: TextInputType.numberWithOptions(decimal: !isInt),
    decoration: InputDecoration(labelText: l, hintText: hint, prefixIcon: Icon(ic, size: 20, color: _teal), suffixText: unit, filled: true, fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _teal, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), labelStyle: const TextStyle(fontSize: 13)), style: const TextStyle(fontSize: 15)));

  Widget _choice(String l, IconData ic, bool sel, VoidCallback onTap) => Expanded(child: GestureDetector(onTap: onTap, child: AnimatedContainer(duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: BoxDecoration(color: sel ? _teal.withOpacity(0.1) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: sel ? _teal : const Color(0xFFE0E0E0), width: sel ? 2 : 1)),
    child: Column(children: [Icon(ic, color: sel ? _teal : const Color(0xFF95A5A6), size: 28), const SizedBox(height: 6), Text(l, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal, color: sel ? _teal : const Color(0xFF7F8C8D), fontSize: 13))]))));

  // Toggle بين طريقة الإدخال (قدرة / قياس)
  Widget _inputModeChoice(String l, IconData ic, bool sel, VoidCallback onTap) =>
    GestureDetector(onTap: onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: sel ? _teal.withOpacity(0.12) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sel ? _teal : const Color(0xFFE0E0E0), width: sel ? 2 : 1)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(ic, size: 16, color: sel ? _teal : const Color(0xFF95A5A6)),
        const SizedBox(width: 6),
        Flexible(child: Text(l, style: TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal, color: sel ? _teal : const Color(0xFF7F8C8D), fontSize: 12))),
      ])));

  // عرض القدرة المحسوبة من القياس
  Widget _computedCapWidget(String sizeText) {
    final sizeCm = double.tryParse(sizeText) ?? 0;
    if (sizeCm <= 0) return const SizedBox.shrink();
    final cap = _sizeToCapacity(sizeCm);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: _teal.withOpacity(0.07), borderRadius: BorderRadius.circular(10), border: Border.all(color: _teal.withOpacity(0.3))),
      child: Row(children: [
        const Icon(Icons.calculate_rounded, size: 16, color: _teal),
        const SizedBox(width: 8),
        Text('القدرة المحسوبة: ${cap.toStringAsFixed(0)} م³/ساعة', style: const TextStyle(fontSize: 12, color: _teal, fontWeight: FontWeight.w600)),
      ]));
  }

  /// زر اختيار مستوى العزل
  Widget _insulationChoice({
    required String label,
    required String sublabel,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) =>
      Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: selected ? color.withOpacity(0.15) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: selected ? color : const Color(0xFFE0E0E0),
                  width: selected ? 2 : 1),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      color: selected ? color : const Color(0xFF7F8C8D))),
              const SizedBox(height: 2),
              Text(sublabel,
                  style: TextStyle(
                      fontSize: 10,
                      color: selected ? color.withOpacity(0.8) : const Color(0xFFBDBDBD))),
            ]),
          ),
        ),
      );

  Widget _sec(String t, IconData ic) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [Icon(ic, size: 18, color: _teal), const SizedBox(width: 8), Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2C3E50)))]));

  Widget _lbl(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Align(alignment: Alignment.centerRight, child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))));

  @override
  void dispose() {
    for (final c in [_nameCtrl, _lengthCtrl, _widthCtrl, _heightCtrl, _exhCountCtrl, _exhCapCtrl, _exhSizeCtrl, _exhEffCtrl, _circCountCtrl, _circCapCtrl, _heaterCountCtrl, _heaterCapCtrl, _winCountCtrl, _winWidthCtrl, _winHeightCtrl, _cpLengthCtrl, _cpHeightCtrl, _cpThicknessCtrl, _tempSensorCountCtrl, _humSensorCountCtrl, _pressureSensorCountCtrl, _airSpeedSensorCountCtrl]) { c.dispose(); }
    for (final c in _heaterPosCtrls) { c.dispose(); }
    for (final c in _circFanPosCtrls) { c.dispose(); }
    for (final c in _tempSensorPosCtrls) { c.dispose(); }
    for (final c in _humSensorPosCtrls) { c.dispose(); }
    for (final c in _pressureSensorPosCtrls) { c.dispose(); }
    for (final c in _airSpeedSensorPosCtrls) { c.dispose(); }
    for (final c in _exhCapCtrls) { c.dispose(); }
    for (final c in _exhSizeCtrls) { c.dispose(); }
    super.dispose();
  }
}
