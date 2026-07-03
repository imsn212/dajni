// pages/add_item_page.dart
import '../../../isar_database/cycles/models/cycle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_holo_date_picker/flutter_holo_date_picker.dart';

import 'models/inventory_item.dart';
import 'database/database_inventory.dart';
import 'package:dajn/isar_database/isar_service.dart';

class AddItemPage extends StatefulWidget {
  final InventoryItem? item;

  const AddItemPage({super.key, this.item});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _notesController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final _customUnitController = TextEditingController();
  final _dateController = TextEditingController();
  final _priceController = TextEditingController();
  final _supplierNameController = TextEditingController();
  final _supplierPhoneController = TextEditingController();
  final _storageLocationController = TextEditingController();
  final _receiverNameController = TextEditingController(); // جديد: اسم المستلم

  String? _selectedCategory;
  bool _isCustomCategory = false;
  String? _selectedUnit;
  bool _isCustomUnit = false;
  DateTime? _selectedDate;
  List<Cycle> _cycles = []; // جديد: قائمة الدورات
  int? _selectedCycleId; // جديد: الدورة المختارة

  final List<String> _categories = [
    'كتاكيت',
    'علف',
    'أدوات',
    'أدوية',
    'تحصينات',
    'أخرى',
  ];
  final List<String> _units = [
    'كتكوت',
    'قطعة',
    'كيلو',
    'طن',
    'لتر',
    'علبة',
    'كرتونة',
    'شيكارة',
    'متر',
    'أخرى',
  ];
  final Map<String, String> _defaultUnits = {
    'كتاكيت': 'كتكوت',
    'علف': 'شيكارة',
    'أدوات': 'قطعة',
    'أدوية': 'علبة',
    'تحصينات': 'علبة',
  };

  @override
  void initState() {
    super.initState();
    _loadCycles();
    if (widget.item != null) {
      final item = widget.item!;
      _nameController.text = item.name;
      _quantityController.text = item.quantity.toString();
      _notesController.text = item.notes ?? '';
      _selectedDate = item.dateAdded;
      _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      _priceController.text = item.price?.toString() ?? '';
      _supplierNameController.text = item.supplierName ?? '';
      _supplierPhoneController.text = item.supplierPhone ?? '';
      _storageLocationController.text = item.storageLocation ?? '';
      _receiverNameController.text = item.receiverName ?? '';
      _selectedCycleId = item.targetCycleId;

      if (_categories.contains(item.category)) {
        _selectedCategory = item.category;
      } else {
        _selectedCategory = 'أخرى';
        _isCustomCategory = true;
        _customCategoryController.text = item.category;
      }

      if (_units.contains(item.unit)) {
        _selectedUnit = item.unit;
      } else {
        _selectedUnit = 'أخرى';
        _isCustomUnit = true;
        _customUnitController.text = item.unit;
      }
    } else {
      _selectedCategory = _categories.first;
      _selectedUnit = _defaultUnits[_selectedCategory] ?? _units.first;
    }
  }

  /// تحميل قائمة الدورات من IsarService لربط العنصر بدورة محددة
  Future<void> _loadCycles() async {
    final cycles = await IsarService().getAllCycles();
    setState(() {
      _cycles = cycles;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (Rect bounds) {
                return const LinearGradient(
                  colors: [Color(0xFFE53935), Color(0xFFC62828)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds);
              },
              child: const Icon(Icons.add_circle, size: 28),
            ),
            const SizedBox(width: 10),
            ShaderMask(
              shaderCallback: (Rect bounds) {
                return const LinearGradient(
                  colors: [Color(0xFFE53935), Color(0xFFC62828)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds);
              },
              child: Text(
                widget.item == null ? 'إضافة عنصر جديد' : 'تعديل المادة',
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSelectionField(
                    'الفئة',
                    _selectedCategory,
                    _categories,
                    getCategoryIcon,
                    (value) {
                      setState(() {
                        _selectedCategory = value;
                        _isCustomCategory = value == 'أخرى';
                        if (!_isCustomCategory &&
                            _defaultUnits.containsKey(value)) {
                          _selectedUnit = _defaultUnits[value];
                        }
                      });
                    },
                  ),
                  if (_isCustomCategory) ...[
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      _customCategoryController,
                      'اسم الفئة المخصصة',
                      Icons.edit,
                      'من فضلك أدخل اسم الفئة',
                    ),
                  ],
                  const SizedBox(height: 16),
                  _buildTextFormField(
                    _nameController,
                    'اسم المادة (اختياري)',
                    Icons.inventory,
                    'اسم المادة',
                    isOptional: true,
                  ),
                  const SizedBox(height: 16),
                  _buildQuantityAndUnitFields(),
                  const SizedBox(height: 16),
                  _buildTextFormField(
                    _priceController,
                    'السعر (اختياري)',
                    Icons.monetization_on,
                    'السعر',
                    isOptional: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCycleDropdown(), // جديد: قائمة الدورات
                  const SizedBox(height: 16),
                  _buildTextFormField(
                    _receiverNameController,
                    'اسم المستلم (اختياري)',
                    Icons.person_pin,
                    'اسم المستلم',
                    isOptional: true,
                  ), // جديد: اسم المستلم
                  const SizedBox(height: 16),
                  _buildTextFormField(
                    _storageLocationController,
                    'مكان التخزين (اختياري)',
                    Icons.store,
                    'مكان التخزين',
                    isOptional: true,
                  ),
                  const SizedBox(height: 16),
                  _buildTextFormField(
                    _supplierNameController,
                    'اسم المورد (اختياري)',
                    Icons.person,
                    'اسم المورد',
                    isOptional: true,
                  ),
                  const SizedBox(height: 16),
                  _buildTextFormField(
                    _supplierPhoneController,
                    'رقم هاتف المورد (اختياري)',
                    Icons.phone,
                    'رقم هاتف المورد',
                    isOptional: true,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  _buildNotesField(),
                  const SizedBox(height: 16),
                  _buildDateField(),
                  const SizedBox(height: 32),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCycleDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedCycleId,
      hint: Text(
        'اختر الدورة المستهدفة (اختياري)',
        style: GoogleFonts.ibmPlexSansArabic(color: Colors.blueGrey[800]),
      ),
      items: _cycles.map((Cycle cycle) {
        return DropdownMenuItem<int>(
          value: cycle.id,
          child: Text(cycle.name, style: GoogleFonts.ibmPlexSansArabic(color: Colors.red)),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCycleId = value;
        });
      },
      decoration: InputDecoration(
        labelText: 'الدورة المستهدفة (اختياري)',
        prefixIcon: Icon(Icons.sync_alt, color: Colors.blueGrey[800]),
        labelStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.blueGrey[800]),
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blueGrey),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blueGrey),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  /// حفظ العنصر (إضافة جديد أو تحديث موجود)
  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      final category = _isCustomCategory
          ? _customCategoryController.text
          : _selectedCategory!;
      final unit = _isCustomUnit ? _customUnitController.text : _selectedUnit!;
      final name = _nameController.text.isEmpty
          ? category
          : _nameController.text;
      final date = _selectedDate ?? DateTime.now();

      final item = InventoryItem(
        id: widget.item?.id,
        name: name,
        category: category,
        quantity: double.parse(_quantityController.text),
        unit: unit,
        dateAdded: date,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        price: _priceController.text.isEmpty
            ? null
            : double.tryParse(_priceController.text),
        supplierName: _supplierNameController.text.isEmpty
            ? null
            : _supplierNameController.text,
        supplierPhone: _supplierPhoneController.text.isEmpty
            ? null
            : _supplierPhoneController.text,
        storageLocation: _storageLocationController.text.isEmpty
            ? null
            : _storageLocationController.text,
        receiverName: _receiverNameController.text.isEmpty
            ? null
            : _receiverNameController.text,
        targetCycleId: _selectedCycleId,
      );

      final dbHelper = DatabaseInventory.instance;
      if (widget.item == null) {
        await dbHelper.addItem(item);
      } else {
        await dbHelper.updateItem(item);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم ${widget.item == null ? 'إضافة' : 'تحديث'} ${item.name} بنجاح',
          ),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    _customCategoryController.dispose();
    _customUnitController.dispose();
    _dateController.dispose();
    _priceController.dispose();
    _supplierNameController.dispose();
    _supplierPhoneController.dispose();
    _storageLocationController.dispose();
    _receiverNameController.dispose();
    super.dispose();
  }

  TextFormField _buildTextFormField(
    TextEditingController controller,
    String label,
    IconData icon,
    String validationMsg, {
    bool isOptional = false,
    TextInputType? keyboardType,
  }) {
    String dynamicLabel = label;
    if (_selectedCategory != null && label.contains('المورد')) {
      dynamicLabel = label.replaceFirst('المورد', 'مورد الـ$_selectedCategory');
    } else if (_selectedCategory != null && label.contains('التخزين')) {
      dynamicLabel = label.replaceFirst(
        'التخزين',
        'تخزين الـ$_selectedCategory',
      );
    }

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.ibmPlexSansArabic(color: Colors.red),
      decoration: InputDecoration(
        labelText: dynamicLabel,
        prefixIcon: Icon(icon, color: Colors.blueGrey[800]),
        labelStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.blueGrey[800]),
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blueGrey),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blueGrey),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
      ),
      validator: (value) {
        if (!isOptional && (value == null || value.isEmpty)) {
          return 'من فضلك أدخل $validationMsg';
        }
        return null;
      },
    );
  }

  IconData getCategoryIcon(String? category) {
    switch (category) {
      case 'كتاكيت':
        return Icons.egg;
      case 'علف':
        return Icons.grass;
      case 'أدوات':
        return Icons.build;
      case 'أدوية':
        return Icons.medical_services;
      case 'تحصينات':
        return Icons.vaccines;
      default:
        return Icons.category;
    }
  }

  Widget _buildSelectionField(
    String label,
    String? selectedValue,
    List<String> items,
    IconData? Function(String?) iconGetter,
    Function(String) onSelect,
  ) {
    return TextFormField(
      readOnly: true,
      onTap: () {
        if (label == 'الفئة') {
          _showCategoryListModal(
            label,
            items,
            selectedValue,
            iconGetter,
            onSelect,
          );
        } else {
          _showUnitListModal(label, items, selectedValue, onSelect);
        }
      },
      controller: TextEditingController(text: selectedValue),
      style: GoogleFonts.ibmPlexSansArabic(color: Colors.red),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: iconGetter(selectedValue) != null
            ? Icon(iconGetter(selectedValue), color: Colors.blueGrey[800])
            : null,
        suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.blueGrey),
        labelStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.blueGrey[800]),
        border: const OutlineInputBorder(),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blueGrey),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'من فضلك اختر $label';
        }
        return null;
      },
    );
  }

  void _showCategoryListModal(
    String title,
    List<String> items,
    String? selectedValue,
    IconData? Function(String?) iconGetter,
    Function(String) onSelect,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext bc) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'اختر $title',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
              const Divider(thickness: 1, height: 1),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = item == selectedValue;
                    final itemIcon = iconGetter(item);
                    return InkWell(
                      onTap: () {
                        onSelect(item);
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.red.withOpacity(0.1)
                              : Colors.white,
                          border: Border.all(
                            color: isSelected
                                ? Colors.red
                                : Colors.blueGrey.shade200,
                            width: isSelected ? 2.0 : 1.0,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (itemIcon != null)
                              Icon(
                                itemIcon,
                                color: isSelected
                                    ? Colors.red
                                    : Colors.blueGrey,
                                size: 30,
                              ),
                            const SizedBox(width: 16),
                            Text(
                              item,
                              style: GoogleFonts.ibmPlexSansArabic(
                                color: isSelected
                                    ? Colors.red.shade900
                                    : Colors.black,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUnitListModal(
    String title,
    List<String> items,
    String? selectedValue,
    Function(String) onSelect,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext bc) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'اختر $title',
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ),
              const Divider(thickness: 1, height: 1),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = item == selectedValue;
                    return InkWell(
                      onTap: () {
                        onSelect(item);
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.red.withOpacity(0.1)
                              : Colors.white,
                          border: Border.all(
                            color: isSelected
                                ? Colors.red
                                : Colors.blueGrey.shade200,
                            width: isSelected ? 2.0 : 1.0,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            item,
                            style: GoogleFonts.ibmPlexSansArabic(
                              color: isSelected
                                  ? Colors.red.shade900
                                  : Colors.black,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Row _buildQuantityAndUnitFields() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            style: GoogleFonts.ibmPlexSansArabic(color: Colors.red),
            decoration: InputDecoration(
              labelText: 'الكمية',
              prefixIcon: const Icon(Icons.numbers),
              labelStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.blueGrey[800]),
              border: const OutlineInputBorder(),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.red),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'أدخل الكمية';
              if (double.tryParse(value) == null) return 'أدخل رقم صحيح';
              return null;
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildSelectionField(
            'الوحدة',
            _selectedUnit,
            _units,
            (unit) => null,
            (value) {
              setState(() {
                _selectedUnit = value;
                _isCustomUnit = value == 'أخرى';
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return TextFormField(
      controller: _notesController,
      maxLines: 3,
      style: GoogleFonts.ibmPlexSansArabic(color: Colors.red),
      decoration: InputDecoration(
        labelText: 'ملاحظات (اختياري)',
        hintText: 'أي تفاصيل إضافية',
        hintStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.grey),
        prefixIcon: const Icon(Icons.note),
        labelStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.blueGrey[800]),
        border: const OutlineInputBorder(),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _dateController,
      readOnly: true,
      onTap: () async {
        final date = await DatePicker.showSimpleDatePicker(
          context,
          initialDate: _selectedDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
          dateFormat: "yyyy-MM-dd",
          locale: DateTimePickerLocale.ar,
          looping: true,
        );
        if (date != null) {
          setState(() {
            _selectedDate = date;
            _dateController.text = DateFormat('yyyy-MM-dd').format(date);
          });
        }
      },
      style: GoogleFonts.ibmPlexSansArabic(color: Colors.red),
      decoration: InputDecoration(
        labelText: 'تاريخ الاستلام (اختياري)',
        prefixIcon: Icon(Icons.calendar_today, color: Colors.blueGrey[800]),
        labelStyle: GoogleFonts.ibmPlexSansArabic(color: Colors.blueGrey[800]),
        border: const OutlineInputBorder(),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blueGrey),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  Row _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _saveItem,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 5,
            ),
            child: Text(
              widget.item == null ? 'إضافة' : 'تحديث',
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'إلغاء',
              style: GoogleFonts.ibmPlexSansArabic(
                fontSize: 18,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
