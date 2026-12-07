import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/ventilation_controller.dart';
import '../ventilation_studio/studio_controller.dart';
import '../ventilation_studio/widgets/studio_page.dart';
import 'comprehensive_analysis_page.dart';

class DayOptionsPage extends StatefulWidget {
  final int day;
  final double currentTemp;
  final double? maxTemp;
  final double? minTemp;
  final double currentHumidity;

  const DayOptionsPage({
    super.key,
    required this.day,
    required this.currentTemp,
    this.maxTemp,
    this.minTemp,
    required this.currentHumidity,
  });

  @override
  State<DayOptionsPage> createState() => _DayOptionsPageState();
}

class _DayOptionsPageState extends State<DayOptionsPage> with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  int _selectedBarnIndex = 0;

  static const _bgStart = Color(0xFF0F172A);
  static const _bgEnd = Color(0xFF1E293B);
  static const _card = Color(0xFF1E293B);
  static const _teal = Color(0xFF38BDF8);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.read<VentilationController>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('خيارات يوم ${widget.day}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgStart, _bgEnd],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            children: [
              const Text(
                'ماذا تريد أن تفعل؟',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              
              if (ctrl.activeBarns.length > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(ctrl.activeBarns.length, (i) {
                        final isSelected = _selectedBarnIndex == i;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: ChoiceChip(
                            label: Text(ctrl.activeBarns[i].name),
                            selected: isSelected,
                            onSelected: (val) {
                              if (val) setState(() => _selectedBarnIndex = i);
                            },
                            selectedColor: _teal.withOpacity(0.3),
                            backgroundColor: _card,
                            labelStyle: TextStyle(color: isSelected ? _teal : Colors.white70),
                            side: BorderSide(color: isSelected ? _teal : Colors.transparent),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              
              _buildOptionCard(
                index: 0,
                title: 'محاكاة التهوية',
                desc: 'عرض تدفق الهواء والحرارة داخل العنبر بشكل مرئي (3D/2D).',
                icon: Icons.animation_rounded,
                color: Colors.blueAccent,
                onTap: () {
                  if (_selectedBarnIndex >= ctrl.activeBarns.length) _selectedBarnIndex = 0;
                  final barn = ctrl.activeBarns.isNotEmpty ? ctrl.activeBarns[_selectedBarnIndex] : null;
                  if (barn == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('العنبر غير متوفر حالياً')),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider<VentilationController>.value(
                        value: ctrl,
                        child: VentilationStudioPage(
                          barn: barn,
                          cycle: ctrl.activeCycle,
                          day: widget.day,
                          barnIndex: _selectedBarnIndex,
                          initialDayData: ctrl.getDayData(widget.day),
                          parentController: ctrl,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              
              _buildOptionCard(
                index: 1,
                title: 'انتشار الكتاكيت',
                desc: 'تحليل سلوك القطيع وتوزيعهم داخل العنبر بناءً على الظروف الحالية.',
                icon: Icons.pets_rounded,
                color: Colors.orangeAccent,
                onTap: () {
                  if (_selectedBarnIndex >= ctrl.activeBarns.length) _selectedBarnIndex = 0;
                  final barn = ctrl.activeBarns.isNotEmpty ? ctrl.activeBarns[_selectedBarnIndex] : null;
                  if (barn == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('العنبر غير متوفر حالياً')),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider<VentilationController>.value(
                        value: ctrl,
                        child: VentilationStudioPage(
                          barn: barn,
                          cycle: ctrl.activeCycle,
                          day: widget.day,
                          barnIndex: _selectedBarnIndex,
                          initialDayData: ctrl.getDayData(widget.day),
                          parentController: ctrl,
                          initialLayer: StudioLayer.effective,
                          initialShowBirds: true,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              
              _buildOptionCard(
                index: 2,
                title: 'تحليل شامل للتهوية',
                desc: 'تقرير مفصل يشمل الحرارة الفعالة، تغيير الهواء، والتوصيات.',
                icon: Icons.analytics_rounded,
                color: Colors.greenAccent,
                onTap: () async {
                  // حفظ البيانات المؤقتة لليوم وعرض التحليل
                  await ctrl.saveDayData(
                    day: widget.day,
                    maxTemp: widget.currentTemp, // تم استخدام الحرارة الحالية كعظمى وصغرى مؤقتاً لغرض التحليل
                    minTemp: widget.currentTemp,
                    humidity: widget.currentHumidity,
                  );
                  if (!context.mounted) return;
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(
                    value: ctrl,
                    child: ComprehensiveAnalysisPage(
                      day: widget.day,
                      currentTemp: widget.currentTemp,
                      currentHumidity: widget.currentHumidity,
                    ),
                  )));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required int index,
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final animation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: Interval(index * 0.2, 1.0, curve: Curves.easeOutBack),
      ),
    );

    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: Interval(index * 0.2, 1.0, curve: Curves.easeIn),
      ),
    );

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) {
        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(
            position: animation,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 36),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            desc,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white30, size: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
