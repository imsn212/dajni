import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

class CostChartPage extends StatefulWidget {
  final double chickensCost;
  final double laborCost;
  final double feedCost;
  final double heatingCost;
  final double electricityCost;
  final double medicineCost;
  final double woodCost;
  final double maintenanceCost;
  final double totalCost;

  const CostChartPage({
    super.key,
    required this.chickensCost,
    required this.laborCost,
    required this.feedCost,
    required this.heatingCost,
    required this.electricityCost,
    required this.medicineCost,
    required this.woodCost,
    required this.maintenanceCost,
    required this.totalCost,
  });

  @override
  State<CostChartPage> createState() => _CostChartPageState();
}

class _CostChartPageState extends State<CostChartPage> {
  int touchedIndex = -1;
  String selectedBarInfo = "";

  @override
  Widget build(BuildContext context) {
    // قائمة لتخزين بيانات كل عمود
    List<Map<String, dynamic>> chartData = [];
    List<Color> colors = [
      const Color(0xFF2196F3), // أزرق
      const Color(0xFFFF9800), // برتقالي
      const Color(0xFF4CAF50), // أخضر
      const Color(0xFFFF5722), // أحمر برتقالي
      const Color(0xFF9C27B0), // بنفسجي
      const Color(0xFF00BCD4), // سماوي
      const Color(0xFF795548), // بني
      const Color(0xFF607D8B), // أزرق رمادي
    ];
    int colorIndex = 0;

    // دالة مساعدة لإضافة بيانات العمود
    void addBarData(String title, double value) {
      if (value > 0) {
        final percentage = widget.totalCost > 0 ? (value / widget.totalCost) * 100 : 0;
        chartData.add({
          'title': title,
          'value': value,
          'percentage': percentage,
          'color': colors[colorIndex % colors.length],
          'index': colorIndex,
        });
        colorIndex++;
      }
    }

    // إضافة كل بند تكلفة
    addBarData('الكتاكيت', widget.chickensCost);
    addBarData('العمال', widget.laborCost);
    addBarData('العلف', widget.feedCost);
    addBarData('التدفئة', widget.heatingCost);
    addBarData('الكهرباء', widget.electricityCost);
    addBarData('الأدوية', widget.medicineCost);
    addBarData('النشارة', widget.woodCost);
    addBarData('الصيانة', widget.maintenanceCost);

    if (chartData.isEmpty || widget.totalCost == 0) {
      return Scaffold(
        appBar: AppBar(
          title: Text('رسم دراسة الجدوى', style: GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.bold)),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Text(
            'لا توجد بيانات تكاليف لعرضها في الرسم البياني.',
            style: GoogleFonts.ibmPlexSansArabic(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // فرز البيانات حسب القيمة من الأكبر للأصغر
    chartData.sort((a, b) => b['value'].compareTo(a['value']));

    // تحديث الفهارس بعد الفرز
    for (int i = 0; i < chartData.length; i++) {
      chartData[i]['index'] = i;
    }

    // تحديد المقياس الأقصى للمحور الصادي (النسب المئوية)
    double yAxisMax = 100; // الحد الأقصى 100% دائماً
    
    // تحويل قيم الأعمدة من التكلفة الفعلية إلى النسب المئوية للعرض
    List<Map<String, dynamic>> displayData = chartData.map((data) {
      return {
        ...data,
        'displayValue': data['percentage'], // استخدام النسبة المئوية للعرض بدلاً من القيمة الفعلية
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'رسم دراسة الجدوى',
          style: GoogleFonts.ibmPlexSansArabic(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF1565C0),
        elevation: 4,
      ),
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // عنوان الرسم البياني
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'توزيع التكاليف الإجمالية',
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1565C0),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'إجمالي التكاليف: ${widget.totalCost.toStringAsFixed(0)} ج.م',
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // الرسم البياني بالأعمدة (تم إصلاح مشكلة الأسماء المتداخلة)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 3,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: SizedBox(
                height: 500, // زيادة الارتفاع لإعطاء مساحة أكبر للأسماء
                child: BarChart(
                  BarChartData(
                    maxY: yAxisMax, // 100%
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchCallback: (FlTouchEvent event, barTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              barTouchResponse == null ||
                              barTouchResponse.spot == null) {
                            touchedIndex = -1;
                            selectedBarInfo = "";
                            return;
                          }
                          
                          final touchedGroupIndex = barTouchResponse.spot!.touchedBarGroupIndex;
                          if (touchedGroupIndex >= 0 && touchedGroupIndex < displayData.length) {
                            touchedIndex = touchedGroupIndex;
                            final selectedData = displayData[touchedGroupIndex];
                            selectedBarInfo = 
                              '${selectedData['title']}\n'
                              'التكلفة: ${selectedData['value'].toStringAsFixed(0)} ج.م\n'
                              'النسبة: ${selectedData['percentage'].toStringAsFixed(1)}%';
                          }
                        });
                      },
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (group) => Colors.black87,
                        tooltipBorderRadius: BorderRadius.circular(8),
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          if (groupIndex < displayData.length) {
                            return BarTooltipItem(
                              '${displayData[groupIndex]['title']}\n${displayData[groupIndex]['percentage'].toStringAsFixed(1)}%\n${displayData[groupIndex]['value'].toStringAsFixed(0)} ج.م',
                              GoogleFonts.ibmPlexSansArabic(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            );
                          }
                          return null;
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            int index = value.toInt();
                            if (index >= 0 && index < displayData.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 12.0), // زيادة المسافة من الأعلى
                                child: RotatedBox(
                                  quarterTurns: displayData.length > 4 ? 1 : 0, // دوران النص إذا كان عدد الأعمدة أكثر من 4
                                  child: Text(
                                    displayData[index]['title'],
                                    style: GoogleFonts.ibmPlexSansArabic(
                                      color: Colors.grey.shade700,
                                      fontWeight: FontWeight.w600,
                                      fontSize: displayData.length > 6 ? 10 : 12, // تصغير الخط إذا كان عدد الأعمدة كبير
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            }
                            return const Text('');
                          },
                          reservedSize: chartData.length > 4 ? 80 : 60, // زيادة المساحة المحجوزة للأسماء
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 70,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Text(
                                '${value.toInt()}%', // إضافة علامة النسبة المئوية
                                style: GoogleFonts.ibmPlexSansArabic(
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade300, width: 1),
                        left: BorderSide(color: Colors.grey.shade300, width: 1),
                      ),
                    ),
                    barGroups: displayData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      final isTouched = index == touchedIndex;
                      
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: data['displayValue'], // استخدام النسبة المئوية
                            color: data['color'],
                            width: isTouched ? 
                              (displayData.length > 6 ? 20 : 35) : 
                              (displayData.length > 6 ? 16 : 28), // تقليل عرض الأعمدة إذا كان عددها كبير
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(6),
                              topRight: Radius.circular(6),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                data['color'],
                                data['color'].withOpacity(0.7),
                              ],
                            ),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: yAxisMax, // 100%
                              color: Colors.grey.shade100,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                    gridData: FlGridData(
                      show: true,
                      horizontalInterval: yAxisMax / 5,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey.shade200,
                          strokeWidth: 1,
                        );
                      },
                      drawVerticalLine: false,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // عرض معلومات العمود المحدد
            if (selectedBarInfo.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      touchedIndex >= 0 && touchedIndex < chartData.length
                        ? chartData[touchedIndex]['color'].withOpacity(0.1)
                        : Colors.blue.shade50,
                      Colors.white,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: touchedIndex >= 0 && touchedIndex < chartData.length
                      ? chartData[touchedIndex]['color']
                      : Colors.blue.shade300,
                    width: 2,
                  ),
                ),
                child: Text(
                  selectedBarInfo,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            // ملخص إحصائي
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.analytics, color: Color(0xFF1565C0), size: 24),
                      const SizedBox(width: 10),
                      Text(
                        'ملخص التكاليف',
                        style: GoogleFonts.ibmPlexSansArabic(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1565C0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'اضغط على أي عمود لعرض التفاصيل',
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Column(
                    children: chartData.map((data) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: data['color'].withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: data['color'].withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: data['color'],
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: data['color'].withOpacity(0.3),
                                    spreadRadius: 1,
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                data['title'],
                                style: GoogleFonts.ibmPlexSansArabic(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${data['value'].toStringAsFixed(0)} ج.م',
                                  style: GoogleFonts.ibmPlexSansArabic(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: data['color'],
                                  ),
                                ),
                                Text(
                                  '${data['percentage'].toStringAsFixed(1)}%',
                                  style: GoogleFonts.ibmPlexSansArabic(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // زر العودة
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: Colors.blue.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.arrow_back, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      'العودة إلى النتائج',
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
