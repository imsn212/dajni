import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../logic/leave_provider.dart';
import '../data/models/employee.dart';
import 'widgets/employee_card.dart';
import 'add_employee_page.dart';
import 'leave_settings_page.dart';
import 'employee_details_page.dart';

class LeaveHomePage extends StatefulWidget {
  const LeaveHomePage({super.key});

  @override
  State<LeaveHomePage> createState() => _LeaveHomePageState();
}

class _LeaveHomePageState extends State<LeaveHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Sorting options
  String _workingSortBy = 'oldest'; // 'oldest', 'newest', 'name'
  String _onLeaveSortBy = 'newest'; // 'newest', 'oldest', 'name'

  // Show/hide sort options
  bool _showWorkingSort = false;
  bool _showOnLeaveSort = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    Future.microtask(() {
      if (mounted) {
        Provider.of<LeaveProvider>(context, listen: false).loadData();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: Text(
          'إدارة الإجازات',
          style: GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: const Color(0xFF2C3E50),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.settings, size: 22),
            onPressed: () {
              final provider = Provider.of<LeaveProvider>(
                context,
                listen: false,
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: provider,
                    child: const LeaveSettingsPage(),
                  ),
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            color: const Color(0xFF2C3E50),
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: GoogleFonts.ibmPlexSansArabic(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              isScrollable: true,
              tabs: [
                _buildTab(LucideIcons.users, 'الكل'),
                _buildTab(LucideIcons.briefcase, 'على رأس العمل'),
                _buildTab(LucideIcons.palmtree, 'في إجازة'),
                _buildTab(LucideIcons.fileText, 'تقرير الأرصدة'),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: const Color(0xFFF5F7FA),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final provider = Provider.of<LeaveProvider>(context, listen: false);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: provider,
                child: const AddEmployeePage(),
              ),
            ),
          ).then((_) {
            provider.loadEmployees();
          });
        },
        backgroundColor: const Color(0xFF4CAF50),
        icon: const Icon(LucideIcons.userPlus, color: Colors.white),
        label: Text(
          'إضافة موظف',
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<LeaveProvider>(
        builder: (context, provider, child) {
          final employees = provider.employees;

          if (employees.isEmpty) {
            return _buildEmptyState(context);
          }

          return TabBarView(
            controller: _tabController,
            children: [
              // 1. All Employees
              _buildEmployeeList(employees, context, showSort: false),

              // 2. Working - with sorting
              _buildWorkingTab(employees, context, provider),

              // 3. On Leave - with sorting
              _buildOnLeaveTab(employees, context, provider),

              // 4. Balance Report
              _buildBalanceReport(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTab(IconData icon, String label) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.users, size: 64, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Text(
            'لا يوجد موظفين بعد',
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ابدأ بإضافة موظفين لإدارة إجازاتهم',
            style: GoogleFonts.ibmPlexSansArabic(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              final provider = Provider.of<LeaveProvider>(
                context,
                listen: false,
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: provider,
                    child: const AddEmployeePage(),
                  ),
                ),
              ).then((_) {
                provider.loadEmployees();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(LucideIcons.userPlus, color: Colors.white),
            label: Text(
              'إضافة موظف',
              style: GoogleFonts.ibmPlexSansArabic(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkingTab(
    List<Employee> allEmployees,
    BuildContext context,
    LeaveProvider provider,
  ) {
    var working = allEmployees
        .where((e) => e.currentStatus == 'working')
        .toList();

    // Sort
    switch (_workingSortBy) {
      case 'oldest':
        working.sort((a, b) => a.startDate.compareTo(b.startDate));
        break;
      case 'newest':
        working.sort((a, b) => b.startDate.compareTo(a.startDate));
        break;
      case 'name':
        working.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return Column(
      children: [
        _buildCollapsibleSortHeader(
          isExpanded: _showWorkingSort,
          onToggle: () => setState(() => _showWorkingSort = !_showWorkingSort),
          currentSort: _workingSortBy,
          onChanged: (val) => setState(() {
            _workingSortBy = val;
            _showWorkingSort = false; // Hide after selection
          }),
          options: [
            {'value': 'oldest', 'label': 'الأقدم أولاً'},
            {'value': 'newest', 'label': 'الأحدث أولاً'},
            {'value': 'name', 'label': 'بالاسم'},
          ],
        ),
        Expanded(child: _buildEmployeeList(working, context, showSort: false)),
      ],
    );
  }

  Widget _buildOnLeaveTab(
    List<Employee> allEmployees,
    BuildContext context,
    LeaveProvider provider,
  ) {
    var onLeave = allEmployees
        .where((e) => e.currentStatus == 'onLeave')
        .toList();

    // Sort
    switch (_onLeaveSortBy) {
      case 'newest':
        onLeave.sort(
          (a, b) => (b.lastLeaveStartDate ?? DateTime(2000)).compareTo(
            a.lastLeaveStartDate ?? DateTime(2000),
          ),
        );
        break;
      case 'oldest':
        onLeave.sort(
          (a, b) => (a.lastLeaveStartDate ?? DateTime(2000)).compareTo(
            b.lastLeaveStartDate ?? DateTime(2000),
          ),
        );
        break;
      case 'name':
        onLeave.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return Column(
      children: [
        _buildCollapsibleSortHeader(
          isExpanded: _showOnLeaveSort,
          onToggle: () => setState(() => _showOnLeaveSort = !_showOnLeaveSort),
          currentSort: _onLeaveSortBy,
          onChanged: (val) => setState(() {
            _onLeaveSortBy = val;
            _showOnLeaveSort = false; // Hide after selection
          }),
          options: [
            {'value': 'newest', 'label': 'آخر إجازة أولاً'},
            {'value': 'oldest', 'label': 'أقدم إجازة أولاً'},
            {'value': 'name', 'label': 'بالاسم'},
          ],
        ),
        Expanded(child: _buildEmployeeList(onLeave, context, showSort: false)),
      ],
    );
  }

  Widget _buildCollapsibleSortHeader({
    required bool isExpanded,
    required VoidCallback onToggle,
    required String currentSort,
    required Function(String) onChanged,
    required List<Map<String, String>> options,
  }) {
    // Find current label
    final currentLabel = options.firstWhere(
      (o) => o['value'] == currentSort,
      orElse: () => {'label': 'ترتيب'},
    )['label']!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Toggle Button
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C3E50).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      LucideIcons.arrowUpDown,
                      size: 18,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'ترتيب:',
                    style: GoogleFonts.ibmPlexSansArabic(color: Colors.grey[600]),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C3E50),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      currentLabel,
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isExpanded
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 20,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          // Expandable Options
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: options.map((opt) {
                    final isSelected = currentSort == opt['value'];
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(
                          opt['label']!,
                          style: GoogleFonts.ibmPlexSansArabic(
                            fontSize: 12,
                            color: isSelected ? Colors.white : Colors.grey[700],
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (_) => onChanged(opt['value']!),
                        selectedColor: const Color(0xFF2C3E50),
                        backgroundColor: Colors.grey[100],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeList(
    List<Employee> employees,
    BuildContext context, {
    required bool showSort,
  }) {
    if (employees.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.inbox, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'لا توجد بيانات',
              style: GoogleFonts.ibmPlexSansArabic(color: Colors.grey[500], fontSize: 16),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: employees.length,
      itemBuilder: (context, index) {
        final emp = employees[index];
        return EmployeeCard(
          employee: emp,
          onTap: () {
            final provider = Provider.of<LeaveProvider>(context, listen: false);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(
                  value: provider,
                  child: EmployeeDetailsPage(employeeId: emp.id!),
                ),
              ),
            ).then((_) {
              provider.loadEmployees();
            });
          },
        );
      },
    );
  }

  Widget _buildBalanceReport(LeaveProvider provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2.5),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(1.5),
            },
            children: [
              // Header
              TableRow(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2C3E50), Color(0xFF34495E)],
                  ),
                ),
                children: [
                  _buildReportCell('الموظف', isHeader: true),
                  _buildReportCell('الحضور', isHeader: true),
                  _buildReportCell('الإجازة', isHeader: true),
                  _buildReportCell('الرصيد', isHeader: true),
                ],
              ),
              // Data rows
              ...provider.employees.asMap().entries.map((entry) {
                final index = entry.key;
                final emp = entry.value;
                final balance = provider.getBalance(emp.id!);
                final now = DateTime.now();
                final totalDays = now.difference(emp.startDate).inDays;
                final leaveDays = emp.totalDaysSpentOnLeave;
                final attendanceDays =
                    totalDays - leaveDays + emp.initialAttendanceDays;

                return TableRow(
                  decoration: BoxDecoration(
                    color: index.isEven ? Colors.white : Colors.grey[50],
                  ),
                  children: [
                    _buildReportCell(emp.name),
                    _buildReportCell(
                      attendanceDays.toStringAsFixed(0),
                      color: const Color(0xFF4CAF50),
                    ),
                    _buildReportCell(
                      leaveDays.toStringAsFixed(0),
                      color: const Color(0xFFF44336),
                    ),
                    _buildReportCell(
                      balance.toStringAsFixed(1),
                      color: balance < 0
                          ? const Color(0xFFF44336)
                          : const Color(0xFF2196F3),
                      bold: true,
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportCell(
    String text, {
    bool isHeader = false,
    Color? color,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.ibmPlexSansArabic(
          fontWeight: isHeader || bold ? FontWeight.bold : FontWeight.normal,
          color: isHeader ? Colors.white : (color ?? Colors.black87),
          fontSize: isHeader ? 13 : 14,
        ),
      ),
    );
  }
}
