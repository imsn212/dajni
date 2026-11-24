// lib/pages/weather/widgets/city_search_dialog.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CitySearchDialog extends StatefulWidget {
  final List<String> cities;
  final Map<String, String> cityNamesArabic;
  final String governorateName; // <-- إضافة هذا السطر
  final Function(String) onCitySelected;

  const CitySearchDialog({
    super.key,
    required this.cities,
    required this.cityNamesArabic,
    required this.governorateName, // <-- إضافة هذا السطر
    required this.onCitySelected,
  });

  @override
  State<CitySearchDialog> createState() => _CitySearchDialogState();
}

class _CitySearchDialogState extends State<CitySearchDialog> {
  TextEditingController searchController = TextEditingController();
  List<String> filteredCities = [];

  @override
  void initState() {
    super.initState();
    filteredCities = widget.cities;
  }

  // دالة البحث والتصفية
  void _filterCities(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredCities = widget.cities;
      } else {
        filteredCities = widget.cities.where((city) {
          String arabicName = widget.cityNamesArabic[city] ?? city;
          return arabicName.toLowerCase().contains(query.toLowerCase()) ||
              city.toLowerCase().contains(query.toLowerCase());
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
                  // تعديل هذا السطر لعرض اسم المحافظة
                  Text(
                    'اختر مدينة - ${widget.governorateName}',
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
                onChanged: _filterCities,
                style: GoogleFonts.ibmPlexSansArabic(),
                decoration: InputDecoration(
                  hintText: 'ابحث عن مدينة...',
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
            // Cities List
            Expanded(
              child: ListView.builder(
                itemCount: filteredCities.length,
                itemBuilder: (context, index) {
                  String city = filteredCities[index];
                  String arabicName = widget.cityNamesArabic[city] ?? city;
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
                      city,
                      style: GoogleFonts.ibmPlexSansArabic(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    onTap: () {
                      widget.onCitySelected(city);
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
