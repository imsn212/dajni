import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'controllers/diagnosis_controller.dart';
import 'pre_diagnosis_page.dart';

class FlockBasicInfoPage extends StatefulWidget {
  const FlockBasicInfoPage({super.key});

  @override
  State<FlockBasicInfoPage> createState() => _FlockBasicInfoPageState();
}

class _FlockBasicInfoPageState extends State<FlockBasicInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _initialCountController = TextEditingController();
  final _ageDaysController = TextEditingController();
  final _mortalityTodayController = TextEditingController();
  final _mortalityYesterdayController = TextEditingController();
  final _mortalityBeforeYesterdayController = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _initialCountController,
      _ageDaysController,
      _mortalityTodayController,
      _mortalityYesterdayController,
      _mortalityBeforeYesterdayController,
    ]) {
      controller.addListener(_onInputChanged);
    }
  }

  @override
  void dispose() {
    _initialCountController.dispose();
    _ageDaysController.dispose();
    _mortalityTodayController.dispose();
    _mortalityYesterdayController.dispose();
    _mortalityBeforeYesterdayController.dispose();
    super.dispose();
  }

  void _onInputChanged() => setState(() {});

  int _valueOf(TextEditingController controller) {
    return int.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;
  }

  int get _initialCount => _valueOf(_initialCountController);
  int get _ageDays => _valueOf(_ageDaysController);
  int get _today => _valueOf(_mortalityTodayController);
  int get _yesterday => _valueOf(_mortalityYesterdayController);
  int get _beforeYesterday => _valueOf(_mortalityBeforeYesterdayController);
  int get _totalMortality => _today + _yesterday + _beforeYesterday;

  double get _mortalityPercent {
    if (_initialCount <= 0) return 0;
    return (_totalMortality / _initialCount) * 100;
  }

  String get _trend {
    if (_totalMortality == 0) return 'لا يوجد نفوق';
    if (_beforeYesterday < _yesterday && _yesterday < _today) return 'متزايد';
    if (_beforeYesterday > _yesterday && _yesterday > _today) return 'متناقص';
    return 'مستقر أو متذبذب';
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<DiagnosisController>();
    controller.setFlockBasicInfo(
      initialCount: _initialCount,
      ageDays: _ageDays,
      mortalityToday: _today,
      mortalityYesterday: _yesterday,
      mortalityBeforeYesterday: _beforeYesterday,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: const PreDiagnosisPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'بيانات القطيع',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF1E293B),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade200, height: 1),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _InfoHeader(theme: theme),
                    const SizedBox(height: 32),

                    Text(
                      'المعلومات الأساسية',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _NumberField(
                      controller: _initialCountController,
                      label: 'عدد الطيور في بداية الدورة',
                      hint: 'مثال: 5000',
                      icon: LucideIcons.users,
                      validator: (value) {
                        final count = int.tryParse(
                          (value ?? '').replaceAll(',', ''),
                        );
                        if (count == null || count <= 0) {
                          return 'يرجى إدخال عدد صحيح أكبر من صفر';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _NumberField(
                      controller: _ageDaysController,
                      label: 'عمر الطيور باليوم',
                      hint: 'مثال: 21',
                      icon: LucideIcons.calendarDays,
                      validator: (value) {
                        final age = int.tryParse((value ?? '').trim());
                        if (age == null || age < 1 || age > 100) {
                          return 'يرجى إدخال عمر صحيح باليوم';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    Row(
                      children: [
                        const Icon(
                          LucideIcons.activity,
                          color: Color(0xFF334155),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'سجل النفوق (آخر 3 أيام)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _NumberField(
                                  controller: _mortalityTodayController,
                                  label: 'اليوم',
                                  compact: true,
                                  highlight: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _NumberField(
                                  controller: _mortalityYesterdayController,
                                  label: 'أمس',
                                  compact: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _NumberField(
                                  controller:
                                      _mortalityBeforeYesterdayController,
                                  label: 'أول أمس',
                                  compact: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: Color(0xFFE2E8F0)),
                          const SizedBox(height: 16),
                          _MortalitySummary(
                            total: _totalMortality,
                            percent: _mortalityPercent,
                            trend: _trend,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    FilledButton.icon(
                      onPressed: _continue,
                      icon: const Icon(LucideIcons.arrowLeft),
                      label: const Text(
                        'متابعة التشخيص',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoHeader extends StatelessWidget {
  final ThemeData theme;

  const _InfoHeader({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withOpacity(0.1),
            theme.colorScheme.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.15),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              LucideIcons.info,
              color: theme.colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'لماذا هذه البيانات؟',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'تساعدنا هذه البيانات في تخصيص الأعراض وتحديد مستوى الخطورة بدقة أكبر قبل البدء في التشخيص.',
                  style: TextStyle(
                    color: const Color(0xFF334155).withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                    fontSize: 14,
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

class _NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool compact;
  final bool highlight;
  final String? Function(String?)? validator;

  const _NumberField({
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.compact = false,
    this.highlight = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compact) ...[
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Color(0xFF1E293B),
          ),
          validator:
              validator ??
              (value) {
                final number = int.tryParse((value ?? '').trim());
                if (number == null || number < 0) return 'رقم غير صحيح';
                return null;
              },
          decoration: InputDecoration(
            labelText: compact ? null : label,
            labelStyle: const TextStyle(
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.normal,
            ),
            prefixIcon: icon == null
                ? null
                : Icon(icon, color: const Color(0xFF94A3B8)),
            filled: true,
            fillColor: highlight ? const Color(0xFFEFF6FF) : Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 20,
              vertical: compact ? 16 : 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: highlight
                    ? const Color(0xFFBFDBFE)
                    : const Color(0xFFE2E8F0),
                width: highlight ? 1.5 : 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: highlight
                    ? const Color(0xFFBFDBFE)
                    : const Color(0xFFE2E8F0),
                width: highlight ? 1.5 : 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFEF4444),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MortalitySummary extends StatelessWidget {
  final int total;
  final double percent;
  final String trend;

  const _MortalitySummary({
    required this.total,
    required this.percent,
    required this.trend,
  });

  @override
  Widget build(BuildContext context) {
    final color = trend == 'متزايد'
        ? const Color(0xFFDC2626)
        : trend == 'متناقص'
        ? const Color(0xFF10B981)
        : const Color(0xFFF59E0B);

    final icon = trend == 'متزايد'
        ? LucideIcons.trendingUp
        : trend == 'متناقص'
        ? LucideIcons.trendingDown
        : LucideIcons.minus;

    final bgColor = trend == 'متزايد'
        ? const Color(0xFFFEF2F2)
        : trend == 'متناقص'
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFFFBEB);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'إجمالي النافق',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '$total طائر',
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'معدل النفوق',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${percent.toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
