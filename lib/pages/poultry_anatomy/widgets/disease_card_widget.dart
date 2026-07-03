import 'package:flutter/material.dart';
import '../models/disease_model.dart';
import 'full_screen_image_viewer.dart';

class DiseaseCardWidget extends StatefulWidget {
  final DiseaseModel disease;
  final bool autoShowDetails;

  const DiseaseCardWidget({
    super.key, 
    required this.disease,
    this.autoShowDetails = false,
  });

  @override
  State<DiseaseCardWidget> createState() => _DiseaseCardWidgetState();
  
  /// Static helper method لعرض تفاصيل المرض مباشرة بدون المرور بالبطاقة الصغيرة
  static void showDetailsDirectly(BuildContext context, DiseaseModel disease) {
    // إنشاء widget مع autoShowDetails = true
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => DiseaseCardWidget(
          disease: disease,
          autoShowDetails: true,
        ),
      ),
    );
  }
}

class _DiseaseCardWidgetState extends State<DiseaseCardWidget> {
  // Set لتتبع الأدوية المفتوحة (indices)
  final Set<int> _expandedMedications = {};
  // Set لتتبع التحصينات المفتوحة (indices)
  final Set<int> _expandedVaccinations = {};
  // Map لتتبع حالة الأعراض التشريحية (index → isExpanded)
  final Map<int, bool> _anatomicalExpandedMap = {};
  // Map لتتبع حالة المضاعفات (index → isExpanded)
  final Map<int, bool> _complicationsExpandedMap = {};

  // خريطة ترجمة تصنيفات الأمراض من الإنجليزية إلى العربية
  static const Map<String, String> sectionTranslations = {
    'respiratory': 'أمراض الجهاز التنفسي',
    'digestive': 'أمراض الجهاز الهضمي',
    'muscular': 'أمراض الجهاز العضلي',
    'nervous': 'أمراض الجهاز العصبي',
    'reproductive': 'أمراض الجهاز التناسلي',
    'urinary': 'أمراض الجهاز البولي',
    'circulatory': 'أمراض الدم',
    'nutritional': 'أمراض التغذية',
    'nutritional_metabolic': 'أمراض التغذية والتمثيل الغذائي',
    'integumentary': 'أمراض الجلد والريش',
    'skin_feathers': 'أمراض الجلد والريش',
    'skeletal': 'أمراض الجهاز الهيكلي',
    'immune': 'أمراض الجهاز المناعي',
  };

  String _getSectionInArabic(String? section) {
    if (section == null || section.isEmpty) return '';
    // تحويل إلى lowercase للتأكد من المطابقة
    final sectionLower = section.toLowerCase();
    return sectionTranslations[sectionLower] ?? section;
  }

  @override
  void initState() {
    super.initState();
    // إذا كان autoShowDetails = true، نفتح التفاصيل تلقائياً بعد بناء الwidget
    if (widget.autoShowDetails) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await showDiseaseDetails(context);
        // لما يتقفل الـ bottom sheet، نرجع الصفحة اللي وراه
        if (mounted && Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // لو autoShowDetails، نعرض صفحة فاضية بدل الكارت (الـ bottom sheet هيظهر فوقيها)
    if (widget.autoShowDetails) {
      return const Scaffold(
        backgroundColor: Colors.white,
      );
    }

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => showDiseaseDetails(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.blue.shade50.withOpacity(0.3)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Enhanced Thumbnail with shadow
                if (widget.disease.images.isNotEmpty)
                  Container(
                    width: 85,
                    height: 85,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        widget.disease.images.first.path,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                const SizedBox(width: 16),

                // Disease Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.disease.displayName.isNotEmpty ? widget.disease.displayName : widget.disease.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Classification with enhanced styling
                      if (widget.disease.section != null && widget.disease.section!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.category_outlined,
                                color: Colors.blue.shade700,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  _getSectionInArabic(widget.disease.section),
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      Text(
                        widget.disease.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                // Enhanced Arrow
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.blue.shade400,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> showDiseaseDetails(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return DefaultTabController(
                  length: 4,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                children: [
                  // Enhanced Drag Handle
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  // Header Section with gradient background
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.blue.shade50, Colors.white],
                      ),
                    ),
                     child: Column(
                      children: [
                        // Disease Icon
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blue.shade400, Colors.blue.shade700],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.3),
                                blurRadius: 14,
                                spreadRadius: 2,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.coronavirus_rounded, size: 30, color: Colors.white),
                        ),
                        const SizedBox(height: 14),

                        // الاسم العربي فقط
                        Text(
                          widget.disease.displayName.isNotEmpty
                              ? widget.disease.displayName
                              : widget.disease.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                            height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        // شارة التصنيف
                        if (widget.disease.section != null && widget.disease.section!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.category_outlined, size: 13, color: Colors.blue.shade700),
                                const SizedBox(width: 5),
                                Text(
                                  _getSectionInArabic(widget.disease.section),
                                  style: TextStyle(fontSize: 12, color: Colors.blue.shade700, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Enhanced Tab Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                    ),
                    child: TabBar(
                      isScrollable: true,
                      labelColor: Colors.blue.shade700,
                      unselectedLabelColor: Colors.grey.shade600,
                      indicatorColor: Colors.blue.shade700,
                      indicatorWeight: 3,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.normal,
                        fontSize: 15,
                      ),
                      tabs: const [
                        Tab(
                          icon: Icon(Icons.info_outline, size: 20),
                          text: 'نظرة عامة',
                        ),
                        Tab(
                          icon: Icon(Icons.sick_outlined, size: 20),
                          text: 'الأعراض',
                        ),
                        Tab(
                          icon: Icon(Icons.medical_services_outlined, size: 20),
                          text: 'العلاج',
                        ),
                        Tab(
                          icon: Icon(Icons.more_horiz, size: 20),
                          text: 'المزيد',
                        ),
                      ],
                    ),
                  ),

                  // Tab Content
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildOverviewTab(context, scrollController),
                        _buildSymptomsCausesTab(context, scrollController),
                        _buildTreatmentPreventionTab(context, scrollController),
                        _buildAdditionalInfoTab(context, scrollController),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
          },
        );
      },
    );
  }

  Widget _buildOverviewTab(
    BuildContext context,
    ScrollController scrollController,
  ) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── شريط الإحصائيات الأفقي القابل للتمرير ───
          _buildHorizontalStatsStrip(),
          const SizedBox(height: 20),

          // ─── صور المرض ───
          if (widget.disease.images.isNotEmpty) ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.orange.shade50, shape: BoxShape.circle),
                  child: Icon(Icons.photo_library, color: Colors.orange.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  'صور ${widget.disease.displayName.isNotEmpty ? widget.disease.displayName : widget.disease.name}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildImagesPreviewRow(context),
            const SizedBox(height: 24),
          ],

          // ─── تعريف المرض - تصميم جديد احترافي ───
          _buildPremiumDescriptionCard(),

          // ─── أسباب المرض ───
          if (widget.disease.causes.isNotEmpty)
            _buildEnhancedListCard(
              title: 'أسباب المرض',
              items: widget.disease.causes,
              icon: Icons.psychology_outlined,
              iconColor: Colors.deepPurple,
              backgroundColor: Colors.deepPurple.shade50,
            ),
        ],
      ),
    );
  }

  /// شريط إحصائيات أفقي قابل للتمرير - 4 بطاقات فقط
  Widget _buildHorizontalStatsStrip() {
    final stats = <Map<String, dynamic>>[];

    if (widget.disease.infectionAge != null && widget.disease.infectionAge!.isNotEmpty) {
      stats.add({'icon': Icons.child_care_outlined, 'label': 'عمر الإصابة', 'value': widget.disease.infectionAge!, 'color': Colors.blue});
    }
    if (widget.disease.severity != null && widget.disease.severity!.isNotEmpty) {
      stats.add({'icon': Icons.warning_amber_rounded, 'label': 'شدة الإصابة', 'value': widget.disease.severity!, 'color': _getSeverityColor(widget.disease.severity!)});
    }
    if (widget.disease.contagious != null) {
      stats.add({'icon': Icons.coronavirus_outlined, 'label': 'معدية', 'value': widget.disease.contagious! ? 'نعم' : 'لا', 'color': widget.disease.contagious! ? Colors.orange : Colors.green});
    }
    if (widget.disease.incubationPeriod != null && widget.disease.incubationPeriod!.isNotEmpty) {
      stats.add({'icon': Icons.schedule_outlined, 'label': 'فترة الحضانة', 'value': widget.disease.incubationPeriod!, 'color': Colors.purple});
    }

    if (stats.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
              child: Icon(Icons.analytics_outlined, color: Colors.blue.shade700, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('إحصائيات المرض', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: stats.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final stat = stats[index];
              final color = stat['color'] as Color;
              return Container(
                width: 115,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.25), width: 1.2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(stat['icon'] as IconData, color: color, size: 22),
                    const SizedBox(height: 5),
                    Text(
                      stat['value'] as String,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      stat['label'] as String,
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),

      ],
    );
  }

  Widget _buildQuickStatsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100.withOpacity(0.5)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (widget.disease.infectionAge != null && widget.disease.infectionAge!.isNotEmpty)
            _buildStatItem(
              icon: Icons.schedule,
              label: 'عمر الإصابة',
              value: widget.disease.infectionAge!,
              color: Colors.blue,
            ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    if (severity.contains('خطير') || severity.contains('شديد')) {
      return Colors.red;
    } else if (severity.contains('متوسط')) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  /// بطاقة تعريف المرض - تصميم احترافي ومريح للقراءة
  Widget _buildPremiumDescriptionCard() {
    final desc = widget.disease.description;
    if (desc.isEmpty) return const SizedBox.shrink();

    // تقسيم الوصف لجمل بناءً على علامات الترقيم للعرض المنظم
    final sentences = desc
        .split(RegExp(r'(?<=[.،؟!])\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [const Color(0xFFF3E8FF), const Color(0xFFEDE9FE)],
        ),
        border: Border.all(color: const Color(0xFFD8B4FE), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header ───
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade600, Colors.purple.shade800],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(21),
                topRight: Radius.circular(21),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'تعريف المرض',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 13, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text(
                        '${sentences.length} جملة',
                        style: const TextStyle(fontSize: 11, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // ─── المحتوى ───
          Padding(
            padding: const EdgeInsets.all(18),
            child: sentences.length <= 2
                // إذا كان النص قصير: اعرضه كاملاً مع تنسيق جيد
                ? Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.8,
                      color: Color(0xFF3B1F6A),
                      fontWeight: FontWeight.w500,
                    ),
                    textDirection: TextDirection.rtl,
                  )
                // إذا كان طويلاً: كل جملة في سطرها مع نقطة ملونة
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: sentences.asMap().entries.map((entry) {
                      final i = entry.key;
                      final sentence = entry.value.trim();
                      final colors = [
                        Colors.purple.shade400,
                        Colors.indigo.shade400,
                        Colors.blue.shade400,
                        Colors.teal.shade400,
                      ];
                      final dotColor = colors[i % colors.length];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 9, left: 10),
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(color: dotColor.withOpacity(0.4), blurRadius: 4, spreadRadius: 1),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                sentence.endsWith('.') || sentence.endsWith('،') || sentence.endsWith('؟') || sentence.endsWith('!')
                                    ? sentence
                                    : '$sentence.',
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.75,
                                  color: Color(0xFF3B1F6A),
                                  fontWeight: FontWeight.w500,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          // ─── شريط المصدر ───
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.07),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(21),
                bottomRight: Radius.circular(21),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_rounded, size: 14, color: Colors.purple.shade400),
                const SizedBox(width: 6),
                Text(
                  'معلومات طبية موثقة لأمراض الدواجن',
                  style: TextStyle(fontSize: 11, color: Colors.purple.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// عرض الصور: أول 4 صور أفقياً + زر "عرض المزيد" إذا كان هناك أكثر من 4
  Widget _buildImagesPreviewRow(BuildContext context) {
    final images = widget.disease.images;
    final previewCount = images.length > 4 ? 4 : images.length;
    final hasMore = images.length > 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: previewCount + (hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              // زر "عرض المزيد" في النهاية
              if (hasMore && index == previewCount) {
                return GestureDetector(
                  onTap: () => _openFullGallery(context),
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(left: 10),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange.shade300, width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.grid_view_rounded, size: 28, color: Colors.orange.shade700),
                        const SizedBox(height: 6),
                        Text(
                          'عرض المزيد',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          '+${images.length - 4}',
                          style: TextStyle(fontSize: 11, color: Colors.orange.shade400),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final image = images[index];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FullScreenImageViewer(
                      images: images,
                      initialIndex: index,
                    ),
                  ),
                ),
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.only(left: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          image.path,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: Colors.grey.shade200,
                            child: Icon(Icons.broken_image, color: Colors.grey.shade400),
                          ),
                        ),
                        if (image.label != null)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.65),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Text(
                                image.label!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // زر نص "عرض كل الصور (X)" إذا كان هناك أكثر من 4
        if (hasMore)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: () => _openFullGallery(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined, size: 16, color: Colors.orange.shade600),
                  const SizedBox(width: 6),
                  Text(
                    'عرض كل الصور (${images.length})',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange.shade700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// فتح معرض الصور الكامل - صفحة مستقلة بـ GridView
  void _openFullGallery(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _DiseaseImagesGalleryPage(disease: widget.disease),
      ),
    );
  }

  Widget _buildSymptomsCausesTab(
    BuildContext context,
    ScrollController scrollController,
  ) {
    return StatefulBuilder(
      builder: (context, setTabState) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // الوصف التشريحي البسيط (String)
              if (widget.disease.anatomicalDescription != null && widget.disease.anatomicalDescription!.isNotEmpty)
                _buildEnhancedInfoCard(
                  title: 'الأعراض التشريحية',
                  content: widget.disease.anatomicalDescription!,
                  icon: Icons.biotech,
                  iconColor: Colors.teal,
                  backgroundColor: Colors.teal.shade50,
                ),
              // الوصف التشريحي التفصيلي (List of organ findings) - قابل للطي
              if (widget.disease.anatomicalFindings.isNotEmpty)
                _buildCollapsibleAnatomicalCard(setTabState),
              // الأعراض الظاهرية
              if (widget.disease.symptoms.isNotEmpty)
                _buildEnhancedListCard(
                  title: 'الأعراض الظاهرية',
                  items: widget.disease.symptoms,
                  icon: Icons.sick,
                  iconColor: Colors.red,
                  backgroundColor: Colors.red.shade50,
                ),
            ],
          ),
        );
      },
    );
  }

  /// بناء بطاقة الأعراض التشريحية قابلة للطي - كل عضو يُفتح بالضغط
  Widget _buildCollapsibleAnatomicalCard(StateSetter setTabState) {
    // مسار لتتبع حالة فتح/غلق كل عضو - نستخدم Map بالـ index
    // (Map محفوظ خارج الـ build ليحافظ على الحالة)
    final expandedMap = _anatomicalExpandedMap;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header ───
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(Icons.biotech, color: Colors.teal.shade700, size: 22),
                ),
                const SizedBox(width: 12),
                const Text(
                  'الأعراض التشريحية',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    '${widget.disease.anatomicalFindings.length} عضو',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.teal.shade700),
                  ),
                ),
              ],
            ),
          ),
          // ─── قائمة الأعضاء القابلة للطي ───
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: widget.disease.anatomicalFindings.asMap().entries.map((entry) {
                final index = entry.key;
                final finding = entry.value;
                final isExpanded = expandedMap[index] ?? false;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isExpanded ? Colors.teal.shade300 : Colors.teal.shade100,
                      width: isExpanded ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(isExpanded ? 0.1 : 0.04),
                        blurRadius: isExpanded ? 10 : 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // ─── زر اسم العضو (قابل للضغط) ───
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setTabState(() => expandedMap[index] = !isExpanded),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isExpanded ? Colors.teal.shade50 : Colors.white,
                            borderRadius: isExpanded
                                ? const BorderRadius.only(
                                    topLeft: Radius.circular(13),
                                    topRight: Radius.circular(13),
                                  )
                                : BorderRadius.circular(13),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.teal.shade100,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.biotech_outlined, size: 14, color: Colors.teal.shade700),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  finding.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal.shade800,
                                  ),
                                ),
                              ),
                              AnimatedRotation(
                                turns: isExpanded ? 0.25 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: Colors.teal.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // ─── تفاصيل العضو (تظهر عند الفتح) ───
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(color: Colors.teal.shade100, height: 16),
                              ...finding.findings.map((f) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 6),
                                      width: 6, height: 6,
                                      decoration: BoxDecoration(color: Colors.teal.shade400, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(f, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF444444))),
                                    ),
                                  ],
                                ),
                              )),
                            ],
                          ),
                        ),
                        crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 250),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// بناء بطاقة مضاعفات المرض قابلة للطي - بنفس تصميم التشريح
  Widget _buildCollapsibleComplicationsCard(StateSetter setMoreState) {
    final expandedMap = _complicationsExpandedMap;
    final complications = widget.disease.complications;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.deepOrange.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.deepOrange.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header ───
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.deepOrange.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(Icons.warning_rounded, color: Colors.deepOrange.shade700, size: 22),
                ),
                const SizedBox(width: 12),
                const Text(
                  'مضاعفات المرض',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    '${complications.length}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.deepOrange.shade700),
                  ),
                ),
              ],
            ),
          ),
          // ─── قائمة المضاعفات ───
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: complications.asMap().entries.map((entry) {
                final index = entry.key;
                final complication = entry.value;
                final isExpanded = expandedMap[index] ?? false;

                // complication هو ComplicationModel، له title و findings
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isExpanded ? Colors.deepOrange.shade300 : Colors.deepOrange.shade100,
                      width: isExpanded ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepOrange.withOpacity(isExpanded ? 0.1 : 0.04),
                        blurRadius: isExpanded ? 10 : 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // ─── زر اسم المضاعفة ───
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setMoreState(() => expandedMap[index] = !isExpanded),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isExpanded ? Colors.deepOrange.shade50 : Colors.white,
                            borderRadius: isExpanded
                                ? const BorderRadius.only(
                                    topLeft: Radius.circular(13),
                                    topRight: Radius.circular(13),
                                  )
                                : BorderRadius.circular(13),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.deepOrange.shade100,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.error_outline_rounded, size: 14, color: Colors.deepOrange.shade700),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  complication.title,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepOrange.shade800,
                                  ),
                                ),
                              ),
                              AnimatedRotation(
                                turns: isExpanded ? 0.25 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.deepOrange.shade500),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // ─── تفاصيل المضاعفة ───
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(color: Colors.deepOrange.shade100, height: 16),
                              ...complication.findings.map((f) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 6),
                                      width: 6, height: 6,
                                      decoration: BoxDecoration(color: Colors.deepOrange.shade400, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(f, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF444444))),
                                    ),
                                  ],
                                ),
                              )),
                            ],
                          ),
                        ),
                        crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 250),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildTreatmentPreventionTab(
    BuildContext context,
    ScrollController scrollController,
  ) {
    return StatefulBuilder(
      builder: (context, setState) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // 1. الأدوية المستخدمة أولاً
              if (widget.disease.medications.isNotEmpty)
                _buildCollapsibleMedicationsSection(setState),
              // 2. خطوات العلاج
              if (widget.disease.treatmentSteps.isNotEmpty)
                _buildEnhancedListCard(
                  title: 'خطوات العلاج',
                  items: widget.disease.treatmentSteps,
                  icon: Icons.healing,
                  iconColor: Colors.teal,
                  backgroundColor: Colors.teal.shade50,
                ),
              // 3. طرق الوقاية
              if (widget.disease.prevention.isNotEmpty)
                _buildEnhancedListCard(
                  title: 'طرق الوقاية',
                  items: widget.disease.prevention,
                  icon: Icons.shield_outlined,
                  iconColor: Colors.green,
                  backgroundColor: Colors.green.shade50,
                ),
              // التطعيمات
              if (widget.disease.vaccinations.isNotEmpty)
                _buildCollapsibleVaccinationsSection(setState),
              if (widget.disease.vaccinationPrograms.isNotEmpty)
                _buildVaccinationProgramsSection(),
              if (widget.disease.warningsAndNotes.isNotEmpty)
                _buildWarningsSection(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdditionalInfoTab(
    BuildContext context,
    ScrollController scrollController,
  ) {
    return StatefulBuilder(
      builder: (context, setMoreState) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // مضاعفات المرض
              if (widget.disease.complications.isNotEmpty)
                _buildCollapsibleComplicationsCard(setMoreState),
              const SizedBox(height: 4),
            ],
          ),
        );
      },
    );
  }

  // دالة لعرض الأدوية بشكل قابل للطي
  Widget _buildCollapsibleMedicationsSection(StateSetter setModalState) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.medication,
                    color: Colors.green.shade700,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'الأدوية المستخدمة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${widget.disease.medications.length}',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Medications List
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: widget.disease.medications.asMap().entries.map((entry) {
                final index = entry.key;
                final med = entry.value;
                final isExpanded = _expandedMedications.contains(index);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isExpanded ? Colors.green.shade400 : Colors.green.shade200, 
                      width: isExpanded ? 2 : 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(isExpanded ? 0.15 : 0.08),
                        blurRadius: isExpanded ? 12 : 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // اسم الدواء - قابل للضغط
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setModalState(() {
                              if (isExpanded) {
                                _expandedMedications.remove(index);
                              } else {
                                _expandedMedications.add(index);
                              }
                            });
                          },
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(15),
                            topRight: const Radius.circular(15),
                            bottomLeft: Radius.circular(isExpanded ? 0 : 15),
                            bottomRight: Radius.circular(isExpanded ? 0 : 15),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isExpanded 
                                  ? [Colors.green.shade100, Colors.green.shade200.withOpacity(0.7)]
                                  : [Colors.green.shade50, Colors.green.shade100.withOpacity(0.5)],
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(15),
                                topRight: const Radius.circular(15),
                                bottomLeft: Radius.circular(isExpanded ? 0 : 15),
                                bottomRight: Radius.circular(isExpanded ? 0 : 15),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade600,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    med.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.green.shade900,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded ? Icons.expand_less : Icons.expand_more,
                                  color: Colors.green.shade700,
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      // تفاصيل الدواء - تظهر عند التوسع
                      if (isExpanded) ...[
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // المادة الفعالة
                              if (med.activeIngredient.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.science,
                                  label: 'المادة الفعالة',
                                  value: med.activeIngredient,
                                  color: Colors.purple,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // طريقة الإعطاء
                              if (med.route.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.local_drink,
                                  label: 'طريقة الإعطاء',
                                  value: med.route,
                                  color: Colors.blue,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // الجرعة
                              if (med.dosage.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.straighten,
                                  label: 'الجرعة',
                                  value: med.dosage,
                                  color: Colors.orange,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // المدة
                              if (med.duration.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.timer,
                                  label: 'المدة',
                                  value: med.duration,
                                  color: Colors.teal,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // الأسماء التجارية المصرية
                              if (med.egyptianBrands.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.indigo.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.indigo.shade200, width: 1),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.storefront,
                                            size: 18,
                                            color: Colors.indigo.shade700,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'متوفر في السوق المصري:',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.indigo.shade900,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: med.egyptianBrands.map((brand) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: Colors.indigo.shade300, width: 1),
                                            ),
                                            child: Text(
                                              brand,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.indigo.shade800,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // ملاحظات
                              if (med.notes.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.amber.shade200, width: 1),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 18,
                                        color: Colors.amber.shade800,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          med.notes,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.amber.shade900,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],  // إغلاق if (isExpanded) ...[
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // دالة جديدة لعرض التحصينات بشكل قابل للطي
  Widget _buildCollapsibleVaccinationsSection(StateSetter setModalState) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.cyan.shade50],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade100, Colors.cyan.shade100],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.vaccines,
                    color: Colors.blue.shade700,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'برنامج التحصينات',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${widget.disease.vaccinations.length}',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Vaccinations List
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: widget.disease.vaccinations.asMap().entries.map((entry) {
                final index = entry.key;
                final vac = entry.value;
                final isExpanded = _expandedVaccinations.contains(index);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isExpanded ? Colors.blue.shade400 : Colors.blue.shade200, 
                      width: isExpanded ? 2 : 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(isExpanded ? 0.15 : 0.08),
                        blurRadius: isExpanded ? 12 : 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // اسم التحصين - قابل للضغط
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setModalState(() {
                              if (isExpanded) {
                                _expandedVaccinations.remove(index);
                              } else {
                                _expandedVaccinations.add(index);
                              }
                            });
                          },
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(15),
                            topRight: const Radius.circular(15),
                            bottomLeft: Radius.circular(isExpanded ? 0 : 15),
                            bottomRight: Radius.circular(isExpanded ? 0 : 15),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isExpanded 
                                  ? [Colors.blue.shade100, Colors.blue.shade200.withOpacity(0.7)]
                                  : [Colors.blue.shade50, Colors.blue.shade100.withOpacity(0.5)],
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(15),
                                topRight: const Radius.circular(15),
                                bottomLeft: Radius.circular(isExpanded ? 0 : 15),
                                bottomRight: Radius.circular(isExpanded ? 0 : 15),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade600,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    vac.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded ? Icons.expand_less : Icons.expand_more,
                                  color: Colors.blue.shade700,
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      // تفاصيل التحصين - تظهر عند التوسع
                      if (isExpanded)
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // النوع
                              if (vac.type.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.category,
                                  label: 'النوع',
                                  value: vac.type,
                                  color: Colors.blue,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // السلالة
                              if (vac.strain.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.science,
                                  label: 'السلالة/القوة',
                                  value: vac.strain,
                                  color: Colors.purple,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // طريقة الإعطاء
                              if (vac.method.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.medical_services,
                                  label: 'طريقة الإعطاء',
                                  value: vac.method,
                                  color: Colors.teal,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // العمر
                              if (vac.age.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.timer,
                                  label: 'العمر',
                                  value: vac.age,
                                  color: Colors.orange,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // الجرعة المعززة
                              if (vac.booster.isNotEmpty) ...[
                                _buildMedicationDetailRow(
                                  icon: Icons.repeat,
                                  label: 'الجرعة المعززة',
                                  value: vac.booster,
                                  color: Colors.green,
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // الشركات المنتجة
                              if (vac.brands.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.indigo.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.indigo.shade200, width: 1),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.business,
                                            size: 18,
                                            color: Colors.indigo.shade700,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'الشركات المنتجة:',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.indigo.shade900,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: vac.brands.map((brand) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: Colors.indigo.shade300, width: 1),
                                            ),
                                            child: Text(
                                              brand,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.indigo.shade800,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              
                              // ملاحظات
                              if (vac.notes.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.amber.shade200, width: 1),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 18,
                                        color: Colors.amber.shade800,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          vac.notes,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.amber.shade900,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWarningsSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red.shade700,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'تحذيرات وملاحظات مهمة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: widget.disease.warningsAndNotes.map((warning) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200, width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.priority_high,
                          color: Colors.red.shade700,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          warning,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade800,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildEnhancedEconomicInfoSection() {
    final economicData = [
      if (widget.disease.severity != null && widget.disease.severity!.isNotEmpty)
        {
          'icon': Icons.warning_amber_rounded,
          'label': 'الشدة',
          'value': widget.disease.severity,
        },
      if (widget.disease.mortalityRate != null && widget.disease.mortalityRate!.isNotEmpty)
        {
          'icon': Icons.trending_up,
          'label': 'معدل الوفيات',
          'value': widget.disease.mortalityRate,
        },
      if (widget.disease.contagious != null && widget.disease.contagious!)
        {
          'icon': Icons.coronavirus,
          'label': 'معدي',
          'value': 'نعم',
        },
      if (widget.disease.incubationPeriod != null && widget.disease.incubationPeriod!.isNotEmpty)
        {
          'icon': Icons.schedule,
          'label': 'فترة الحضانة',
          'value': widget.disease.incubationPeriod,
        },
      // if (widget.disease.economicImpact.isNotEmpty)
      //   {
      //     'icon': Icons.trending_down,
      //     'label': 'التأثير الاقتصادي',
      //     'value': widget.disease.economicImpact,
      //   },
      // if (widget.disease.treatmentCost.isNotEmpty)
      //   {
      //     'icon': Icons.payment,
      //     'label': 'تكلفة العلاج',
      //     'value': widget.disease.treatmentCost,
      //   },
      if (widget.disease.recoveryTime.isNotEmpty)
        {
          'icon': Icons.healing,
          'label': 'وقت الشفاء',
          'value': widget.disease.recoveryTime,
        },
    ];

    if (economicData.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade50, Colors.orange.shade50],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.attach_money,
                  color: Colors.amber.shade700,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'معلومات اقتصادية',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...economicData.map(
            (data) => _buildInfoTile(
              icon: data['icon'] as IconData,
              label: data['label'] as String,
              value: data['value'] as String,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedInfoCard({
    required String title,
    required String content,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: iconColor.withOpacity(0.2), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                content,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedListCard({
    required String title,
    required List<String> items,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: iconColor.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${items.length}',
                    style: TextStyle(
                      color: iconColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: items.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: iconColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade800,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinationProgramsSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade50, Colors.pink.shade50],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.purple.shade200, width: 1.5),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade100, Colors.pink.shade100],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.calendar_month,
                    color: Colors.purple.shade700,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'جدول التحصينات',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: widget.disease.vaccinationPrograms.map((program) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.purple.shade200, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Bird type header
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.purple.shade50, Colors.purple.shade100.withOpacity(0.5)],
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(15),
                            topRight: Radius.circular(15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.pets,
                              color: Colors.purple.shade700,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              program.birdType,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.purple.shade900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Schedule
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: program.schedule.asMap().entries.map((entry) {
                            final index = entry.key;
                            final item = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade50.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.purple.shade100, width: 1),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: Colors.purple.shade200,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          color: Colors.purple.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.vaccine,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors.purple.shade900,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.schedule,
                                              size: 14,
                                              color: Colors.purple.shade600,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              item.age,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.purple.shade700,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Icon(
                                              Icons.medical_services,
                                              size: 14,
                                              color: Colors.purple.shade600,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                item.method,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.purple.shade700,
                                                ),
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
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// صفحة معرض الصور الكامل - تُستخدم من DiseaseCardWidget
// تعرض جميع الصور في GridView 3 أعمدة مع فتح أي صورة بملء الشاشة
// ─────────────────────────────────────────────────────────────────
class _DiseaseImagesGalleryPage extends StatelessWidget {
  final DiseaseModel disease;

  const _DiseaseImagesGalleryPage({required this.disease});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          'صور ${disease.displayName.isNotEmpty ? disease.displayName : disease.name}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Text(
                  '${disease.images.length} صورة',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: disease.images.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد صور لهذا المرض',
                    style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(4),
              cacheExtent: 300,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
              ),
              itemCount: disease.images.length,
              itemBuilder: (context, index) {
                final image = disease.images[index];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FullScreenImageViewer(
                        images: disease.images,
                        initialIndex: index,
                      ),
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        image.path,
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                        errorBuilder: (_, _, _) => Container(
                          color: Colors.grey[200],
                          child: Icon(Icons.broken_image, size: 32, color: Colors.grey[400]),
                        ),
                      ),
                      // رقم الصورة
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
