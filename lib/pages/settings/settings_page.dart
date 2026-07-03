import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'widgets/profile_header_widget.dart';
import 'widgets/settings_section_widget.dart';
import 'widgets/settings_item_widget.dart';
// استدعاء صفحة الطقس
import 'package:dajn/pages/settings/jobs/jobs_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2D3436)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'تعديل البيانات الشخصية',
          style: TextStyle(
            color: Color(0xFF2D3436),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const ProfileHeaderWidget(
              name: 'اسلام منصور سعد',
              avatarUrl: null,
              showEdit: false,
              showStatus: false,
            ),
            const SizedBox(height: 20),
            const SizedBox(height: 20),
            SettingsSectionWidget(
              children: [
                SettingsItemWidget(
                  icon: Icons.location_on_outlined,
                  title: 'تحديد الموقع',
                  iconColor: const Color(0xFFFF6B7A),
                  backgroundColor: const Color(0xFFFFE8EA),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),

            // خانة "وظائف وفرص عمل" مع حركة وتنقل
            SettingsSectionWidget(
              children: [
                SettingsItemWidget(
                  icon: Icons.work_outline_rounded,
                  title: 'وظائف و فرص عمل',
                  iconColor: const Color(0xFFFF6B7A),
                  backgroundColor: const Color(0xFFFFE8EA),

                  // التنقل إلى صفحة الوظائف عند الضغط عليها
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const JobsPage()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsSectionWidget(
              children: [
                SettingsItemWidget(
                  icon: Icons.settings,
                  title: 'إعدادات الحساب',
                  iconColor: const Color(0xFFFF6B7A),
                  backgroundColor: const Color(0xFFFFE8EA),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 30),
            _buildLogoutButton(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

 

  Widget _buildLogoutButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _showLogoutDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF6B7A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: const Text(
          'تسجيل الخروج',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Add logout logic here
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B7A),
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}
