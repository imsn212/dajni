import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import '../../../../isar_database/cycles/models/cycle.dart';
import '../../../../isar_database/cycles/models/daily_house_stats.dart';
import 'package:dajn/isar_database/isar_service.dart';

class WeightCalculatorDialog extends StatefulWidget {
  final Cycle cycle;
  final Function() onSave;

  const WeightCalculatorDialog({
    super.key,
    required this.cycle,
    required this.onSave,
  });

  @override
  State<WeightCalculatorDialog> createState() => _WeightCalculatorDialogState();
}

class _WeightCalculatorDialogState extends State<WeightCalculatorDialog> {
  DateTime selectedDate = DateTime.now();
  int selectedHouseIndex = 1;
  int numberOfWeighings = 5;
  int birdsPerWeighing = 4;

  // Controllers for each weighing input
  List<TextEditingController> weightControllers = [];

  double totalWeight = 0;
  double averageWeight = 0;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    // effectiveHouseCount ensures we don't crash, but user selects house 1..N
    // Re-initializing controllers based on numberOfWeighings
    // Dispose old ones? For simplicity in this dialog scope, we can just replace list or dispose.
    for (var c in weightControllers) {
      c.dispose();
    }
    weightControllers = List.generate(
      numberOfWeighings,
      (i) => TextEditingController(),
    );
  }

  void _updateControllersCount() {
    if (weightControllers.length == numberOfWeighings) return;

    if (weightControllers.length < numberOfWeighings) {
      // Add more
      int diff = numberOfWeighings - weightControllers.length;
      for (int i = 0; i < diff; i++) {
        weightControllers.add(TextEditingController());
      }
    } else {
      // Remove excess
      int diff = weightControllers.length - numberOfWeighings;
      for (int i = 0; i < diff; i++) {
        weightControllers.last.dispose();
        weightControllers.removeLast();
      }
    }
  }

  void _calculate() {
    double sum = 0;
    for (var c in weightControllers) {
      double w = double.tryParse(c.text) ?? 0;
      sum += w;
    }

    totalWeight = sum;
    int totalBirds = numberOfWeighings * birdsPerWeighing;

    if (totalBirds > 0 && totalWeight > 0) {
      // الحساب بالجرام مباشرة (الإدخال أصبح بالجرام)
      averageWeight = totalWeight / totalBirds;
    } else {
      averageWeight = 0;
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (var c in weightControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int houseCount = widget.cycle.numberOfHouses ?? 1;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: MediaQuery.of(context).size.width * 0.95,
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'حاسبة متوسط الوزن',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date & House
                    ListTile(
                      title: Text(
                        DateFormat('yyyy-MM-dd').format(selectedDate),
                      ),
                      leading: const Icon(Icons.calendar_month),
                      contentPadding: EdgeInsets.zero,
                      onTap: () async {
                        final p = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (p != null) setState(() => selectedDate = p);
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'اختر العنبر:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Wrap(
                      spacing: 8,
                      children: List.generate(houseCount, (i) {
                        final idx = i + 1;
                        return ChoiceChip(
                          label: Text('عنبر $idx'),
                          selected: selectedHouseIndex == idx,
                          onSelected: (v) =>
                              setState(() => selectedHouseIndex = idx),
                          selectedColor: const Color(
                            0xFFF39C12,
                          ).withOpacity(0.3),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    // Controls: Count of Weighings & Birds per Weighing
                    _buildCounterRow(
                      'عدد الوزنات (الرميات):',
                      numberOfWeighings,
                      (val) {
                        if (val > 0) {
                          setState(() {
                            numberOfWeighings = val;
                            _updateControllersCount();
                            _calculate();
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildCounterRow(
                      'عدد الفراخ في كل وزنة:',
                      birdsPerWeighing,
                      (val) {
                        if (val > 0) {
                          setState(() {
                            birdsPerWeighing = val;
                            _calculate();
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 20),
                    const Text(
                      'أدخل الأوزان (جرام):', // تم التعديل إلى جرام
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    // Dynamic Inputs Grid
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(weightControllers.length, (
                        index,
                      ) {
                        return SizedBox(
                          width: 80, // Small width for grid look
                          child: TextField(
                            controller: weightControllers[index],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: '${index + 1}',
                              border: const OutlineInputBorder(),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                            ),
                            onChanged: (_) => _calculate(),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 20),

                    // Results
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          _buildResultRow(
                            'إجمالي الطيور:',
                            '${numberOfWeighings * birdsPerWeighing}',
                          ),
                          const Divider(),
                          _buildResultRow(
                            'إجمالي الوزن (كجم):',
                            (totalWeight / 1000).toStringAsFixed(2),
                          ),
                          const Divider(),
                          const Text(
                            'متوسط وزن الطائر',
                            style: TextStyle(fontSize: 14),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${averageWeight.round()} جرام',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: averageWeight <= 0 ? null : _saveData,
                      icon: const Icon(Icons.save),
                      label: const Text('حفظ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF39C12),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterRow(String label, int value, Function(int) onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          onPressed: () => onChanged(value - 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Container(
          width: 50,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '$value',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Future<void> _saveData() async {
    final db = IsarService();
    // Check existing
    // Note: widget.cycle might be Cycle object or we have cycleId?
    // Previous code used `widget.cycle.id`.
    var existingList = await db.getHouseStatsForCycle(widget.cycle.id);

    DailyHouseStats? existing;
    try {
      existing = existingList.firstWhere(
        (e) =>
            e.date.year == selectedDate.year &&
            e.date.month == selectedDate.month &&
            e.date.day == selectedDate.day &&
            e.houseNumber == selectedHouseIndex,
      );
    } catch (_) {
      existing = null;
    }

    final stats = DailyHouseStats(
      id: existing?.id ?? Isar.autoIncrement,
      houseNumber: selectedHouseIndex,
      date: selectedDate,
      feedIntake: existing?.feedIntake ?? 0.0,
      mortality: existing?.mortality ?? 0,
      mortalityType: existing?.mortalityType,
      morningMortality: existing?.morningMortality,
      eveningMortality: existing?.eveningMortality,
      feedStarter: existing?.feedStarter,
      feedGrower: existing?.feedGrower,
      feedFinisher: existing?.feedFinisher,
      feedSource: existing?.feedSource,
      medications: existing?.medications,
      temp: existing?.temp,
      minTemp: existing?.minTemp,
      maxTemp: existing?.maxTemp,
      humidity: existing?.humidity,
      waterConsumption: existing?.waterConsumption,
      fansCount: existing?.fansCount,
      timerFansCount: existing?.timerFansCount,
      fanCapacity: existing?.fanCapacity,
      timerOnSeconds: existing?.timerOnSeconds,
      timerCycleSeconds: existing?.timerCycleSeconds,
      pressure: existing?.pressure,
      notes: existing?.notes,
      averageWeight: averageWeight.roundToDouble(),
      // حفظ تفاصيل الوزنات في حقل منفصل بصيغة JSON
      weightDetails: jsonEncode({
        'numberOfWeighings': numberOfWeighings, // عدد الوزنات
        'birdsPerWeighing': birdsPerWeighing, // عدد الفراخ في كل وزنة
        'totalBirds': numberOfWeighings * birdsPerWeighing, // إجمالي عدد الطيور
        'totalWeight': totalWeight, // إجمالي الوزن (جرام)
        'averageWeight': averageWeight.roundToDouble(), // متوسط الوزن (جرام)
        'individualWeights': weightControllers
            .map((c) => double.tryParse(c.text) ?? 0.0)
            .toList(), // قائمة الأوزان الفردية
      }),
    );

    // saveDailyHouseStatsWithDate handles linking to CycleDay
    await db.saveDailyHouseStatsWithDate(stats, widget.cycle.id, selectedDate);

    widget.onSave();
    if (mounted) Navigator.pop(context);
  }
}
