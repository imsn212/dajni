import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:photo_view/photo_view.dart';
import '../controllers/poultry_anatomy_controller.dart';
import 'package:dajn/pages/poultry_anatomy/body_part_details_page.dart';

class BodyImageWidget extends StatelessWidget {
  static const String mainPoultryImage = 'assets/images/poultry_full.png';
  const BodyImageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            // العمود الأيسر - 4 بطاقات صغيرة
            const Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _AnimatedBodyPartCard(partId: 'head', label: 'الرأس', icon: LucideIcons.venetianMask, color: Color(0xFFF59E0B)),
                  _AnimatedBodyPartCard(partId: 'neck', label: 'الرقبة', icon: LucideIcons.link, color: Color(0xFF10B981)),
                  _AnimatedBodyPartCard(partId: 'wings', label: 'الأجنحة', icon: LucideIcons.wind, color: Color(0xFF3B82F6)),
                  _AnimatedBodyPartCard(partId: 'legs', label: 'الأرجل', icon: LucideIcons.footprints, color: Color(0xFF8B5CF6)),
                ],
              ),
            ),
            
            // الوسط - صورة الفرخة الكبيرة
            Expanded(
              flex: 5,
              child: GestureDetector(
                onTap: () => _showZoomableImage(context),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 24,
                        spreadRadius: 4,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Image.asset(
                        mainPoultryImage,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // العمود الأيمن - 4 بطاقات صغيرة
            const Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _AnimatedBodyPartCard(partId: 'back', label: 'الظهر', icon: LucideIcons.alignJustify, color: Color(0xFF8B4513)),
                  _AnimatedBodyPartCard(partId: 'chest', label: 'الصدر', icon: LucideIcons.activity, color: Color(0xFFEF4444)),
                  _AnimatedBodyPartCard(partId: 'belly', label: 'البطن', icon: LucideIcons.circle, color: Color(0xFFF59E0B)),
                  _AnimatedBodyPartCard(partId: 'skin_feathers', label: 'الجلد والريش', icon: LucideIcons.feather, color: Color(0xFF14B8A6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showZoomableImage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
          ),
          extendBodyBehindAppBar: true,
          body: Center(
            child: PhotoView(
              imageProvider: const AssetImage(mainPoultryImage),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 3,
              backgroundDecoration: const BoxDecoration(
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedBodyPartCard extends StatefulWidget {
  final String partId;
  final String label;
  final IconData icon;
  final Color color;

  const _AnimatedBodyPartCard({
    required this.partId,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  State<_AnimatedBodyPartCard> createState() => _AnimatedBodyPartCardState();
}

class _AnimatedBodyPartCardState extends State<_AnimatedBodyPartCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPartTapped(BuildContext context) {
    final controller = context.read<PoultryAnatomyController>();
    controller.selectPart(widget.partId).then((_) {
      if (!context.mounted) return;
      if (controller.currentPart != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BodyPartDetailsPage(bodyPart: controller.currentPart!),
          ),
        );
      } else if (controller.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isHovered = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isHovered = false);
        _controller.reverse();
        _onPartTapped(context);
      },
      onTapCancel: () {
        setState(() => _isHovered = false);
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isHovered ? widget.color.withOpacity(0.5) : Colors.grey.shade200,
                  width: _isHovered ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(_isHovered ? 0.2 : 0.05),
                    spreadRadius: _isHovered ? 2 : 0,
                    blurRadius: _isHovered ? 12 : 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF1E293B),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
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
