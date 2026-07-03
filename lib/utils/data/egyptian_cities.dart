// lib/data/egyptian_cities.dart

/// مراكز/مدن كل محافظة مصرية
final Map<String, List<String>> governorateCities = {
  'Cairo': [
    'Cairo',
    'Helwan',
    'New Cairo',
    'Maadi',
    'Zamalek'
  ],
  'Alexandria': [
    'Alexandria',
    'Borg El Arab',
    'Agami',
    'Montaza',
    'Sidi Gaber'
  ],
  'Giza': [
    'Giza',
    '6th of October',
    'Sheikh Zayed',
    'Dokki',
    'Pyramids',
    'Abu Rawash',
    'Kerdasa'
  ],
  'Qalyubia': [
    'Benha',
    'Shubra El Kheima',
    'Qaha',
    'Toukh',
    'Khosous'
  ],
  'Beheira': [
    'Damanhour',
    'Abu Al Matamir',
    'Itay El Barud',
    'Kafr El Dawar',
    'Rashid'
  ],
  'Dakahlia': [
    'Mansoura',
    'Mit Ghamr',
    'Talkha',
    'Dekernes',
    'Belqas'
  ],
  'Gharbia': [
    'Tanta',
    'El Mahalla El Kubra',
    'Kafr El Zayat',
    'Zefta',
    'Samannoud'
  ],
  'Sharqia': [
    'Zagazig',
    'Belbis',
    '10th of Ramadan',
    'Abu Kabir',
    'Faqous'
  ],
  'Menoufia': [
    'Shibin El Kom',
    'Menouf',
    'Ashmoun',
    'Quesna',
    'Bagour'
  ],
  'Kafr El Sheikh': [
    'Kafr El Sheikh',
    'Desouk',
    'Fuwwah',
    'Qallin',
    'Sidi Salem'
  ],
  'Port Said': [
    'Port Said',
    'Port Fouad'
  ],
  'Suez': [
    'Suez',
    'Ain Sokhna'
  ],
  'Ismailia': [
    'Ismailia',
    'Fayed',
    'Qantara'
  ],
  'Damietta': [
    'Damietta',
    'New Damietta',
    'Kafr Saad',
    'Faraskour'
  ],
  'North Sinai': [
    'Arish',
    'Sheikh Zuweid',
    'Rafah',
    'Bir al-Abd'
  ],
  'South Sinai': [
    'Sharm El Sheikh',
    'Dahab',
    'Nuweiba',
    'Taba',
    'Saint Catherine'
  ],
  'Red Sea': [
    'Hurghada',
    'Safaga',
    'Quseer',
    'Marsa Alam',
    'Shalatin'
  ],
  'Luxor': [
    'Luxor',
    'Esna',
    'Armant'
  ],
  'Aswan': [
    'Aswan',
    'Kom Ombo',
    'Edfu',
    'Abu Simbel'
  ],
  'Qena': [
    'Qena',
    'Nag Hammadi',
    'Qus',
    'Farshut'
  ],
  'Sohag': [
    'Sohag',
    'Akhmim',
    'Girga',
    'Balyana'
  ],
  'Asyut': [
    'Asyut',
    'Abnub',
    'Manfalut',
    'Qusiya'
  ],
  'Minya': [
    'Minya',
    'Mallawi',
    'Samalut',
    'Maghagha'
  ],
  'Beni Suef': [
    'Beni Suef',
    'Wasta',
    'Nasser',
    'Ihnasya'
  ],
  'Fayyum': [
    'Fayyum',
    'Tamiya',
    'Snores',
    'Ibsheway'
  ],
  'New Valley': [
    'Kharga',
    'Dakhla',
    'Farafra',
    'Bahariya'
  ],
  'Matrouh': [
    'Marsa Matrouh',
    'Alamein',
    'Dabaa',
    'Siwa'
  ]
};

/// أسماء المدن/المراكز باللغة العربية
final Map<String, String> cityNamesArabic = {
  // القاهرة
  'Cairo': 'القاهرة',
  'Helwan': 'حلوان',
  'New Cairo': 'القاهرة الجديدة',
  'Maadi': 'المعادي',
  'Zamalek': 'الزمالك',
  // الإسكندرية
  'Alexandria': 'الإسكندرية',
  'Borg El Arab': 'برج العرب',
  'Agami': 'العجمي',
  'Montaza': 'المنتزه',
  'Sidi Gaber': 'سيدي جابر',
  // الجيزة
  'Giza': 'الجيزة',
  '6th of October': 'السادس من أكتوبر',
  'Sheikh Zayed': 'الشيخ زايد',
  'Dokki': 'الدقي',
  'Pyramids': 'الأهرام',
  'Abu Rawash': 'أبو رواش',
  'Kerdasa': 'كرداسة',
  // البحيرة
  'Damanhour': 'دمنهور',
  'Abu Al Matamir': 'أبو المطامير',
  'Itay El Barud': 'إيتاي البارود',
  'Kafr El Dawar': 'كفر الدوار',
  'Rashid': 'رشيد',
  // القليوبية
  'Benha': 'بنها',
  'Shubra El Kheima': 'شبرا الخيمة',
  'Qaha': 'قها',
  'Toukh': 'طوخ',
  'Khosous': 'خوص',
  // الغربية
  'Tanta': 'طنطا',
  'El Mahalla El Kubra': 'المحلة الكبرى',
  'Kafr El Zayat': 'كفر الزيات',
  'Zefta': 'زفتى',
  'Samannoud': 'سمنود',
  // الشرقية
  'Zagazig': 'الزقازيق',
  'Belbis': 'بلبيس',
  '10th of Ramadan': 'العاشر من رمضان',
  'Abu Kabir': 'أبو كبير',
  'Faqous': 'فاقوس',
  // المنوفية
  'Shibin El Kom': 'شبين الكوم',
  'Menouf': 'منوف',
  'Ashmoun': 'أشمون',
  'Quesna': 'قويسنا',
  'Bagour': 'باجور',
  // كفر الشيخ
  'Kafr El Sheikh': 'كفر الشيخ',
  'Desouk': 'دسوق',
  'Fuwwah': 'فوه',
  'Qallin': 'قلين',
  'Sidi Salem': 'سيدي سالم',
  // بورسعيد
  'Port Said': 'بورسعيد',
  'Port Fouad': 'פורט فؤاد',
  // السويس
  'Suez': 'السويس',
  'Ain Sokhna': 'عين السخنة',
  // الإسماعيلية
  'Ismailia': 'الإسماعيلية',
  'Fayed': 'فايد',
  'Qantara': 'القنطرة',
  // دمياط
  'Damietta': 'دمياط',
  'New Damietta': 'دمياط الجديدة',
  'Kafr Saad': 'كفر سعد',
  'Faraskour': 'فراسكور',
  // شمال سيناء
  'Arish': 'العريش',
  'Sheikh Zuweid': 'الشيخ زويد',
  'Rafah': 'رفح',
  'Bir al-Abd': 'بئر العبد',
  // جنوب سيناء
  'Sharm El Sheikh': 'شرم الشيخ',
  'Dahab': 'دهب',
  'Nuweiba': 'نويبع',
  'Taba': 'طابا',
  'Saint Catherine': 'سانت كاترين',
  // البحر الأحمر
  'Hurghada': 'الغردقة',
  'Safaga': 'سفاجا',
  'Quseer': 'القصير',
  'Marsa Alam': 'مرسى علم',
  'Shalatin': 'شلاتين',
  // الأقصر
  'Luxor': 'الأقصر',
  'Esna': 'إسنا',
  'Armant': 'أرمنت',
  // أسوان
  'Aswan': 'أسوان',
  'Kom Ombo': 'كوم أمبو',
  'Edfu': 'إدفو',
  'Abu Simbel': 'أبو سمبل',
  // قنا
  'Qena': 'قنا',
  'Nag Hammadi': 'نجع حمادي',
  'Qus': 'قوص',
  'Farshut': 'فرشوط',
  // سوهاج
  'Sohag': 'سوهاج',
  'Akhmim': 'أخميم',
  'Girga': 'جرجا',
  'Balyana': 'بلينا',
  // أسيوط
  'Asyut': 'أسيوط',
  'Abnub': 'أبنوب',
  'Manfalut': 'منفلوط',
  'Qusiya': 'القوصية',
  // المنيا
  'Minya': 'المنيا',
  'Mallawi': 'ملوي',
  'Samalut': 'سمالوط',
  'Maghagha': 'مغاغة',
  // بني سويف
  'Beni Suef': 'بني سويف',
  'Wasta': 'الواسطى',
  'Nasser': 'ناصر',
  'Ihnasya': 'إهناسيا',
  // الفيوم
  'Fayyum': 'الفيوم',
  'Tamiya': 'طامية',
  'Snores': 'سنورس',
  'Ibsheway': 'إبشواي',
  // الوادي الجديد
  'Kharga': 'الخارجة',
  'Dakhla': 'الداخلة',
  'Farafra': 'الفرافرة',
  'Bahariya': 'الواحات',
  // مطروح
  'Marsa Matrouh': 'مرسى مطروح',
  'Alamein': 'العلمين',
  'Dabaa': 'الضبعة',
  'Siwa': 'سيوة',
  // الدقهلية
  'Mansoura': 'المنصورة',
  'Mit Ghamr': 'ميت غمر',
  'Talkha': 'طلخا',
  'Dekernes': 'المنزلة',
  'Belqas': 'بلقاس',
};

/// المدينة الرئيسية لكل محافظة (علشان نستخدمها لما نختار المحافظة بس)
final Map<String, String> mainCityPerGovernorate = {
  'Cairo': 'Cairo', // القاهرة - القاهرة
  'Giza': 'Giza', // الجيزة - الجيزة
  'Alexandria': 'Alexandria', // الإسكندرية - الإسكندرية
  'Qalyubia': 'Benha', // القليوبية - بنها
  'Dakahlia': 'Mansoura', // الدقهلية - المنصورة
  'Beheira': 'Damanhour', // البحيرة - دمنهور
  'Gharbia': 'Tanta', // الغربية - طنطا
  'Sharqia': 'Zagazig', // الشرقية - الزقازيق
  'Menoufia': 'Shibin El Kom', // المنوفية - شبين الكوم
  'Kafr El Sheikh': 'Kafr El Sheikh', // كفر الشيخ - كفر الشيخ
  'Damietta': 'Damietta', // دمياط - دمياط
  'Port Said': 'Port Said', // بورسعيد - بورسعيد
  'Ismailia': 'Ismailia', // الإسماعيلية - الإسماعيلية
  'Suez': 'Suez', // السويس - السويس
  'North Sinai': 'Arish', // شمال سيناء - العريش
  // جنوب سيناء - الطور: محتاجين نتأكد من الاسم الصح في API
  // ممكن يكون 'Toor', 'Al Toor', 'Tor', أو حتى 'Saint Catherine' لو مش لاقين الطور
  'South Sinai': 'Toor', // جنوب سيناء - الطور (لازم تتأكد من الاسم الصح في الـ API بتاعك)
  'Fayyum': 'Fayyum', // الفيوم - الفيوم
  'Beni Suef': 'Beni Suef', // بني سويف - بني سويف
  'Minya': 'Minya', // المنيا - المنيا
  'Asyut': 'Asyut', // أسيوط - أسيوط
  'New Valley': 'Kharga', // الوادي الجديد - الخارجة
  'Sohag': 'Sohag', // سوهاج - سوهاج
  'Qena': 'Qena', // قنا - قنا
  'Luxor': 'Luxor', // الأقصر - الأقصر
  'Aswan': 'Aswan', // أسوان - أسوان
  'Matrouh': 'Marsa Matrouh', // مطروح - مرسى مطروح
  'Red Sea': 'Hurghada', 
};
