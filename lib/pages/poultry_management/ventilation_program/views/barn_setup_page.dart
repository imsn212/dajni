// barn_setup_page.dart — V5 (4 خطوات ذكية + قوالب جاهزة + معاينة حية + Sliders للمواقع)
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/barn_data.dart';
import '../ventilation_studio/engine/barn_layout.dart';
import '../ventilation_studio/engine/materials.dart';
import '../ventilation_studio/studio_controller.dart';
import '../ventilation_studio/widgets/plan_view_painter.dart';
import 'unit_info_dialog.dart';

class BarnSetupPage extends StatefulWidget {
  final BarnData? existingBarn;
  const BarnSetupPage({super.key, this.existingBarn});
  @override
  State<BarnSetupPage> createState() => _BarnSetupPageState();
}

class _BarnSetupPageState extends State<BarnSetupPage> {
  int _step = 0;
  bool _showPreview = true;
  static const _teal = Color(0xFF00838F);

  // Step 1: القوالب والهيكل والعزل
  BarnType _barnType = BarnType.closed;
  FarmingType _farmingType = FarmingType.floor;
  InsulationLevel _insulationLevel = InsulationLevel.average;
  RoofMaterial _roofMaterial = RoofMaterial.legacy;
  WallMaterial _wallMaterial = WallMaterial.legacy;
  final _nameCtrl = TextEditingController();

  // Step 2: الأبعاد والشبابيك
  final _lengthCtrl = TextEditingController(text: '100');
  final _widthCtrl = TextEditingController(text: '12');
  final _heightCtrl = TextEditingController(text: '3');
  final _winCountCtrl = TextEditingController(text: '40');
  final _winWidthCtrl = TextEditingController(text: '1.0');
  final _winHeightCtrl = TextEditingController(text: '0.5');
  final _winSillCtrl = TextEditingController(text: '1.2');
  WindowDistribution _winDist = WindowDistribution.equal;

  // Step 3: الشفاطات والتبريد والتقليب
  FanPlacement _fanPlacement = FanPlacement.endWall;
  final _exhCountCtrl = TextEditingController(text: '10');
  final _exhCapCtrl = TextEditingController(text: '44000');
  final _exhEffCtrl = TextEditingController(text: '100');
  bool _hasVariableCap = false;
  List<TextEditingController> _exhCapCtrls = [];

  bool _hasCoolingPad = true;
  final _cpLengthCtrl = TextEditingController(text: '20');
  final _cpHeightCtrl = TextEditingController(text: '1.8');
  final _cpThicknessCtrl = TextEditingController(text: '15');
  CoolingPadPlacement _cpPlacement = CoolingPadPlacement.bothSides;

  final _circCountCtrl = TextEditingController(text: '0');
  final _circCapCtrl = TextEditingController(text: '5000');
  List<double> _circFanPosMeters = [];

  // Step 4: التدفئة والحساسات
  HeaterType _heaterType = HeaterType.directGas;
  final _heaterCountCtrl = TextEditingController(text: '3');
  final _heaterCapCtrl = TextEditingController(text: '100000');
  List<double> _heaterPosMeters = [20, 50, 80];

  bool _hasTempSensor = true;
  final _tempSensorCountCtrl = TextEditingController(text: '3');
  List<double> _tempSensorPosMeters = [20, 50, 80];

  bool _hasHumiditySensor = true;
  final _humSensorCountCtrl = TextEditingController(text: '1');
  List<double> _humSensorPosMeters = [50];

  bool _hasPressureSensor = false;
  final _pressureSensorCountCtrl = TextEditingController();
  List<double> _pressureSensorPosMeters = [];

  bool _hasAirSpeedSensor = false;
  final _airSpeedSensorCountCtrl = TextEditingController();
  List<double> _airSpeedSensorPosMeters = [];

  bool get _isEditing => widget.existingBarn != null;
  double get _barnL => math.max(10.0, double.tryParse(_lengthCtrl.text) ?? 100.0);
  double get _barnW => math.max(4.0, double.tryParse(_widthCtrl.text) ?? 12.0);
  double get _barnH => math.max(2.0, double.tryParse(_heightCtrl.text) ?? 3.0);

  @override
  void initState() {
    super.initState();
    if (_isEditing) _loadExisting();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _lengthCtrl.dispose();
    _widthCtrl.dispose();
    _heightCtrl.dispose();
    _winCountCtrl.dispose();
    _winWidthCtrl.dispose();
    _winHeightCtrl.dispose();
    _winSillCtrl.dispose();
    _exhCountCtrl.dispose();
    _exhCapCtrl.dispose();
    _exhEffCtrl.dispose();
    for (final c in _exhCapCtrls) {
      c.dispose();
    }
    _cpLengthCtrl.dispose();
    _cpHeightCtrl.dispose();
    _cpThicknessCtrl.dispose();
    _circCountCtrl.dispose();
    _circCapCtrl.dispose();
    _heaterCountCtrl.dispose();
    _heaterCapCtrl.dispose();
    _tempSensorCountCtrl.dispose();
    _humSensorCountCtrl.dispose();
    _pressureSensorCountCtrl.dispose();
    _airSpeedSensorCountCtrl.dispose();
    super.dispose();
  }

  List<double> _parseMeterList(List<String> texts, int count, double L) {
    if (count <= 0) return [];
    return List<double>.generate(count, (i) {
      final fallback = (L * (i + 1) / (count + 1)).roundToDouble();
      if (i < texts.length) {
        final m = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(texts[i]);
        if (m != null) {
          return (double.tryParse(m.group(1)!) ?? fallback).clamp(1.0, L - 1.0);
        }
      }
      return fallback.clamp(1.0, L - 1.0);
    });
  }

  void _syncMeters(List<double> list, int count) {
    final L = _barnL;
    if (count <= 0) {
      list.clear();
      return;
    }
    if (list.length != count) {
      list
        ..clear()
        ..addAll(List<double>.generate(count, (i) => (L * (i + 1) / (count + 1)).clamp(1.0, L - 1.0)));
    }
  }

  void _loadExisting() {
    final b = widget.existingBarn!;
    _barnType = b.barnType;
    _farmingType = b.farmingType;
    _insulationLevel = b.insulationLevel;
    _roofMaterial = b.roofMaterial;
    _wallMaterial = b.wallMaterial;
    _fanPlacement = b.fanPlacement;
    _heaterType = b.heaterType;
    _nameCtrl.text = b.name;
    _lengthCtrl.text = b.barnLength > 0 ? b.barnLength.toStringAsFixed(0) : '100';
    _widthCtrl.text = b.barnWidth > 0 ? b.barnWidth.toStringAsFixed(0) : '12';
    _heightCtrl.text = b.barnHeight > 0 ? b.barnHeight.toStringAsFixed(1) : '3';
    final L = b.barnLength > 0 ? b.barnLength : 100.0;

    _exhCountCtrl.text = b.exhaustFanCount.toString();
    _exhCapCtrl.text = b.exhaustFanCapacity > 0 ? b.exhaustFanCapacity.toStringAsFixed(0) : '36000';
    _exhEffCtrl.text = b.exhaustFanEfficiency.toStringAsFixed(0);
    _hasVariableCap = b.hasVariableExhaustCapacity;
    _exhCapCtrls = b.exhaustCapacitiesList
        .map((c) => TextEditingController(text: c.toStringAsFixed(0)))
        .toList();

    _circCountCtrl.text = b.circulationFanCount.toString();
    _circCapCtrl.text = b.circulationFanCapacity > 0 ? b.circulationFanCapacity.toStringAsFixed(0) : '5000';
    _circFanPosMeters = _parseMeterList(b.circulationFanPositionList, b.circulationFanCount, L);

    _heaterCountCtrl.text = b.heaterCount.toString();
    _heaterCapCtrl.text = b.heaterCapacityBTU > 0 ? b.heaterCapacityBTU.toStringAsFixed(0) : '100000';
    _heaterPosMeters = _parseMeterList(b.heaterPositionList, b.heaterCount, L);

    _winCountCtrl.text = b.windowCount.toString();
    _winWidthCtrl.text = b.windowWidth > 0 ? b.windowWidth.toString() : '1.0';
    _winHeightCtrl.text = b.windowHeight > 0 ? b.windowHeight.toString() : '0.5';
    _winSillCtrl.text = b.sillHeight.toStringAsFixed(1);
    _winDist = b.windowDistribution;

    _hasCoolingPad = b.hasCoolingPad;
    _cpPlacement = b.coolingPadPlacement;
    _cpLengthCtrl.text = b.coolingPadLength > 0 ? b.coolingPadLength.toStringAsFixed(0) : '20';
    _cpHeightCtrl.text = b.coolingPadHeight > 0 ? b.coolingPadHeight.toString() : '1.8';
    _cpThicknessCtrl.text = b.coolingPadThickness > 0 ? b.coolingPadThickness.toStringAsFixed(0) : '15';

    _hasTempSensor = b.hasTempSensor;
    _tempSensorCountCtrl.text = b.tempSensorCount.toString();
    _tempSensorPosMeters = _parseMeterList(b.tempSensorPositionList, b.tempSensorCount, L);

    _hasHumiditySensor = b.hasHumiditySensor;
    _humSensorCountCtrl.text = b.humiditySensorCount.toString();
    _humSensorPosMeters = _parseMeterList(b.humiditySensorPositionList, b.humiditySensorCount, L);

    _hasPressureSensor = b.hasPressureSensor;
    _pressureSensorCountCtrl.text = b.pressureSensorCount.toString();
    _pressureSensorPosMeters = _parseMeterList(b.pressureSensorPositionList, b.pressureSensorCount, L);

    _hasAirSpeedSensor = b.hasAirSpeedSensor;
    _airSpeedSensorCountCtrl.text = b.airSpeedSensorCount.toString();
    _airSpeedSensorPosMeters = _parseMeterList(b.airSpeedSensorPositionList, b.airSpeedSensorCount, L);
  }

  void _applyPreset(int idx) {
    setState(() {
      switch (idx) {
        case 0: // مغلق صغير 50×12×3
          _barnType = BarnType.closed;
          _insulationLevel = InsulationLevel.excellent;
          _roofMaterial = RoofMaterial.sandwich5cm;
          _wallMaterial = WallMaterial.brickFoam5cm;
          _lengthCtrl.text = '50';
          _widthCtrl.text = '12';
          _heightCtrl.text = '3';
          _exhCountCtrl.text = '6';
          _exhCapCtrl.text = '44000';
          _fanPlacement = FanPlacement.endWall;
          _winCountCtrl.text = '20';
          _winWidthCtrl.text = '1.0';
          _winHeightCtrl.text = '0.5';
          _hasCoolingPad = true;
          _cpLengthCtrl.text = '12';
          _cpHeightCtrl.text = '1.8';
          _heaterCountCtrl.text = '2';
          _heaterCapCtrl.text = '100000';
          break;
        case 1: // مغلق قياسي 100×12×3
          _barnType = BarnType.closed;
          _insulationLevel = InsulationLevel.excellent;
          _roofMaterial = RoofMaterial.sandwich5cm;
          _wallMaterial = WallMaterial.brickFoam5cm;
          _lengthCtrl.text = '100';
          _widthCtrl.text = '12';
          _heightCtrl.text = '3';
          _exhCountCtrl.text = '10';
          _exhCapCtrl.text = '44000';
          _fanPlacement = FanPlacement.endWall;
          _winCountCtrl.text = '40';
          _winWidthCtrl.text = '1.0';
          _winHeightCtrl.text = '0.5';
          _hasCoolingPad = true;
          _cpLengthCtrl.text = '20';
          _cpHeightCtrl.text = '1.8';
          _heaterCountCtrl.text = '3';
          _heaterCapCtrl.text = '120000';
          break;
        case 2: // مغلق كبير 100×15×3.2
          _barnType = BarnType.closed;
          _insulationLevel = InsulationLevel.excellent;
          _roofMaterial = RoofMaterial.sandwich10cm;
          _wallMaterial = WallMaterial.sandwich5cm;
          _lengthCtrl.text = '100';
          _widthCtrl.text = '15';
          _heightCtrl.text = '3.2';
          _exhCountCtrl.text = '12';
          _exhCapCtrl.text = '44000';
          _fanPlacement = FanPlacement.endWall;
          _winCountCtrl.text = '44';
          _winWidthCtrl.text = '1.0';
          _winHeightCtrl.text = '0.5';
          _hasCoolingPad = true;
          _cpLengthCtrl.text = '26';
          _cpHeightCtrl.text = '1.8';
          _heaterCountCtrl.text = '4';
          _heaterCapCtrl.text = '120000';
          break;
        case 3: // مفتوح 60×12×3
          _barnType = BarnType.open;
          _insulationLevel = InsulationLevel.average;
          _roofMaterial = RoofMaterial.asbestosCement;
          _wallMaterial = WallMaterial.plasticCurtain;
          _lengthCtrl.text = '60';
          _widthCtrl.text = '12';
          _heightCtrl.text = '3';
          _exhCountCtrl.text = '2';
          _exhCapCtrl.text = '36000';
          _fanPlacement = FanPlacement.endWall;
          _winCountCtrl.text = '24';
          _winWidthCtrl.text = '2.0';
          _winHeightCtrl.text = '1.2';
          _hasCoolingPad = false;
          _heaterCountCtrl.text = '3';
          _heaterCapCtrl.text = '100000';
          break;
      }
      _syncMeters(_heaterPosMeters, int.tryParse(_heaterCountCtrl.text) ?? 0);
      _syncMeters(_tempSensorPosMeters, int.tryParse(_tempSensorCountCtrl.text) ?? 0);
      _syncMeters(_humSensorPosMeters, int.tryParse(_humSensorCountCtrl.text) ?? 0);
    });
  }

  void _fillBarn(BarnData barn) {
    barn.name = _nameCtrl.text.trim().isEmpty ? 'معاينة' : _nameCtrl.text.trim();
    barn.barnType = _barnType;
    barn.farmingType = _farmingType;
    barn.insulationLevel = _insulationLevel;
    barn.roofMaterial = _roofMaterial;
    barn.wallMaterial = _wallMaterial;
    barn.fanPlacement = _fanPlacement;
    barn.heaterType = _heaterType;
    barn.windowSillHeight = double.tryParse(_winSillCtrl.text);

    barn.barnLength = double.tryParse(_lengthCtrl.text) ?? 0;
    barn.barnWidth = double.tryParse(_widthCtrl.text) ?? 0;
    barn.barnHeight = double.tryParse(_heightCtrl.text) ?? 0;

    barn.exhaustFanCount = int.tryParse(_exhCountCtrl.text) ?? 0;
    barn.exhaustFanCapacity = double.tryParse(_exhCapCtrl.text) ?? 0;
    barn.exhaustFanEfficiency = double.tryParse(_exhEffCtrl.text) ?? 100;
    barn.hasVariableExhaustCapacity = _hasVariableCap;
    if (_hasVariableCap) {
      barn.setExhaustCapacities(_exhCapCtrls.map((c) => double.tryParse(c.text) ?? 0).toList());
    }

    barn.circulationFanCount = int.tryParse(_circCountCtrl.text) ?? 0;
    barn.circulationFanCapacity = double.tryParse(_circCapCtrl.text) ?? 0;
    barn.setCirculationFanPositions(
      _circFanPosMeters.map((m) => '${m.toStringAsFixed(0)}م من الباب').toList(),
    );

    barn.heaterCount = int.tryParse(_heaterCountCtrl.text) ?? 0;
    barn.heaterCapacityBTU = double.tryParse(_heaterCapCtrl.text) ?? 0;
    barn.setHeaterPositions(
      _heaterPosMeters.map((m) => '${m.toStringAsFixed(0)}م من الباب').toList(),
    );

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
    barn.tempSensorCount = _hasTempSensor ? (int.tryParse(_tempSensorCountCtrl.text) ?? 0) : 0;
    barn.setTempSensorPositions(
      _tempSensorPosMeters.map((m) => '${m.toStringAsFixed(0)}م من الباب').toList(),
    );

    barn.hasHumiditySensor = _hasHumiditySensor;
    barn.humiditySensorCount = _hasHumiditySensor ? (int.tryParse(_humSensorCountCtrl.text) ?? 0) : 0;
    barn.setHumiditySensorPositions(
      _humSensorPosMeters.map((m) => '${m.toStringAsFixed(0)}م من الباب').toList(),
    );

    barn.hasPressureSensor = _hasPressureSensor;
    barn.pressureSensorCount = _hasPressureSensor ? (int.tryParse(_pressureSensorCountCtrl.text) ?? 0) : 0;
    barn.setPressureSensorPositions(
      _pressureSensorPosMeters.map((m) => '${m.toStringAsFixed(0)}م من الباب').toList(),
    );

    barn.hasAirSpeedSensor = _hasAirSpeedSensor;
    barn.airSpeedSensorCount = _hasAirSpeedSensor ? (int.tryParse(_airSpeedSensorCountCtrl.text) ?? 0) : 0;
    barn.setAirSpeedSensorPositions(
      _airSpeedSensorPosMeters.map((m) => '${m.toStringAsFixed(0)}م من الباب').toList(),
    );
  }

  BarnData _fillPreview() {
    final preview = BarnData();
    _fillBarn(preview);
    return preview;
  }

  BarnData _buildBarn() {
    final barn = widget.existingBarn ?? BarnData();
    _fillBarn(barn);
    if (_nameCtrl.text.trim().isEmpty) {
      barn.name = 'عنبر ${DateTime.now().millisecondsSinceEpoch % 1000}';
    }
    barn.updatedAt = DateTime.now();
    return barn;
  }

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل بيانات العنبر' : 'إعداد عنبر جديد',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showPreview ? Icons.visibility_off_rounded : Icons.visibility_rounded),
            tooltip: 'معاينة العنبر',
            onPressed: () => setState(() => _showPreview = !_showPreview),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showPreview)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: PlanViewWidget(
                layout: BarnLayout.fromBarn(_fillPreview()),
                result: null,
                layer: StudioLayer.effective,
                targetTemp: 30,
                idealSpeed: 0.5,
                day: 1,
                height: 150,
              ),
            ),
          Expanded(
            child: Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(primary: _teal),
              ),
              child: Stepper(
                currentStep: _step,
                type: StepperType.vertical,
                controlsBuilder: (ctx, _) => const SizedBox.shrink(),
                onStepTapped: (i) => setState(() => _step = i),
                steps: steps,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(steps.length),
    );
  }

  Widget _buildBottomBar(int total) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              if (_step > 0)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _step--),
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
              if (_step > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_step < total - 1) {
                      setState(() => _step++);
                    } else {
                      Navigator.pop(context, _buildBarn());
                    }
                  },
                  icon: Icon(_step < total - 1 ? Icons.arrow_forward_rounded : Icons.check_rounded, size: 18),
                  label: Text(_step < total - 1 ? 'التالي' : 'حفظ العنبر'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  List<Step> _buildSteps() {
    final floorArea = _barnL * _barnW;
    final volume = floorArea * _barnH;
    final winCount = int.tryParse(_winCountCtrl.text) ?? 0;
    final winW = double.tryParse(_winWidthCtrl.text) ?? 0;
    final winH = double.tryParse(_winHeightCtrl.text) ?? 0;
    final totalWinArea = winCount * winW * winH;

    final heaterCount = int.tryParse(_heaterCountCtrl.text) ?? 0;
    final heaterBtu = double.tryParse(_heaterCapCtrl.text) ?? 0;
    final totalHeatW = heaterCount * heaterBtu * PhysicsConstants.btuPerHourToWatt;
    final heatWPerM2 = floorArea > 0 ? totalHeatW / floorArea : 0.0;

    return [
      // 1: القوالب والهيكل والعزل
      Step(
        title: const Text('القوالب والهيكل والعزل', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${_barnType == BarnType.closed ? "مغلق" : "مفتوح"} • ${_roofMaterial == RoofMaterial.legacy ? BarnMaterials.insulationLabel(_insulationLevel) : BarnMaterials.roofSpec(_roofMaterial, _insulationLevel).labelAr}'),
        isActive: _step >= 0,
        state: _step > 0 ? StepState.complete : StepState.indexed,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_isEditing) ...[
              _lbl('قوالب جاهزة للعنابر المصرية (تعبئة بضغطة واحدة):'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _quickChip('مغلق صغير 50×12', () => _applyPreset(0)),
                  _quickChip('مغلق قياسي 100×12', () => _applyPreset(1)),
                  _quickChip('مغلق كبير 100×15', () => _applyPreset(2)),
                  _quickChip('مفتوح 60×12', () => _applyPreset(3)),
                ],
              ),
              const SizedBox(height: 12),
            ],
            _inp(_nameCtrl, 'اسم العنبر', Icons.home_rounded, hint: 'مثال: عنبر 1'),
            _lbl('نوع العنبر:'),
            Row(children: [
              _choice('مغلق', Icons.door_sliding_rounded, _barnType == BarnType.closed,
                  () => setState(() => _barnType = BarnType.closed)),
              const SizedBox(width: 10),
              _choice('مفتوح', Icons.door_back_door_rounded, _barnType == BarnType.open,
                  () => setState(() => _barnType = BarnType.open)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _lbl('نوع التربية:')),
              const UnitInfoButton(info: UnitInfoData.farmingType),
            ]),
            Row(children: [
              _choice('أرضي', Icons.grass_rounded, _farmingType == FarmingType.floor,
                  () => setState(() => _farmingType = FarmingType.floor)),
              const SizedBox(width: 10),
              _choice('بطاريات', Icons.view_column_rounded, _farmingType == FarmingType.battery,
                  () => setState(() => _farmingType = FarmingType.battery)),
            ]),
            const SizedBox(height: 12),
            _lbl('مادة السقف (معامل العزل U):'),
            DropdownButtonFormField<RoofMaterial>(
              initialValue: _roofMaterial,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: RoofMaterial.values.map((m) {
                final spec = BarnMaterials.roofSpec(m, _insulationLevel);
                return DropdownMenuItem(
                  value: m,
                  child: Text('${spec.labelAr} (U=${spec.uValue})', style: const TextStyle(fontSize: 12)),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _roofMaterial = v);
              },
            ),
            const SizedBox(height: 10),
            _lbl('مادة الجدران (معامل العزل U):'),
            DropdownButtonFormField<WallMaterial>(
              initialValue: _wallMaterial,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: WallMaterial.values.map((m) {
                final spec = BarnMaterials.wallSpec(m, _insulationLevel);
                return DropdownMenuItem(
                  value: m,
                  child: Text('${spec.labelAr} (U=${spec.uValue})', style: const TextStyle(fontSize: 12)),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _wallMaterial = v);
              },
            ),
          ],
        ),
      ),

      // 2: الأبعاد والشبابيك
      Step(
        title: const Text('الأبعاد والشبابيك', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${_barnL.toStringAsFixed(0)}×${_barnW.toStringAsFixed(0)}م • $winCount شباك'),
        isActive: _step >= 1,
        state: _step > 1 ? StepState.complete : StepState.indexed,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: _inp(_lengthCtrl, 'الطول', Icons.straighten_rounded, unit: 'م')),
              const SizedBox(width: 8),
              Expanded(child: _inp(_widthCtrl, 'العرض', Icons.straighten_rounded, unit: 'م')),
              const SizedBox(width: 8),
              Expanded(child: _inp(_heightCtrl, 'الارتفاع', Icons.height_rounded, unit: 'م')),
            ]),
            _badge('المساحة: ${floorArea.toStringAsFixed(0)} م²  •  الحجم: ${volume.toStringAsFixed(0)} م³', _teal),
            const Divider(height: 20),
            _stepperRow('عدد الشبابيك', winCount, (v) => setState(() => _winCountCtrl.text = v.clamp(0, 120).toString())),
            const SizedBox(height: 8),
            _lbl('مقاس الشباك السريع:'),
            Wrap(
              spacing: 6,
              children: [
                _quickChip('60×30 سم', () => setState(() { _winWidthCtrl.text = '0.6'; _winHeightCtrl.text = '0.3'; })),
                _quickChip('80×40 سم', () => setState(() { _winWidthCtrl.text = '0.8'; _winHeightCtrl.text = '0.4'; })),
                _quickChip('100×50 سم', () => setState(() { _winWidthCtrl.text = '1.0'; _winHeightCtrl.text = '0.5'; })),
              ],
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _inp(_winWidthCtrl, 'عرض الشباك', Icons.straighten_rounded, unit: 'م')),
              const SizedBox(width: 8),
              Expanded(child: _inp(_winHeightCtrl, 'ارتفاع الشباك', Icons.height_rounded, unit: 'م')),
            ]),
            _inp(_winSillCtrl, 'ارتفاع جلسة الشباك عن الأرض', Icons.vertical_align_bottom_rounded, unit: 'م'),
            _lbl('توزيع الشبابيك:'),
            Row(children: [
              _choice('متساوي', Icons.swap_horiz_rounded, _winDist == WindowDistribution.equal,
                  () => setState(() => _winDist = WindowDistribution.equal)),
              const SizedBox(width: 6),
              _choice('يمين فقط', Icons.align_horizontal_right_rounded, _winDist == WindowDistribution.rightOnly,
                  () => setState(() => _winDist = WindowDistribution.rightOnly)),
              const SizedBox(width: 6),
              _choice('شمال فقط', Icons.align_horizontal_left_rounded, _winDist == WindowDistribution.leftOnly,
                  () => setState(() => _winDist = WindowDistribution.leftOnly)),
            ]),
            const SizedBox(height: 8),
            _badge('إجمالي مساحة الشبابيك: ${totalWinArea.toStringAsFixed(2)} م²', Colors.blueGrey),
          ],
        ),
      ),

      // 3: الشفاطات والتبريد والتقليب
      Step(
        title: const Text('الشفاطات والتبريد والتقليب', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${_exhCountCtrl.text} شفاط • ${_hasCoolingPad ? "خلايا تبريد" : "بدون تبريد"}'),
        isActive: _step >= 2,
        state: _step > 2 ? StepState.complete : StepState.indexed,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stepperRow('عدد الشفاطات', int.tryParse(_exhCountCtrl.text) ?? 0, (v) {
              setState(() {
                _exhCountCtrl.text = v.clamp(0, 30).toString();
                if (_hasVariableCap) {
                  while (_exhCapCtrls.length < v) {
                    _exhCapCtrls.add(TextEditingController(text: _exhCapCtrl.text));
                  }
                }
              });
            }),
            const SizedBox(height: 8),
            _lbl('قياسات الشفاط القياسية:'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _quickChip('140 سم (44,000)', () => setState(() => _exhCapCtrl.text = '44000')),
                _quickChip('122 سم (36,000)', () => setState(() => _exhCapCtrl.text = '36000')),
                _quickChip('100 سم (24,000)', () => setState(() => _exhCapCtrl.text = '24000')),
                _quickChip('80 سم (15,000)', () => setState(() => _exhCapCtrl.text = '15000')),
              ],
            ),
            const SizedBox(height: 8),
            _lbl('موقع الشفاطات:'),
            Row(children: [
              _choice('نهاية العنبر', Icons.arrow_forward_rounded, _fanPlacement == FanPlacement.endWall,
                  () => setState(() => _fanPlacement = FanPlacement.endWall)),
              const SizedBox(width: 6),
              _choice('الجوانب', Icons.swap_horiz_rounded, _fanPlacement == FanPlacement.sideWalls,
                  () => setState(() => _fanPlacement = FanPlacement.sideWalls)),
              const SizedBox(width: 6),
              _choice('مختلط', Icons.grid_view_rounded, _fanPlacement == FanPlacement.endAndSide,
                  () => setState(() => _fanPlacement = FanPlacement.endAndSide)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _inp(_exhCapCtrl, 'قدرة الشفاط', Icons.speed_rounded, unit: 'م³/س')),
              const SizedBox(width: 8),
              Expanded(child: _inp(_exhEffCtrl, 'الكفاءة', Icons.percent_rounded, unit: '%')),
            ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('قدرات مختلفة لكل شفاط؟', style: TextStyle(fontSize: 13)),
              value: _hasVariableCap,
              activeThumbColor: _teal,
              onChanged: (v) => setState(() {
                _hasVariableCap = v;
                final cnt = int.tryParse(_exhCountCtrl.text) ?? 0;
                while (_exhCapCtrls.length < cnt) {
                  _exhCapCtrls.add(TextEditingController(text: _exhCapCtrl.text));
                }
              }),
            ),
            if (_hasVariableCap)
              ...List.generate((int.tryParse(_exhCountCtrl.text) ?? 0).clamp(0, 20), (i) {
                return _inp(_exhCapCtrls[i], 'شفاط ${i + 1}', Icons.air_rounded, unit: 'م³/س');
              }),
            const Divider(height: 20),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('يوجد خلايا تبريد', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              value: _hasCoolingPad,
              activeThumbColor: _teal,
              onChanged: (v) => setState(() => _hasCoolingPad = v),
            ),
            if (_hasCoolingPad) ...[
              Row(children: [
                _choice('الجنبين', Icons.swap_horiz, _cpPlacement == CoolingPadPlacement.bothSides,
                    () => setState(() => _cpPlacement = CoolingPadPlacement.bothSides)),
                const SizedBox(width: 4),
                _choice('الواجهة', Icons.vertical_align_top, _cpPlacement == CoolingPadPlacement.front,
                    () => setState(() => _cpPlacement = CoolingPadPlacement.front)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _inp(_cpLengthCtrl, 'الطول الكلي', Icons.straighten_rounded, unit: 'م')),
                const SizedBox(width: 8),
                Expanded(child: _inp(_cpHeightCtrl, 'الارتفاع', Icons.height_rounded, unit: 'م')),
                const SizedBox(width: 8),
                Expanded(child: _inp(_cpThicknessCtrl, 'السُمك', Icons.layers_rounded, unit: 'سم')),
              ]),
            ],
            const Divider(height: 20),
            _stepperRow('مراوح التقليب', int.tryParse(_circCountCtrl.text) ?? 0, (v) {
              setState(() {
                _circCountCtrl.text = v.clamp(0, 20).toString();
                _syncMeters(_circFanPosMeters, v);
              });
            }),
            if (_circFanPosMeters.isNotEmpty) ...[
              _inp(_circCapCtrl, 'قدرة مروحة التقليب', Icons.wind_power_rounded, unit: 'م³/س'),
              ..._meterSliders('مروحة تقليب', _circFanPosMeters),
            ],
          ],
        ),
      ),

      // 4: التدفئة والحساسات
      Step(
        title: const Text('التدفئة والحساسات', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$heaterCount هيتر • ${_tempSensorPosMeters.length} حساس حرارة'),
        isActive: _step >= 3,
        state: StepState.indexed,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stepperRow('عدد الهيترات', heaterCount, (v) {
              setState(() {
                _heaterCountCtrl.text = v.clamp(0, 20).toString();
                _syncMeters(_heaterPosMeters, v);
              });
            }),
            const SizedBox(height: 8),
            _lbl('نوع الهيتر:'),
            Row(children: [
              _choice('غاز مباشر', Icons.local_fire_department_rounded, _heaterType == HeaterType.directGas,
                  () => setState(() => _heaterType = HeaterType.directGas)),
              const SizedBox(width: 6),
              _choice('غير مباشر', Icons.heat_pump_rounded, _heaterType == HeaterType.indirect,
                  () => setState(() => _heaterType = HeaterType.indirect)),
              const SizedBox(width: 6),
              _choice('كهرباء', Icons.electric_bolt_rounded, _heaterType == HeaterType.electric,
                  () => setState(() => _heaterType = HeaterType.electric)),
            ]),
            const SizedBox(height: 8),
            _lbl('قدرة الهيتر السريعة (BTU/ساعة):'),
            Wrap(
              spacing: 6,
              children: [
                _quickChip('50,000 BTU', () => setState(() => _heaterCapCtrl.text = '50000')),
                _quickChip('100,000 BTU', () => setState(() => _heaterCapCtrl.text = '100000')),
                _quickChip('150,000 BTU', () => setState(() => _heaterCapCtrl.text = '150000')),
              ],
            ),
            const SizedBox(height: 8),
            _inp(_heaterCapCtrl, 'قدرة الهيتر الواحد', Icons.bolt_rounded, unit: 'BTU'),
            if (heatWPerM2 < 60.0)
              _badge(
                '⚠️ قدرة التدفئة (${heatWPerM2.toStringAsFixed(0)} وات/م²) أقل من الموصى به لشتاء مصر (60–80 وات/م²)',
                Colors.orange,
              ),
            if (_heaterPosMeters.isNotEmpty) ..._meterSliders('موقع هيتر', _heaterPosMeters),
            const Divider(height: 20),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('حساسات الحرارة', style: TextStyle(fontWeight: FontWeight.w600)),
              value: _hasTempSensor,
              activeThumbColor: _teal,
              onChanged: (v) => setState(() => _hasTempSensor = v),
            ),
            if (_hasTempSensor) ...[
              _stepperRow('عدد حساسات الحرارة', int.tryParse(_tempSensorCountCtrl.text) ?? 0, (v) {
                setState(() {
                  _tempSensorCountCtrl.text = v.clamp(0, 12).toString();
                  _syncMeters(_tempSensorPosMeters, v);
                });
              }),
              ..._meterSliders('حساس حرارة', _tempSensorPosMeters),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('حساسات الرطوبة', style: TextStyle(fontWeight: FontWeight.w600)),
              value: _hasHumiditySensor,
              activeThumbColor: _teal,
              onChanged: (v) => setState(() => _hasHumiditySensor = v),
            ),
            if (_hasHumiditySensor) ...[
              _stepperRow('عدد حساسات الرطوبة', int.tryParse(_humSensorCountCtrl.text) ?? 0, (v) {
                setState(() {
                  _humSensorCountCtrl.text = v.clamp(0, 8).toString();
                  _syncMeters(_humSensorPosMeters, v);
                });
              }),
              ..._meterSliders('حساس رطوبة', _humSensorPosMeters),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('حساس ضغط الهواء', style: TextStyle(fontWeight: FontWeight.w600)),
              value: _hasPressureSensor,
              activeThumbColor: _teal,
              onChanged: (v) => setState(() {
                _hasPressureSensor = v;
                if (v && _pressureSensorPosMeters.isEmpty) {
                  _pressureSensorCountCtrl.text = '1';
                  _syncMeters(_pressureSensorPosMeters, 1);
                }
              }),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('حساس سرعة الهواء', style: TextStyle(fontWeight: FontWeight.w600)),
              value: _hasAirSpeedSensor,
              activeThumbColor: _teal,
              onChanged: (v) => setState(() {
                _hasAirSpeedSensor = v;
                if (v && _airSpeedSensorPosMeters.isEmpty) {
                  _airSpeedSensorCountCtrl.text = '1';
                  _syncMeters(_airSpeedSensorPosMeters, 1);
                }
              }),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _meterSliders(String prefix, List<double> list) {
    final maxL = math.max(5.0, _barnL);
    return List.generate(list.length, (i) {
      final val = list[i].clamp(1.0, maxL - 0.5);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$prefix ${i + 1}: ${val.toStringAsFixed(0)} م من الباب',
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF455A64))),
          Slider(
            value: val,
            min: 1.0,
            max: math.max(2.0, maxL - 0.5),
            activeColor: _teal,
            onChanged: (v) => setState(() => list[i] = v),
          ),
        ],
      );
    });
  }

  Widget _stepperRow(String label, int val, ValueChanged<int> onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
        IconButton.outlined(
          onPressed: () => onChanged(math.max(0, val - 1)),
          icon: const Icon(Icons.remove, size: 16),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text('$val', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _teal)),
        ),
        IconButton.outlined(
          onPressed: () => onChanged(val + 1),
          icon: const Icon(Icons.add, size: 16),
        ),
      ],
    );
  }

  Widget _quickChip(String label, VoidCallback onTap) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11, color: _teal, fontWeight: FontWeight.w600)),
      backgroundColor: _teal.withValues(alpha: 0.08),
      side: BorderSide(color: _teal.withValues(alpha: 0.3)),
      onPressed: onTap,
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w600)),
    );
  }

  Widget _inp(TextEditingController c, String l, IconData ic, {String? unit, String? hint}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l,
            hintText: hint,
            prefixIcon: Icon(ic, size: 18, color: _teal),
            suffixText: unit,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            labelStyle: const TextStyle(fontSize: 12),
          ),
          style: const TextStyle(fontSize: 14),
        ),
      );

  Widget _choice(String l, IconData ic, bool sel, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: sel ? _teal.withValues(alpha: 0.1) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: sel ? _teal : const Color(0xFFE0E0E0), width: sel ? 2 : 1),
            ),
            child: Column(
              children: [
                Icon(ic, color: sel ? _teal : const Color(0xFF95A5A6), size: 22),
                const SizedBox(height: 4),
                Text(l,
                    style: TextStyle(
                        fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                        color: sel ? _teal : const Color(0xFF7F8C8D),
                        fontSize: 12)),
              ],
            ),
          ),
        ),
      );

  Widget _lbl(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF2C3E50))),
      );
}
