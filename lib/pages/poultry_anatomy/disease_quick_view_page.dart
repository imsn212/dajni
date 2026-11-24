import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models/symptom_entry_model.dart';
import 'models/disease_model.dart' hide QuickViewModel;
import 'controllers/disease_details_controller.dart';
import 'disease_full_details_page.dart';

/// صفحة العرض السريع - Card Deck بخلفية متحركة حسب لون البطاقة
class DiseaseQuickViewPage extends StatefulWidget {
  final SymptomEntryModel symptom;
  const DiseaseQuickViewPage({super.key, required this.symptom});

  @override
  State<DiseaseQuickViewPage> createState() => _DiseaseQuickViewPageState();
}

class _DiseaseQuickViewPageState extends State<DiseaseQuickViewPage> {
  late final DiseaseDetailsController _detailsController;
  final CardSwiperController _swiperController = CardSwiperController();

  // لون الخلفية الحالي - يتغير مع كل بطاقة
  Color _currentAccent = const Color(0xFFEF4444);

  // قائمة ألوان البطاقات مرتبة
  List<Color> _accentColors = [];

  // مؤشر البطاقة الحالية
  int _currentIndex = 0;

  SymptomEntryModel get symptom => widget.symptom;

  @override
  void initState() {
    super.initState();
    _detailsController = DiseaseDetailsController();
    final diseaseId = symptom.diseaseId;
    if (diseaseId != null && diseaseId.isNotEmpty) {
      _detailsController.loadDetails(diseaseId);
    }
  }

  @override
  void dispose() {
    _detailsController.dispose();
    _swiperController.dispose();
    super.dispose();
  }

  Color _getSeverityColor(String severity) {
    final s = severity.toLowerCase();
    if (s.contains('حرج') || s.contains('خطير') || s.contains('شديد')) {
      return const Color(0xFFEF4444);
    } else if (s.contains('متوسط')) {
      return const Color(0xFFF59E0B);
    }
    return const Color(0xFF10B981);
  }

  void _openAdditionalInfo() {
    if (_detailsController.isLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('جاري تحميل التفاصيل...')),
      );
      return;
    }
    if (_detailsController.fullDisease != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DiseaseFullDetailsPage(disease: _detailsController.fullDisease!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_detailsController.errorMessage ?? 'فشل تحميل التفاصيل'),
        backgroundColor: Colors.red,
      ));
    }
  }
  void _showMedicationsBottomSheet(BuildContext context, List<MedicationModel> medications) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E), // خلفية داكنة متناسقة
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    children: [
                      Icon(LucideIcons.pill, color: Color(0xFF34D399)),
                      SizedBox(width: 12),
                      Text(
                        'برنامج العلاج والأدوية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white12),
                Expanded(
                  child: medications.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد أدوية مسجلة لهذا المرض حالياً',
                            style: TextStyle(color: Colors.white54, fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(20),
                          itemCount: medications.length,
                          itemBuilder: (context, index) {
                            final med = medications[index];
                            return Theme(
                              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: const Color(0xFF34D399).withOpacity(0.2)),
                                ),
                                child: ExpansionTile(
                                  title: Text(
                                    med.name,
                                    style: const TextStyle(
                                      color: Color(0xFF34D399),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  iconColor: const Color(0xFF34D399),
                                  collapsedIconColor: Colors.white54,
                                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                                  expandedAlignment: Alignment.centerRight,
                                  children: [
                                    if (med.activeIngredient.isNotEmpty) ...[
                                      Text('المادة الفعالة: ${med.activeIngredient}', style: const TextStyle(color: Colors.white70)),
                                      const SizedBox(height: 8),
                                    ],
                                    if (med.dosage.isNotEmpty) ...[
                                      Text('الجرعة: ${med.dosage}', style: const TextStyle(color: Colors.white70)),
                                      const SizedBox(height: 8),
                                    ],
                                    if (med.duration.isNotEmpty) ...[
                                      Text('المدة: ${med.duration}', style: const TextStyle(color: Colors.white70)),
                                      const SizedBox(height: 8),
                                    ],
                                    if (med.route.isNotEmpty) ...[
                                      Text('طريقة الإعطاء: ${med.route}', style: const TextStyle(color: Colors.white70)),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // بناء البطاقات مع قائمة الألوان المتوازية
  ({List<Widget> cards, List<Color> colors}) _buildDeck() {
    final quickView = symptom.quickView;
    final severity = quickView?.severity ?? symptom.severity ?? 'غير محدد';
    final severityColor = _getSeverityColor(severity);

    final cards = <Widget>[];
    final colors = <Color>[];

    // 1. أبرز الأعراض
    colors.add(const Color(0xFFEF4444));
    cards.add(_InfoCard(
      title: 'أبرز الأعراض',
      icon: LucideIcons.thermometer,
      iconColor: const Color(0xFFEF4444),
      cardColor: const Color(0xFF2E2E48), // لون بنفسجي/رمادي داكن بديل للأسود
      accentColor: const Color(0xFFEF4444),
      child: _SymptomsContent(quickView: quickView),
    ));

    // 2. خصائص المرض
    colors.add(const Color(0xFF60A5FA));
    cards.add(_InfoCard(
      title: 'خصائص المرض',
      icon: LucideIcons.activity,
      iconColor: const Color(0xFF60A5FA),
      cardColor: const Color(0xFF1E2D4A), // أزرق داكن بديل للأسود
      accentColor: const Color(0xFF60A5FA),
      child: _CharacteristicsContent(
        quickView: quickView,
        severity: severity,
        severityColor: severityColor,
      ),
    ));

    // 3. الإجراءات
    if (quickView?.keyAction != null && quickView!.keyAction.isNotEmpty) {
      colors.add(const Color(0xFFFBBF24));
      cards.add(_InfoCard(
        title: 'الإجراءات المطلوبة',
        icon: LucideIcons.shieldAlert,
        iconColor: const Color(0xFFFBBF24),
        cardColor: const Color(0xFF332511), // بني/برتقالي داكن بديل للأسود
        accentColor: const Color(0xFFFBBF24),
        child: _TextContent(text: quickView.keyAction),
      ));
    }

    // 4. ملخص العلاج
    if (quickView?.quickTreatment != null && quickView!.quickTreatment!.isNotEmpty) {
      colors.add(const Color(0xFF34D399));
      cards.add(_InfoCard(
        title: 'ملخص العلاج',
        icon: LucideIcons.pill,
        iconColor: const Color(0xFF34D399),
        cardColor: const Color(0xFF13352A), // أخضر داكن بديل للأسود
        accentColor: const Color(0xFF34D399),
        child: _TreatmentContent(
          text: quickView.quickTreatment!,
          onViewProgram: () {
            if (_detailsController.fullDisease != null) {
              _showMedicationsBottomSheet(context, _detailsController.fullDisease!.medications);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('البيانات قيد التحميل، يرجى الانتظار قليلاً')),
              );
            }
          },
        ),
      ));
    }

    // 5. صور المرض
    final images = symptom.images;
    for (int i = 0; i < images.length && i < 5; i++) {
      colors.add(const Color(0xFF94A3B8));
      cards.add(_ImageCard(
        imagePath: images[i].path,
        imageNumber: i + 1,
        totalImages: images.length > 5 ? 5 : images.length,
      ));
    }

    // آخر بطاقة: معلومات إضافية
    colors.add(const Color(0xFFD946EF));
    cards.add(_AdditionalInfoCard(onTap: _openAdditionalInfo));

    return (cards: cards, colors: colors);
  }

  @override
  Widget build(BuildContext context) {
    final deck = _buildDeck();
    final cards = deck.cards;
    _accentColors = deck.colors;

    // لون الخلفية = لون البطاقة الحالية بأوباسيتي منخفض جداً ممزوج مع أسود
    final bgTop = Color.alphaBlend(_currentAccent.withOpacity(0.22), Colors.black);
    const bgBottom = Color(0xFF080808);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [bgTop, bgBottom, Colors.black],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // شريط العنوان
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70, size: 26),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        symptom.displayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${cards.length} بطاقات',
                      style: const TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  ],
                ),
              ),

              // منطقة البطاقات
              Expanded(
                child: CardSwiper(
                  controller: _swiperController,
                  cardsCount: cards.length,
                  // عدد البطاقات المرئية في الخلف - 3 يجعل حواف 2 بطاقات ظاهرة
                  numberOfCardsDisplayed: 3,
                  // offset كبير بما يكفي لإظهار حواف البطاقات الخلفية بوضوح
                  backCardOffset: const Offset(0, 36),
                  // scale أصغر = مساحة أكبر بين البطاقات = حواف أوضح
                  scale: 0.86,
                  maxAngle: 20,
                  isLoop: false,
                  allowedSwipeDirection: AllowedSwipeDirection.symmetric(
                    horizontal: true,
                    vertical: false,
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  // تحديث لون الخلفية عند كل swipe
                  onSwipe: (previousIndex, currentIndex, direction) {
                    if (currentIndex != null) {
                      setState(() {
                        _currentIndex = currentIndex;
                        if (currentIndex < _accentColors.length) {
                          _currentAccent = _accentColors[currentIndex];
                        }
                      });
                    }
                    return true;
                  },
                  // تحديث لون الخلفية عند التراجع (Undo)
                  onUndo: (previousIndex, currentIndex, direction) {
                    setState(() {
                      _currentIndex = currentIndex;
                      if (currentIndex < _accentColors.length) {
                        _currentAccent = _accentColors[currentIndex];
                      }
                    });
                    return true;
                  },
                  cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
                    return cards[index];
                  },
                ),
              ),

              // أزرار التنقل (السابق والتالي) مع مؤشر البطاقات في المنتصف
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _NavButton(
                      icon: Icons.arrow_back_ios_new,
                      label: 'السابق',
                      enabled: _currentIndex > 0,
                      onTap: () {
                        _swiperController.undo();
                      },
                    ),
                    Text(
                      'البطاقة ${_currentIndex + 1} من ${cards.length}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _NavButton(
                      icon: Icons.arrow_forward_ios,
                      label: 'التالي',
                      enabled: _currentIndex < cards.length - 1,
                      onTap: () {
                        _swiperController.swipe(CardSwiperDirection.left);
                      },
                      isForward: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── بطاقة المعلومات ───

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color cardColor;
  final Color accentColor;
  final Widget child;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.cardColor,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.12),
            blurRadius: 32,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رأس البطاقة
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: accentColor.withOpacity(0.15), height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── بطاقة الصورة ───

class _ImageCard extends StatelessWidget {
  final String imagePath;
  final int imageNumber;
  final int totalImages;

  const _ImageCard({
    required this.imagePath,
    required this.imageNumber,
    required this.totalImages,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF20293A), // لون رمادي أزرق مميز بدلاً من الأسود
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.image_outlined, color: Colors.white60, size: 22),
                ),
                const SizedBox(width: 14),
                Text(
                  'صورة $imageNumber من $totalImages',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          backgroundColor: Colors.black,
                          appBar: AppBar(
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            iconTheme: const IconThemeData(color: Colors.white),
                          ),
                          body: InteractiveViewer(
                            minScale: 1.0,
                            maxScale: 4.0,
                            child: Hero(
                              tag: imagePath,
                              child: Center(
                                child: Image.asset(imagePath, fit: BoxFit.contain),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: Hero(
                    tag: imagePath,
                    child: Image.asset(
                      imagePath,
                      // صورة بحجمها الطبيعي - contain بدون zoom
                      fit: BoxFit.contain,
                      width: double.infinity,
                      errorBuilder: (context, error, _) => const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.broken_image_outlined, color: Colors.white30, size: 60),
                            SizedBox(height: 12),
                            Text('الصورة غير متاحة', style: TextStyle(color: Colors.white30)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── بطاقة المعلومات الإضافية ───

class _AdditionalInfoCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AdditionalInfoCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2E1B4E), // لون بنفسجي غني بدلاً من الأسود
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD946EF).withOpacity(0.35), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD946EF).withOpacity(0.08),
            blurRadius: 32,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFD946EF).withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD946EF).withOpacity(0.35), width: 1),
                ),
                child: const Icon(LucideIcons.bookOpen, color: Color(0xFFD946EF), size: 52),
              ),
              const SizedBox(height: 28),
              const Text(
                'هذه آخر بطاقة',
                style: TextStyle(color: Colors.white54, fontSize: 15),
              ),
              const SizedBox(height: 10),
              const Text(
                'للمزيد من التفاصيل الطبية\nوالمعلومات الكاملة عن المرض',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 18, height: 1.5),
              ),
              const SizedBox(height: 36),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD946EF),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD946EF).withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Text(
                    'معلومات إضافية عن المرض',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── محتويات ───

class _SymptomsContent extends StatelessWidget {
  final QuickViewModel? quickView;
  const _SymptomsContent({required this.quickView});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quickView?.shortDescription != null && quickView!.shortDescription.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.2)),
              ),
              child: Text(
                quickView!.shortDescription,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.65,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          if (quickView?.mainSymptoms != null && quickView!.mainSymptoms.isNotEmpty)
            ...quickView!.mainSymptoms.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 7),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s,
                      style: const TextStyle(color: Colors.white, fontSize: 17, height: 1.5),
                    ),
                  ),
                ],
              ),
            )),
        ],
      ),
    );
  }
}

class _CharacteristicsContent extends StatelessWidget {
  final QuickViewModel? quickView;
  final String severity;
  final Color severityColor;

  const _CharacteristicsContent({
    required this.quickView,
    required this.severity,
    required this.severityColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _InfoTile(
          icon: Icons.warning_amber_rounded,
          color: severityColor,
          label: 'مستوى الخطورة',
          value: severity,
        ),
        const SizedBox(height: 16),
        _InfoTile(
          icon: Icons.coronavirus_outlined,
          color: const Color(0xFFFBBF24),
          label: 'معدي؟',
          value: (quickView?.contagious == true)
              ? 'نعم، سريع العدوى'
              : 'غير معدي / ضعيف العدوى',
        ),
        const SizedBox(height: 16),
        _InfoTile(
          icon: Icons.access_time_rounded,
          color: const Color(0xFF34D399),
          label: 'فترة الحضانة',
          value: quickView?.incubationPeriod ?? 'غير محدد',
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Color(0x66FFFFFF), fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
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

class _TextContent extends StatelessWidget {
  final String text;
  const _TextContent({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 19, height: 1.7),
      ),
    );
  }
}

class _TreatmentContent extends StatelessWidget {
  final String text;
  final VoidCallback onViewProgram;

  const _TreatmentContent({required this.text, required this.onViewProgram});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 19, height: 1.7),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: onViewProgram,
          icon: const Icon(LucideIcons.list, size: 20),
          label: const Text('معرفة برنامج العلاج', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF34D399).withOpacity(0.2),
            foregroundColor: const Color(0xFF34D399),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
              side: BorderSide(color: const Color(0xFF34D399).withOpacity(0.5)),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── زر التنقل المخصص ───
class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  final bool isForward;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.isForward = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.25,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: isForward
                ? [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(icon, color: Colors.white, size: 14),
                  ]
                : [
                    Icon(icon, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

