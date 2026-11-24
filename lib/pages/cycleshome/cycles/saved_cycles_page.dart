import 'package:dajn/isar_database/isar_service.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../isar_database/cycles/models/cycle.dart';
import '../../ads/inline_ads_banner.dart';
import 'add_saved_cycle_page.dart';
import 'cycle_details_page.dart';
import 'comparison/cycle_comparison_page.dart';

class SavedCyclesPage extends StatefulWidget {
  const SavedCyclesPage({super.key});

  @override
  State<SavedCyclesPage> createState() => _SavedCyclesPageState();
}

class _SavedCyclesPageState extends State<SavedCyclesPage> {
  late Future<List<Cycle>> _cycles;
  bool _isSelectionMode = false;
  final Set<int> _selectedCycleIds = {};

  @override
  void initState() {
    super.initState();
    _refreshCycles();
  }

  void _refreshCycles() {
    setState(() {
      _cycles = IsarService().getAllCycles();
      _isSelectionMode = false;
      _selectedCycleIds.clear();
    });
  }

  String _getMonthName(int month) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return months[month - 1];
  }

  void _deleteCycle(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الدورة'),
        content: const Text('هل أنت متأكد من حذف هذه الدورة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);

              await IsarService().deleteCycle(id);
              _refreshCycles();
              if (mounted) {
                nav.pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('تم حذف الدورة')),
                );
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _toggleSelectMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) _selectedCycleIds.clear();
    });
  }

  void _toggleCycleSelection(int cycleId) {
    setState(() {
      if (_selectedCycleIds.contains(cycleId)) {
        _selectedCycleIds.remove(cycleId);
      } else {
        _selectedCycleIds.add(cycleId);
      }
    });
  }

  void _openComparison(List<Cycle> allCycles) {
    if (_selectedCycleIds.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر دورتين على الأقل للمقارنة')),
      );
      return;
    }

    final selectedCycles = allCycles
        .where((c) => _selectedCycleIds.contains(c.id))
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CycleComparisonPage(selectedCycles: selectedCycles),
      ),
    ).then((_) => _refreshCycles());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSelectionMode
              ? 'اختر ${_selectedCycleIds.length} دورة'
              : 'سجل الدورات',
        ),
        backgroundColor: const Color(0xFFF39C12),
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isSelectionMode ? Icons.close : LucideIcons.barChart2),
            tooltip: _isSelectionMode ? 'إلغاء' : 'مقارنة',
            onPressed: _toggleSelectMode,
          ),
        ],
      ),
      body: FutureBuilder<List<Cycle>>(
        future: _cycles,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          }

          final cycles = snapshot.data ?? [];

          if (cycles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.bookmark, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 20),
                  Text(
                    'لا توجد دورات محفوظة',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'ابدأ بإضافة دورة جديدة',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Selection mode info bar
              if (_isSelectionMode)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: Colors.blue[50],
                  child: Row(
                    children: [
                      Icon(LucideIcons.info, color: Colors.blue[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'اضغط على الدورات للمقارنة (${_selectedCycleIds.length} مختارة)',
                          style: TextStyle(color: Colors.blue[700]),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cycles.length + 1,
                  itemBuilder: (context, index) {
                    // آخر عنصر = بانر الإعلانات
                    if (index == cycles.length) {
                      return const InlineAdsBanner();
                    }
                    final cycle = cycles[index];
                    final monthName = cycle.month != null
                        ? _getMonthName(cycle.month!)
                        : 'غير محدد';
                    final yearText = cycle.year ?? 'غير محدد';
                    final isSelected = _selectedCycleIds.contains(cycle.id);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: isSelected ? 4 : 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: isSelected
                            ? const BorderSide(color: Colors.blue, width: 2)
                            : BorderSide.none,
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: _isSelectionMode
                            ? Checkbox(
                                value: isSelected,
                                onChanged: (_) =>
                                    _toggleCycleSelection(cycle.id),
                                activeColor: Colors.blue,
                              )
                            : Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFF39C12,
                                  ).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  LucideIcons.calendar,
                                  color: Color(0xFFF39C12),
                                ),
                              ),
                        title: Text(
                          '$monthName $yearText',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            if (cycle.numberOfBirds != null)
                              Text(
                                'عدد الطيور: ${cycle.numberOfBirds}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            if (cycle.birdWeight != null)
                              Text(
                                'وزن الطائر: ${cycle.birdWeight?.toStringAsFixed(1)} جرام',
                                style: const TextStyle(fontSize: 12),
                              ),
                          ],
                        ),
                        trailing: _isSelectionMode
                            ? null
                            : PopupMenuButton(
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    child: const Row(
                                      children: [
                                        Icon(Icons.edit, size: 18),
                                        SizedBox(width: 8),
                                        Text('تعديل'),
                                      ],
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              CycleDetailsPage(cycle: cycle),
                                        ),
                                      ).then((_) => _refreshCycles());
                                    },
                                  ),
                                  PopupMenuItem(
                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.delete,
                                          size: 18,
                                          color: Colors.red,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'حذف',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ],
                                    ),
                                    onTap: () => _deleteCycle(cycle.id),
                                  ),
                                ],
                              ),
                        onTap: () {
                          if (_isSelectionMode) {
                            _toggleCycleSelection(cycle.id);
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CycleDetailsPage(cycle: cycle),
                              ),
                            ).then((_) => _refreshCycles());
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _isSelectionMode
          ? FloatingActionButton.extended(
              onPressed: () async {
                final cycles = await _cycles;
                _openComparison(cycles);
              },
              backgroundColor: Colors.blue,
              icon: const Icon(LucideIcons.barChart2),
              label: const Text('مقارنة'),
            )
          : FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddSavedCyclePage(),
                  ),
                ).then((_) => _refreshCycles());
              },
              backgroundColor: const Color(0xFFF39C12),
              child: const Icon(Icons.add),
            ),
    );
  }
}
