import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:data_table_2/data_table_2.dart';
import 'controllers/poultry_section_controller.dart';
import 'package:intl/intl.dart' as intl;
import 'pdf/poultry_report_pdf.dart';
import 'pdf/expenses_report_pdf.dart';

class CycleDataReportPage extends StatefulWidget {
  const CycleDataReportPage({super.key});

  @override
  State<CycleDataReportPage> createState() => _CycleDataReportPageState();
}

class _CycleDataReportPageState extends State<CycleDataReportPage>
    with SingleTickerProviderStateMixin {
  final _controller = PoultrySectionController();
  late TabController _tabController;

  Map<String, dynamic> _logs = {};
  List<Map<String, dynamic>> _expenses = [];
  bool _isLoading = true;
  bool _isExporting = false;

  String _selectedFilter = 'الكل'; // فلتر التكاليف

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    _loadData();
  }

  Future<void> _loadData() async {
    final logs = await _controller.getCycleLogs();
    final expenses = await _controller.getExpenses();
    if (mounted) {
      setState(() {
        _logs = logs;
        _expenses = expenses;
        _isLoading = false;
      });
    }
  }

  // --- دوال الحفظ وال PDF ---
  Future<void> _saveLogsPdfToDevice() async {
    setState(() => _isExporting = true);
    await _exportPdf(
      filename: 'poultry_cycle_report',
      generator: () => PoultryReportPdf.generateReport(_logs),
    );
    setState(() => _isExporting = false);
  }

  Future<void> _saveExpensesPdfToDevice() async {
    setState(() => _isExporting = true);
    // تصدير القائمة المفلترة أو الكاملة حسب الرغبة (هنا نصدر الكاملة)
    await _exportPdf(
      filename: 'poultry_expenses_report',
      generator: () => ExpensesReportPdf.generateReport(_expenses),
    );
    setState(() => _isExporting = false);
  }

  Future<void> _exportPdf({
    required String filename,
    required Future<List<int>> Function() generator,
  }) async {
    try {
      final pdfBytes = await generator();
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = intl.DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final file = File('${directory.path}/${filename}_$timestamp.pdf');
      await file.writeAsBytes(pdfBytes);

      if (!mounted) return;
      _showSuccessDialog(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء حفظ الملف: $e')));
      }
    }
  }

  void _showSuccessDialog(String path) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.checkCircle, color: Colors.green),
            SizedBox(width: 10),
            Text('تم حفظ التقرير بنجاح'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تم حفظ الملف في المسار التالي:'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(path, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              OpenFile.open(path);
              Navigator.pop(context);
            },
            icon: const Icon(LucideIcons.fileText),
            label: const Text('فتح الملف'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF39C12),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // --- إضافة / تعديل تكلفة ---
  void _showAddEditExpenseDialog({
    Map<String, dynamic>? expenseToEdit,
    int? index,
    String? preSelectedType,
  }) {
    final isEditing = expenseToEdit != null;
    final amountController = TextEditingController(
      text: isEditing ? expenseToEdit['amount'].toString() : '',
    );
    final noteController = TextEditingController(
      text: isEditing ? expenseToEdit['notes'] : '',
    );

    DateTime selectedDate = isEditing
        ? DateTime.parse(expenseToEdit['date'])
        : DateTime.now();
    final displayDateFormatter = intl.DateFormat('yyyy-MM-dd');
    String displayDate = displayDateFormatter.format(selectedDate);

    String selectedType = isEditing
        ? expenseToEdit['type']
        : (preSelectedType ?? 'علف');
    final types = [
      'علف',
      'كتاكيت',
      'أدوية',
      'عمالة',
      'تدفئة',
      'كهرباء',
      'أخرى',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(isEditing ? 'تعديل التكلفة' : 'تسجيل تكلفة جديدة'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(
                      labelText: 'نوع التكلفة',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(LucideIcons.tag),
                    ),
                    items: types.map((e) {
                      return DropdownMenuItem(value: e, child: Text(e));
                    }).toList(),
                    onChanged: (val) =>
                        setDialogState(() => selectedType = val!),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'القيمة (جنية)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(LucideIcons.dollarSign),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 15),

                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedDate = picked;
                          displayDate = displayDateFormatter.format(picked);
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'تاريخ التكلفة',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(LucideIcons.calendar),
                      ),
                      child: Text(displayDate),
                    ),
                  ),

                  const SizedBox(height: 15),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات (اختياري)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(LucideIcons.stickyNote),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (amountController.text.isNotEmpty) {
                    final amount =
                        double.tryParse(amountController.text) ?? 0.0;
                    final date = displayDate;

                    if (isEditing) {
                      await _controller.updateExpense(
                        index!,
                        selectedType,
                        amount,
                        date,
                        notes: noteController.text,
                      );
                    } else {
                      await _controller.addExpense(
                        selectedType,
                        amount,
                        date,
                        notes: noteController.text,
                      );
                    }

                    if (context.mounted) {
                      Navigator.pop(context);
                      _loadData();
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF39C12),
                  foregroundColor: Colors.white,
                ),
                child: Text(isEditing ? 'تعديل' : 'حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteExpense(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذه التكلفة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _controller.removeExpense(index);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بيانات ومصروفات الدورة'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        actions: [
          // Export button moved to AppBar to fix overlap
          if (_tabController.index == 1 && _expenses.isNotEmpty)
            IconButton(
              tooltip: 'تصدير تقرير التكاليف',
              icon: const Icon(LucideIcons.fileDown),
              onPressed: _isExporting ? null : _saveExpensesPdfToDevice,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(LucideIcons.clipboardList), text: 'السجلات اليومية'),
            Tab(
              icon: Icon(LucideIcons.dollarSign),
              text: 'التكاليف والمصروفات',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [_buildLogsTab(), _buildExpensesTab()],
            ),
      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: () => _showAddEditExpenseDialog(),
              backgroundColor: const Color(0xFFF39C12),
              icon: const Icon(LucideIcons.plus, color: Colors.white),
              label: const Text(
                'إضافة تكلفة',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
    );
  }

  // --- تبويب السجلات ---
  Widget _buildLogsTab() {
    if (_logs.isEmpty) {
      return const Center(child: Text('لا توجد سجلات يومية بعد'));
    }

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: DataTable2(
              columnSpacing: 12,
              horizontalMargin: 12,
              minWidth: 800,
              headingRowColor: MaterialStateProperty.all(Colors.orange[50]),
              border: TableBorder(
                horizontalInside: BorderSide(
                  color: Colors.grey[300]!,
                  width: 1,
                ),
                bottom: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
              columns: const [
                DataColumn2(
                  label: Text(
                    'اليوم',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  size: ColumnSize.S,
                ),
                DataColumn2(
                  label: Text(
                    'التاريخ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  size: ColumnSize.M,
                ),
                DataColumn2(
                  label: Text(
                    'النافق',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                  size: ColumnSize.S,
                ),
                DataColumn2(
                  label: Text(
                    'العلف',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                  size: ColumnSize.S,
                ),
                DataColumn2(
                  label: Text(
                    'الوزن',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                  size: ColumnSize.S,
                ),
                DataColumn2(
                  label: Text(
                    'حرارة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                  size: ColumnSize.S,
                ),
                DataColumn2(
                  label: Text(
                    'رطوبة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  numeric: true,
                  size: ColumnSize.S,
                ),
                DataColumn2(
                  label: Text(
                    'الأدوية',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  size: ColumnSize.L,
                ),
              ],
              rows:
                  _logs.entries.map((entry) {
                    final data = entry.value as Map<String, dynamic>;
                    final dateStr = data['date'] != null
                        ? intl.DateFormat(
                            'yyyy-MM-dd',
                          ).format(DateTime.parse(data['date']))
                        : '-';

                    String medsText = '-';
                    if (data['meds'] != null) {
                      if (data['meds'] is List) {
                        final list = data['meds'] as List;
                        if (list.isNotEmpty) {
                          medsText = list
                              .map(
                                (m) => '${(m as Map)['name']} (${m['dose']})',
                              )
                              .join('\n');
                        }
                      } else {
                        medsText = data['meds'].toString();
                      }
                    }

                    return DataRow2(
                      cells: [
                        DataCell(
                          Text(
                            data['day'].toString(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        DataCell(Text(dateStr)),
                        DataCell(Text(data['mortality'].toString())),
                        DataCell(Text(data['feed'].toString())),
                        DataCell(Text(data['weight'].toString())),
                        DataCell(Text(data['temp']?.toString() ?? '-')),
                        DataCell(Text(data['humidity']?.toString() ?? '-')),
                        DataCell(
                          Text(medsText, style: const TextStyle(fontSize: 12)),
                        ),
                      ],
                    );
                  }).toList()..sort((a, b) {
                    final dayA =
                        int.tryParse((a.cells[0].child as Text).data!) ?? 0;
                    final dayB =
                        int.tryParse((b.cells[0].child as Text).data!) ?? 0;
                    return dayA.compareTo(dayB);
                  }),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: _isExporting ? null : _saveLogsPdfToDevice,
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(LucideIcons.download),
            label: Text(
              _isExporting ? 'جاري التصدير...' : 'تصدير سجلات الدورة PDF',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE74C3C),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  // --- تبويب المصروفات ---
  Widget _buildExpensesTab() {
    // تصفية القائمة
    final filteredExpenses = _selectedFilter == 'الكل'
        ? _expenses
        : _expenses.where((e) => e['type'] == _selectedFilter).toList();

    double total = 0;
    for (var e in filteredExpenses) {
      total += (e['amount'] as num).toDouble();
    }

    return Column(
      children: [
        // أزرار الفلترة
        Container(
          height: 60,
          margin: const EdgeInsets.only(top: 10),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
              _buildFilterChip('الكل', LucideIcons.layers),
              _buildFilterChip('علف', LucideIcons.wheat),
              _buildFilterChip('أدوية', LucideIcons.pill),
              _buildFilterChip('كتاكيت', LucideIcons.bird),
              _buildFilterChip('عمالة', LucideIcons.users),
              _buildFilterChip('تدفئة', LucideIcons.flame),
              _buildFilterChip('كهرباء', LucideIcons.zap),
              _buildFilterChip('أخرى', LucideIcons.moreHorizontal),
            ],
          ),
        ),

        // كارت الإجمالي
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[700]!, Colors.blue[500]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                _selectedFilter == 'الكل'
                    ? 'إجمالي التكاليف المسجلة'
                    : 'إجمالي تكاليف $_selectedFilter',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 5),
              Text(
                '${intl.NumberFormat('#,##0.00').format(total)} ج.م',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),

        // القائمة
        Expanded(
          child: filteredExpenses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.filterX,
                        size: 60,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _expenses.isNotEmpty
                            ? 'لا توجد مصاريف بهذا النوع'
                            : 'لا توجد مصاريف مسجلة',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(
                    bottom: 80,
                  ), // مسافة للزر العائم
                  itemCount: filteredExpenses.length,
                  itemBuilder: (context, index) {
                    final expense = filteredExpenses[index];
                    // نحتاج للاندكس الأصلي في القائمة الرئيسية للتعديل/الحذف
                    final originalIndex = _expenses.indexOf(expense);

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        onTap: () => _showAddEditExpenseDialog(
                          expenseToEdit: expense,
                          index: originalIndex,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: _getColorForType(expense['type']),
                          child: Icon(
                            _getIconForType(expense['type']),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          expense['type'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.calendar,
                                  size: 14,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  expense['date'],
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            if (expense['notes'] != null &&
                                expense['notes'].isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  expense['notes'],
                                  style: TextStyle(
                                    color: Colors.grey[800],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              (expense['amount'] as num).toStringAsFixed(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              icon: const Icon(
                                LucideIcons.trash2,
                                color: Colors.red,
                                size: 18,
                              ),
                              onPressed: () => _deleteExpense(originalIndex),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: FilterChip(
        avatar: Icon(
          icon,
          size: 16,
          color: isSelected ? Colors.white : const Color(0xFFF39C12),
        ),
        label: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.black87),
        ),
        selected: isSelected,
        backgroundColor: Colors.grey[200],
        selectedColor: const Color(0xFFF39C12),
        checkmarkColor: Colors.white,
        onSelected: (val) {
          setState(() {
            _selectedFilter = label;
          });
        },
      ),
    );
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'علف':
        return Colors.orange;
      case 'أدوية':
        return Colors.blue;
      case 'كتاكيت':
        return Colors.yellow[700]!;
      case 'عمالة':
        return Colors.green;
      case 'تدفئة':
        return Colors.red;
      case 'كهرباء':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'علف':
        return LucideIcons.wheat;
      case 'أدوية':
        return LucideIcons.pill;
      case 'كتاكيت':
        return LucideIcons.bird;
      case 'عمالة':
        return LucideIcons.users;
      case 'تدفئة':
        return LucideIcons.flame;
      case 'كهرباء':
        return LucideIcons.zap;
      default:
        return LucideIcons.dollarSign;
    }
  }

  Widget _buildExportButton(String label, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 3,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _isExporting ? null : onPressed,
        icon: _isExporting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(LucideIcons.download),
        label: Text(_isExporting ? 'جاري التصدير...' : label),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE74C3C),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}
