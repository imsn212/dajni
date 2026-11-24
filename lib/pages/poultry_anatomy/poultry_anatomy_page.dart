import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../ads/inline_ads_banner.dart';

class PoultryAnatomyPage extends StatelessWidget {
  const PoultryAnatomyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'أمراض الدواجن',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF1E293B),
      ),
      body: Column(
        children: [
          // القسم الرئيسي - شبكة البطاقات
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اختر طريقة التشخيص',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'حدد الأداة المناسبة لمساعدتك في تشخيص وعلاج قطيعك',
                    style: TextStyle(
                      fontSize: 15,
                      color: const Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // الشبكة - 2 عمود
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.85,
                    children: [
                      _buildHubCard(
                        context,
                        title: 'التشخيص\nبالأعراض',
                        icon: LucideIcons.stethoscope,
                        color: const Color(0xFF3B82F6), // Blue
                        onTap: () => Navigator.pushNamed(context, '/diagnosis'),
                      ),
                      _buildHubCard(
                        context,
                        title: 'التشخيص\nبالتشريح',
                        icon: LucideIcons.activity,
                        color: const Color(0xFF10B981), // Green
                        onTap: () => Navigator.pushNamed(context, '/anatomyView'),
                      ),
                      _buildHubCard(
                        context,
                        title: 'موسوعة\nالأمراض',
                        icon: LucideIcons.bookOpen,
                        color: const Color(0xFFF59E0B), // Amber
                        onTap: () => Navigator.pushNamed(context, '/poultryDiseases'),
                      ),
                      _buildHubCard(
                        context,
                        title: 'دليل\nالأدوية',
                        icon: LucideIcons.pill,
                        color: const Color(0xFF8B5CF6), // Purple
                        onTap: () => Navigator.pushNamed(context, '/pharmaceuticals'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // بانر الإعلانات في الأسفل
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: InlineAdsBanner(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHubCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return _AnimatedHubCard(
      title: title,
      icon: icon,
      color: color,
      onTap: onTap,
    );
  }
}

class _AnimatedHubCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _AnimatedHubCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_AnimatedHubCard> createState() => _AnimatedHubCardState();
}

class _AnimatedHubCardState extends State<_AnimatedHubCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      size: 32,
                      color: widget.color,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

