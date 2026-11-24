// lib/pages/weather/widgets/governorate_search_dialog.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class GovernorateSearchDialog extends StatefulWidget {
  final List<String> governorates;
  final Map<String, String> governorateNames;
  final Function(String) onGovernorateSelected;

  const GovernorateSearchDialog({
    super.key,
    required this.governorates,
    required this.governorateNames,
    required this.onGovernorateSelected,
  });

  @override
  State<GovernorateSearchDialog> createState() =>
      _GovernorateSearchDialogState();
}

class _GovernorateSearchDialogState extends State<GovernorateSearchDialog> {
  TextEditingController searchController = TextEditingController();
  List<String> filteredGovernorates = [];

  @override
  void initState() {
    super.initState();
    filteredGovernorates = widget.governorates;
  }

  // دالة البحث والتصفية
  void _filterGovernorates(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredGovernorates = widget.governorates;
      } else {
        filteredGovernorates = widget.governorates.where((governorate) {
          String arabicName =
              widget.governorateNames[governorate] ?? governorate;
          return arabicName.toLowerCase().contains(query.toLowerCase()) ||
              governorate.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF4ECDC4),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const FaIcon(
                    FontAwesomeIcons.magnifyingGlass,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'اختر المحافظة',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const FaIcon(
                      FontAwesomeIcons.xmark,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: searchController,
                onChanged: _filterGovernorates,
                style: GoogleFonts.ibmPlexSansArabic(),
                decoration: InputDecoration(
                  hintText: 'ابحث عن محافظة...',
                  hintStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.grey),
                  prefixIcon: const FaIcon(FontAwesomeIcons.magnifyingGlass),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFF4ECDC4)),
                  ),
                ),
              ),
            ),
            // Governorates List
            Expanded(
              child: ListView.builder(
                itemCount: filteredGovernorates.length,
                itemBuilder: (context, index) {
                  String governorate = filteredGovernorates[index];
                  String arabicName =
                      widget.governorateNames[governorate] ?? governorate;
                  return ListTile(
                    leading: const FaIcon(
                      FontAwesomeIcons.locationDot,
                      color: Color(0xFF4ECDC4),
                    ),
                    title: Text(
                      arabicName,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      governorate,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    onTap: () {
                      widget.onGovernorateSelected(governorate);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
