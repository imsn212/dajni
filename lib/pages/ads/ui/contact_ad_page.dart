// ============================================================
// صفحة التواصل لعرض الإعلانات - Contact for Ad Page
// ============================================================
// تظهر عندما المستخدم يضغط على بطاقة "مساحة إعلانية"
// تعرض وسائل التواصل: رقم الموبايل + واتساب
// ============================================================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// صفحة التواصل لحجز مساحة إعلانية
class ContactAdPage extends StatelessWidget {
  const ContactAdPage({super.key});

  static const String phoneNumber = '01065508008';
  static const String whatsappUrl = 'https://wa.me/201065508008';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'مساحة إعلانية',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1a1a2e),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1a1a2e)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFF0F0F0)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            // ============================================================
            // البطاقة الرئيسية - الدعوة
            // ============================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1565C0).withOpacity(0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // أيقونة
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'اعرض إعلانك هنا!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'تواصل معنا الآن لحجز مساحة إعلانية\nفي التطبيق والوصول لآلاف المستخدمين',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.85),
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ============================================================
            // بطاقة الاتصال الهاتفي
            // ============================================================
            _buildContactTile(
              icon: Icons.phone_rounded,
              iconBg: const Color(0xFF2E7D32),
              title: 'اتصل بنا',
              subtitle: phoneNumber,
              onTap: () => _launchPhone(),
            ),

            const SizedBox(height: 12),

            // ============================================================
            // بطاقة الواتساب
            // ============================================================
            _buildContactTile(
              icon: Icons.chat_rounded,
              iconBg: const Color(0xFF25D366),
              title: 'واتساب',
              subtitle: phoneNumber,
              onTap: () => _launchWhatsApp(),
            ),

            const SizedBox(height: 28),

            // ============================================================
            // مميزات الإعلان
            // ============================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.amber.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'مميزات الإعلان',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureRow(
                    Icons.visibility_rounded,
                    'يظهر لجميع مستخدمي التطبيق',
                  ),
                  _buildFeatureRow(
                    Icons.swipe_rounded,
                    'عرض تفاعلي في الصفحة الرئيسية',
                  ),
                  _buildFeatureRow(
                    Icons.schedule_rounded,
                    'مدة عرض مرنة حسب احتياجك',
                  ),
                  _buildFeatureRow(
                    Icons.support_agent_rounded,
                    'دعم فني متواصل',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// بطاقة وسيلة تواصل بتصميم بسيط
  Widget _buildContactTile({
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF0F0F0)),
          ),
          child: Row(
            children: [
              // أيقونة دائرية
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBg.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconBg, size: 24),
              ),
              const SizedBox(width: 14),
              // النصوص
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF718096),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              // سهم
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// عنصر ميزة
  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF1565C0)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4A5568),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchPhone() async {
    final uri = Uri.parse('tel:$phoneNumber');
    try {
      await launchUrl(uri);
    } catch (e) {
      debugPrint('Could not launch phone: $e');
    }
  }

  Future<void> _launchWhatsApp() async {
    final uri = Uri.parse(
      '$whatsappUrl?text=${Uri.encodeComponent("مرحباً، أريد الاستفسار عن المساحات الإعلانية في تطبيق داجني")}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not launch WhatsApp: $e');
    }
  }
}
