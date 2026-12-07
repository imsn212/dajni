# برومبت التطوير الشامل لمحاكي التهوية ودليل السلالات وإدخال البيانات (Ventilation Studio Pro Upgrade)

> **تعليمات للمنفّذ (AI Coding Agent):**
> أنت مهندس Flutter وخبير فيزياء تهوية عنابر الدواجن (Poultry House Environmental Engineering) ومطور Three.js. المطلوب منك تنفيذ ترقية شاملة واحترافية لوحدة **محاكي التهوية (`ventilation_studio` + `ventilation_3d`)**، و**دليل السلالات (`breed_guide.dart`)**، وتجربة **إدخال بيانات العنبر والتسكين (`barn_setup_page.dart` و`start_cycle_page.dart`)** في هذا المشروع، بحيث يتحول المحاكي من أداة عرض مبدئية إلى محاكي هندسي تفاعلي عالي الدقة يعتمد على معادلات شركات الدواجن العالمية ([Aviagen](https://ross-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross_Environmental_Management_in_the_Broiler_House.pdf)، [Cobb-Vantress](https://www.cobbgenetics.com/assets/Cobb-Files/2022-Cobb500-Broiler-Performance-Nutrition-Supplement.pdf)، [Hubbard](https://www.hubbardbreeders.com/hubbard-efficiency-plus)، ودليل CIGR/ASHRAE).
>
> **قواعد إلزامية أثناء التنفيذ:**
>
> 1. حافظ على التوافق التام مع قاعدة بيانات Isar الحالية (`barn_data.dart`, `ventilation_cycle.dart`, `cycle_day_temp.dart`)؛ أي حقول جديدة في النماذج يجب أن تكون اختيارية أو بقيم افتراضية آمنة بدون كسر البيانات المحفوظة.
>
> 2. حافظ على واجهة عربية RTL واضحة وسلسة الأداء (60fps في الـ 2D والـ 3D).
>
> 3. لا تترك أي أرقام وهمية أو معادلات تقريبية مخالفة للفيزياء؛ التزم بالمعادلات والجداول الموثّقة داخل هذا البرومبت بدقة.

## 1. النطاق والملفات المستهدفة في المشروع

* **محرك المحاكاة:**

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/engine/scenario.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/engine/lumped_solver.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/engine/field_solver.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/engine/standard_planner.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/engine/climate_engine.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/engine/bird_model.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/engine/barn_layout.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_calculator/thermal_math.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_calculator/ventilation_math.dart`

* **إدارة الحالة والواجهات:**

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/studio_controller.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/widgets/studio_page.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/widgets/scenario_controls.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/widgets/plan_view_painter.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/widgets/section_view_painter.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/widgets/barn3d_payload.dart`

  * `lib/pages/poultry_management/ventilation_program/ventilation_studio/widgets/palettes.dart`

* **مشهد الـ 3D:**

  * `ventilation_3d/barn3d_scene.js`

* **دليل السلالات وشاشات إدخال البيانات:**

  * `lib/pages/rates/breeds/breed_guide.dart`

  * `lib/pages/poultry_management/ventilation_program/views/barn_setup_page.dart`

  * `lib/pages/poultry_management/ventilation_program/views/start_cycle_page.dart`

## 2. مصفوفة المشاكل الحالية وطريقة حل كل مشكلة جذرياً

| \# | المشكلة المكتشفة في المحاكي الحالي | السبب الجذري في الكود | الحل المطلوب تنفيذه | 
| ----- | ----- | ----- | ----- | 
| 1 | عدم القدرة على تشغيل/إيقاف مروحة محددة باللمس أو التحكم الفردي في الشفاطات | `studio_controller.dart` يحتوي فقط على `setFanCount(int)` ولا توجد `toggleFan(int)` أو `onFanTap` في `plan_view_painter.dart` | إضافة `toggleFan(int index)` و`setFanSpeed(int index, double pct)` وتفعيل النقر المباشر على أي شفاط في المسقط والـ 3D + صف شرائح تفاعلية للشفاطات في شريط التحكم السريع | 
| 2 | عدم وجود تحكم دقيق في فتح وقفل الشباك بالزاوية (0°–90°) أو السنتيمتر | `toggleWindow()` يقفز `0% ← 50% ← 100%` فقط، ولا يوجد ربط هندسي بين زاوية الفتح $\theta$ ومساحة الشباك والضغط الساكن | تخزين `windowAngleDeg` (`0..90°`) أو حسابها متزامناً مع `windowOpen`، وإضافة BottomSheet عند النقر على أي شباك لضبط الزاوية بالدرجة والفتحة بالسم مع عرض المساحة المفتوحة $m^2$ وسرعة الدخول لحظياً | 
| 3 | التدفئة تظهر `0.0 kW` رغم أن حرارة العنبر `23.3°C` (أو `19.3°C`) والمطلوب `33.0°C` | في `lumped_solver.dart` يتم قَصّ `qHeat` بـ `maxAvailHeatW` للدفايات داخل `domainX0..domainX1` فقط؛ لو الدفايات غير مضافة أو خارج التحضين تصبح `0` بصمت | إضافة `requiredHeatKw` و`heatingDeficitKw` في `LumpedResult`؛ في الوضع القياسي يتم حساب وعرض التدفئة المطلوبة بوضوح، وإظهار شارة تحذير صريحة إذا كانت قدرة الدفايات المدخلة أقل من المطلوب | 
| 4 | الحرارة المحسوسة (`21.0°C`) أعلى من الحرارة الجافة (`19.3°C`) في الجو البارد | في `thermal_math.dart` معادلة `rhEffect = (humidity - 50) / 10` ترفع الحرارة المحسوسة حتى في البرد، وعتبة `windChill` ثابتة عند `0.3 م/ث` لكل الأعمار | تعديل `getEffectiveTemp` ليقتصر تأثير الرطوبة الموجب على الأجواء الدافئة (`T > 24°C`)، وتغيير عتبة `windChill` لتكون معتمدة على العمر (`0.15 م/ث` للأسبوع الأول، `0.20` للثاني، `0.30` لما بعده) | 
| 5 | المقطع العرضي (`section_view_painter.dart`) ثابت لا يتغير بتحريك `sectionX` ويُرسم فيه سقوط هواء خاطئ | `hasLeftOpen / hasRightOpen` يفحص وجود *أي* شباك في العنبر كله، والضلفة بزاوية ثابتة، وشرط السقوط `throwM < W*0.5` حاد وبدائي | ربط المقطع بـ `sectionX` الفعلي (عرض الشباك المفتوح المقابل للمقطع بزاويته الحقيقية أو توضيح عدم وجود شباك مفتوح في هذا المقطع)، وحساب مسار الهواء ونقطة السقوط الفيزيائية عبر رقم أرخميدس $Ar$ | 
| 6 | غياب عرض المناطق الميتة (Dead Zones) وغياب مؤشر `ACH` في بطاقات KPI والمقارنة | `ClimateField` لا يحسب `deadZoneMask`، ومؤشر `ach` محسوب في `lumped_solver.dart` لكنه غير معروض في `_KpiGrid` أو `compare()` | حساب `deadZoneMask` و`deadZonePercent` و`draftZonePercent` في `field_solver.dart`، وإضافة طبقة `StudioLayer.deadZones` في المسقط والـ 3D، وإظهار `ACH` (مرة/ساعة) بوضوح في KPI والمقارنة | 
| 7 | معادلة التايمر والشبابيك في `standard_planner.dart` غير مطابقة للمعيار العالمي | عند `onSec < 60` يرفع الدورة إلى `600 ث` (`90/540 ث`)، ويحسب `aReq` بدون خصم فقد الضغط الساكن من سعة الشفاط فتفتح الشبابيك بنسبة `100%` | تثبيت دورة التايمر القياسية للتهوية الدنيا على **300 ثانية (5 دقائق)** بحد أدنى `30 ث` تشغيل ([Aviagen Environmental Management](https://ross-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross_Environmental_Management_in_the_Broiler_House.pdf))، وحساب فتحة الشباك القياسية بالزاوية والـ **سم** (`3–5 سم` كحد أدنى للتهوية الدنيا) مع خصم فقد الضغط الساكن | 
| 8 | الرسم البياني في `خطة 24 س` لا يتغير بوضوح وجدول الـ 24 ساعة يظهر في سطر واحد `00-23` | `planRows` لا يُعاد حسابه فور تعديل `تشغيلي`، ومنحنى `actResult.ti` ينطبق على `stdResult.ti`، ودمج الجدول يفحص `fans/pad/timerEnabled` فقط | تحديث `planRows` تلقائياً مع أي تغيير في `تشغيلي`، ورسم منحنى `تشغيلي` بخط متقطع واضح مع أزرار تبديل (حرارة / رطوبة / CO2 / تدفئة kW) وTooltip، وتقسيم الجدول عند تغيّر التايمر (`≥ 10ث`) أو فتحة الشباك (`≥ 10%`) أو التدفئة (`≥ 5 kW`) | 
| 9 | مشهد الـ 3D (`barn3d_scene.js`) لا يُظهر مسار صعود/سقوط الهواء ولا ستارة التحضين ولا التفاعل | الجسيمات تتحرك أفقياً فقط (`vx, vy`) بدون `vz`، ولا توجد ستارة تحضين أو Raycaster للنقر على المعدات | إضافة حركة رأسية `vz` تحاكي مسار الـ Jet على السقف ونقطة السقوط، ورسم ستارة التحضين الشفافة عند `domainX0 / domainX1`، وتلوين المناطق الميتة، وإضافة تفاعل النقر على الشفاطات والشبابيك | 
| 10 | تجربة إدخال بيانات العنبر والتسكين بدائية ومرهقة (`barn_setup_page.dart`, `start_cycle_page.dart`) | حقول نصية كثيرة يدوية بدون قوالب جاهزة أو حساب تلقائي للكثافة أو معاينة حية تفاعلية | إعادة تصميم الشاشتين بقوالب جاهزة للعنابر المصرية، واختيار المعدات بالبطاقات والـ Stepper، ومعاينة حية مصغرة للعنبر، وحساب تلقائي لكثافة التسكين وطول منطقة التحضين المقترح | 

## 3. المعادلات الفيزيائية والهندسية المعتمدة عالمياً (للتنفيذ المباشر في المحرك)

جميع المعادلات التالية مستندة إلى معايير [Aviagen Environmental Management](https://ross-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross_Environmental_Management_in_the_Broiler_House.pdf)، و[Aviagen Minimum Ventilation Rates (2018)](https://aviagen.com/assets/Tech_Center/Broiler_Breeder_Tech_Articles/English/AviagenBrief-VentilationRates-2018-EN.pdf)، و[Aviagen Minimum Ventilation Poster](https://aviagen.com/assets/Tech_Center/BB_Resources_Tools/Poster-MinVentilation-Broilers-EN.pdf)، ودليل CIGR/ASHRAE:

### 3.1 هندسة فتحة الشباك بالزاوية ($\theta$) وحساب المساحة الفعالة

لكل شباك $i$ عرضه $W_i$ (متر) وارتفاع ضلفته $H_i$ (متر) ومفتوح بزاوية $\theta_i \in [0^\circ, 90^\circ]$:

1. **ارتفاع الفتحة الفعّال (الفتحة العمودية بالسم والمتر):**

   * لشباك قلاب علوي/سفلي (Baffled Inlet):
     

     $$
     h_{eff,i} = H_i \cdot \sin(\theta_i)
     $$

     
     (ولحساب فتحة الحافة الهندسية للضلفة بالسم للعرض للمستخدم: $d_{cm,i} = 100 \cdot H_i \cdot \sin(\theta_i)$، وعكسياً عند إدخال الفتحة بالسم: $\theta_i = \arcsin\left(\text{clamp}\left(\frac{d_{cm,i}}{100 \cdot H_i}, 0, 1\right)\right)$).

2. **المساحة المفتوحة للشباك الواحد والمساحة الكلية:**
   

   $$
   A_{win,i} = W_i \cdot h_{eff,i} \cdot k_{baffle}
   $$

   
   حيث $k_{baffle} = 1.0$ للشبابيك ذات الجوانب الموجهة (Side-shrouded inlets) و$1.10$ للشبابيك غير الموجهة الجوانب.
   

   $$
   A_{win,total} = \sum_{i=1}^{N_{open}} A_{win,i}, \qquad A_{total} = A_{win,total} + A_{pad,open} + A_{leak}
   $$

3. **مثال تحقق رقمي (يجب أن يحققه المحرك بدقة):**

   * لو العنبر به `20 شباك` أبعاد كل شباك `1.0 م × 0.5 م`، وفتح المستخدم `10 شبابيك` فقط بزاوية `45°`:

     * $h_{eff} = 0.5 \times \sin(45^\circ) = 0.3536\text{ م}$ (`35.4 سم`).

     * مساحة الشباك الواحد $= 1.0 \times 0.3536 = 0.3536\text{ م}^2$.

     * إجمالي المساحة المفتوحة لـ 10 شبابيك $= 3.536\text{ م}^2$ (+ مساحة التسريب $A_{leak}$).

     * لو شغال شفاط واحد بقدرة فعلية $Q = 36{,}000\text{ م}^3/\text{س} = 10.0\text{ م}^3/\text{ث}$ عند كثافة هواء $\rho = 1.2\text{ كجم/م}^3$ ومعامل تصرف $C_d = 0.62$:
       

       $$
       \Delta P = \frac{\rho}{2} \left(\frac{Q}{C_d \cdot A_{total}}\right)^2 \approx \frac{1.2}{2} \left(\frac{10.0}{0.62 \times 3.536}\right)^2 \approx 12.5\text{ Pa}
       $$

       $$
       V_{jet} = \sqrt{\frac{2 \Delta P}{\rho}} \approx 4.56\text{ م/ث}
       $$

     * ولو المستخدم قلّل الزاوية إلى `15°` لنفس الـ 10 شبابيك: يصبح $h_{eff} = 12.9\text{ سم}$ والمساحة $= 1.29\text{ م}^2$، فيرتفع الضغط الساكن تلقائياً وتزداد سرعة الدخول وتنخفض سعة الشفاط الفعلية طبقاً لمنحنى الشفاط!

### 3.2 حل نقطة التشغيل (Fan Curve vs. Inlet Orifice Equation)

في `lumped_solver.dart` يتم حل $\Delta P$ بالتنصيف (Bisection على المجال `[0..75 Pa]`) بحيث يتساوى مجموع تصرف الشفاطات الشغالة مع تصرف الفتحات:

* **منحنى تصرف الشفاط تحت الضغط الساكن** (مبني على منحنيات [Aviagen](https://ross-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross_Environmental_Management_in_the_Broiler_House.pdf) صـ 25، حيث يحافظ الشفاط الجيد على `Airflow Ratio ≈ 0.70–0.80` عند `25 Pa`):
  

  $$
  Q_{fan,k}(\Delta P) = Q_{0,k} \cdot \eta_{fan} \cdot s_k \cdot \max\!\left(0.08,\; 1 - 0.55 \left(\frac{\Delta P}{50.0}\right)^{1.3}\right)
  $$

  
  حيث $s_k \in [0.2, 1.0]$ سرعة الشفاط (إذا كان مزوداً بـ VFD، وافتراضياً `1.0`).

* **معادلة التدفق عبر الفتحات (Orifice Equation):**
  

  $$
  Q_{inlet}(\Delta P) = C_d \cdot A_{total} \cdot \sqrt{\frac{2 \Delta P}{\rho_{out}}}, \qquad C_d = 0.62
  $$

* **سرعة دخول الهواء من الشباك (Inlet Jet Velocity):**
  

  $$
  V_{jet} = \sqrt{\frac{2 \Delta P}{\rho_{out}}}
  $$

  * **النطاق القياسي للتهوية الدنيا (Aviagen):** $\Delta P \in [17.5, 30.0]\text{ Pa}$، و$V_{jet} \in [4.5, 6.0]\text{ م/ث}$، مع فتح الشبابيك المستخدمة بمسافة لا تقل عن `3–5 سم` لضمان عدم اختناق الجيت.

### 3.3 رمية الهواء ونقطة سقوط الهواء (Jet Throw & Drop Point — Archimedes Number)

استبدل المعادلة الخطية البسيطة `throwM = 0.6 * deltaP` بنموذج **رقم أرخميدس المعدّل (**$Ar$**)** الذي يجمع بين قوة الاندفاع (Momentum) وثقل الهواء البارد (Thermal Buoyancy):

1. **حساب رقم أرخميدس للتيار الداخل:**
   

   $$
   \Delta T = \max(0.5,\; T_{in} - T_{out}), \qquad Ar = \frac{g \cdot h_{eff} \cdot \Delta T}{(T_{in} + 273.15) \cdot \max(0.25,\; V_{jet}^2)}
   $$

   
   حيث $g = 9.81\text{ م/ث}^2$ و$h_{eff}$ متوسط ارتفاع فتحة الشبابيك المفتوحة (متر).

2. **حساب مدى الرمية ونقطة السقوط الفعلية (**$X_{drop}$ **بالمتر من الجدار):**

   * في حالة التهوية السالبة (Minimum / Transitional):

     * **المسافة الأفقية القصوى للالتصاق بالسقف (Coanda Throw):**
       

       $$
       X_{throw} = \min\!\left(W,\; 0.55 \cdot V_{jet} \cdot \sqrt{\frac{h_{eff}}{0.012 + Ar}}\right)
       $$

     * **حالة السقوط المبكر (Cold Drop):** إذا كان $Ar > 0.022$ أو $X_{throw} < 0.45 \cdot W$:
       يسقط الهواء البارد على الطيور عند مسافة:
       

       $$
       X_{drop} = X_{throw}.\text{clamp}(0.8,\; 0.90 \cdot W)
       $$

     * **حالة الاختلاط المثالي:** إذا كان $0.45 \cdot W \le X_{throw} \le 0.65 \cdot W$ و$Ar \le 0.022$:
       يصل التياران المتقابلان لمنتصف السقف ($W/2$) ويختلطان بالهواء الدافئ قبل النزول اللطيف بدون تيار بارد.

     * **حالة التصادم الزائد (Overshoot):** إذا كان $X_{throw} > 0.85 \cdot W$ (ضغط زائد > 35 Pa أو فتح جانب واحد فقط): يرتطم التيار بالجدار المقابل أو بالتيار المقابل بقوة ويسقط في المنتصف/الجدار المقابل.

3. **حفظ القيم في `LumpedResult`:**
   أضف الحقول: `archimedesNumber`, `dropPointM`, `jetStatus` (`ideal`, `earlyDrop`, `overshoot`, `stagnant`), `openWindowAreaM2`, `avgWindowAngleDeg`, `avgWindowOpenCm`.

### 3.4 معدل تغيير الهواء (ACH) والمناطق الميتة (Dead Zones)

* **حساب ACH وزمن التبديل على الحجم النشط (منطقة التحضين لو مفعّلة، وإلا العنبر كامل):**
  

  $$
  ACH = \frac{Q_{avg,m^3/h}}{V_{active}}, \qquad t_{exchange,min} = \frac{60.0}{\max(0.01, ACH)}
  $$

  * مرجعية: في التهوية النفقية الكاملة يكون $t_{exchange} \le 1.0\text{ دقيقة}$ ($ACH \ge 60$) حسب [Aviagen](https://ross-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross_Environmental_Management_in_the_Broiler_House.pdf).

* **كشف المناطق الميتة (`deadZoneMask`) في `field_solver.dart`:**

  * عرّف عتبة الركود حسب وضع التهوية:

    * في التهوية الدنيا: خلية ميتة إذا كانت `vBird[c] < 0.04 م/ث` أو كان التبادل الموضعي للهواء أقل من `20%` من متوسط العنبر مع ارتفاع `RH > 75%`.

    * في التهوية الانتقالية/النفقية: خلية ميتة إذا كانت `vBird[c] < 0.15 م/ث` (أو `< 0.30 م/ث` في النفقية الكاملة).

  * احسب في `ClimateField`:

    * `Uint8List deadZoneMask` (`1` = منطقة ميتة، `0` = طبيعي).

    * `double deadZonePercent` (نسبة الخلايا الميتة من إجمالي خلايا النطاق النشط).

    * `double draftZonePercent` (نسبة خلايا التيار البارد الهابط).

### 3.5 التوازن الحراري، عجز التدفئة، والحرارة المحسوسة (`thermal_math.dart` + `lumped_solver.dart`)

1. **إصلاح `ThermalMath.getEffectiveTemp` في `thermal_math.dart`:**

   * **تأثير الرطوبة:** يظهر تأثيره في رفع الحرارة المحسوسة فقط عندما تكون الحرارة الجافة دافئة (`T > 24°C`) حيث يعيق التبخر التنفسي، وبمعامل تدريجي:

     ```
     double rhEffect = 0.0;
     if (actualTemp > 24.0) {
       final warmScale = ((actualTemp - 24.0) / 8.0).clamp(0.0, 1.0);
       rhEffect = ((humidity - 50.0) / 10.0) * warmScale * 1.2;
     } else if (humidity < 45.0 && ageInDays <= 7) {
       // الجفاف الشديد في التحضين يبرد الكتكوت قليلاً عبر التبخر
       rhEffect = -((45.0 - humidity) / 15.0) * 0.8;
     }
     
     ```

   * **تأثير سرعة الهواء (Wind Chill) حسب العمر** (وفق [Aviagen Environmental Management](https://ross-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross_Environmental_Management_in_the_Broiler_House.pdf): فوق `38°C` يفقد الهواء أثره التبريدي ويبدأ في التسخين):

     * عتبة الشعور بالتيار: `vThreshold = ageInDays <= 7 ? 0.15 : (ageInDays <= 14 ? 0.20 : 0.30)`.

     * عند `actualTemp < 38.0` و`airSpeedMs > vThreshold`:
       `windChill = (airSpeedMs - vThreshold) * _windChillFactor(ageInDays) * ((38.0 - actualTemp) / 12.0).clamp(0.25, 1.25)`.

2. **التدفئة وعجز التدفئة في `lumped_solver.dart`:**

   * احسب دائماً `requiredHeatKw = max(0.0, needed) / 1000.0` (الحمل الحراري اللازم للوصول لـ `heaterSetpoint`).

   * احسب `heatersKw = qHeat / 1000.0` (القدرة الفعلية من الدفايات المتاحة).

   * احسب `heatingDeficitKw = max(0.0, requiredHeatKw - heatersKw)`.

   * في `StandardPlanner.plan`: إذا لم يُدخل المستخدم دفايات في العنبر أو كانت خارج التحضين، يعرض الوضع القياسي في التوصيات: `"⚠️ تحتاج تدفئة بقدرة X.X kW (حوالي Y.Y كجم غاز/ساعة) للوصول لـ 33°C — الدفايات المسجلة داخل التحضين غير كافية"`.

3. **حدود جودة الهواء المرجعية ([Aviagen 2018](https://aviagen.com/assets/Tech_Center/Broiler_Breeder_Tech_Articles/English/AviagenBrief-VentilationRates-2018-EN.pdf)):**

   * $CO_2 < 3000\text{ ppm}$ (تحذير عند `> 2500 ppm`).

   * $NH_3 < 10\text{ ppm}$ (تحذير عند `> 10 ppm` وخطر عند `> 20 ppm`).

   * $CO < 10\text{ ppm}$ (عند استخدام الدفايات الغازية المباشرة).

### 3.6 جدول التهوية الدنيا الرسمي المعتمد عالمياً (Aviagen 2018)

استبدل الدالة التقريبية في `ventilation_math.dart` (`getMinVentPerKg`) باستيفاء خطي مباشر من جدول [Aviagen Brief: Minimum Ventilation Rates for Today's Broiler (2018)](https://aviagen.com/assets/Tech_Center/Broiler_Breeder_Tech_Articles/English/AviagenBrief-VentilationRates-2018-EN.pdf) (لكل طائر بـ `م³/ساعة` عند حرارة خارجية `-1°C` إلى `16°C`):

| وزن الطائر (كجم) | التهوية الدنيا (م³/ساعة/طائر) | وزن الطائر (كجم) | التهوية الدنيا (م³/ساعة/طائر) | وزن الطائر (كجم) | التهوية الدنيا (م³/ساعة/طائر) | 
| ----- | ----- | ----- | ----- | ----- | ----- | 
| 0.05 | 0.080 | 0.70 | 0.661 | 2.00 | 1.453 | 
| 0.10 | 0.141 | 0.80 | 0.731 | 2.20 | 1.561 | 
| 0.15 | 0.208 | 0.90 | 0.798 | 2.40 | 1.666 | 
| 0.20 | 0.258 | 1.00 | 0.864 | 2.60 | 1.769 | 
| 0.25 | 0.305 | 1.20 | 0.991 | 2.80 | 1.870 | 
| 0.30 | 0.350 | 1.40 | 1.112 | 3.00 | 1.969 | 
| 0.40 | 0.435 | 1.60 | 1.229 | 3.50 | 2.211 | 
| 0.50 | 0.514 | 1.80 | 1.343 | 4.00 | 2.444 | 
| 0.60 | 0.589 | 1.90 | 1.398 | 4.40 | 2.625 | 

* **معدلات التهوية القصوى الصيفية وسرعة الهواء المستهدفة (الصيف / النفقية):**

  * التهوية القصوى الصيفية التصميمية: `4.5 – 6.0 م³/ساعة/كجم` وزن حي (حتى `10–12 م³/ساعة/طائر` عند عمر التسويق في الصيف الحار).

  * سرعة الهواء المثالية عند مستوى الطائر:

    * الأسبوع 1 (يوم 0–7): `≤ 0.15 م/ث` (منع التيارات تماماً).

    * الأسبوع 2 (يوم 8–14): `0.20 – 0.35 م/ث`.

    * الأسبوع 3 (يوم 15–21): `0.50 – 1.00 م/ث`.

    * الأسبوع 4 (يوم 22–28): `1.20 – 2.00 م/ث`.

    * الأسبوع 5+ (يوم 29–42): `2.00 – 2.80 م/ث` (بحد أدنى `2.54 م/ث` لتحقيق Wind Chill فعّال في الحر الشديد وفق [Aviagen](https://ross-intl.aviagen.com/assets/Tech_Center/Ross_Broiler/Ross_Environmental_Management_in_the_Broiler_House.pdf)).

## 4. تطوير التحكم التفاعلي، الرسوم البيانية، والمناطق الميتة

### 4.1 التحكم الفردي في المراوح والشبابيك (`studio_controller.dart` + `scenario.dart` + `scenario_controls.dart`)

1. **في `VentScenario` (`scenario.dart`):**

   * أضف `List<double> windowAngleDeg` (`0.0..90.0` لكل شباك، مع تحويل متوافق مع `windowOpen` للبيانات القديمة).

   * أضف `List<double> fanSpeedPct` (`0.0..100.0` لكل شفاط لدعم سرعة المراوح المتغيرة VFD، وافتراضياً `100.0`).

2. **في `StudioController` (`studio_controller.dart`):**

   * `void toggleFan(int fanIndex)`: تشغيل/فصل شفاط محدد وتحديث المحاكاة فوراً.

   * `void setFanSpeed(int fanIndex, double speedPct)`: تغيير سرعة شفاط محدد.

   * `void setWindowAngle(int windowIndex, double angleDeg)`: ضبط زاوية شباك واحد بدقة (`0°..90°`).

   * `void setWindowsAngleBatch(List<int> indices, double angleDeg)`: ضبط زاوية مجموعة شبابيك (الكل / التحضين فقط / الجانب الأيمن / الجانب الأيسر / شباك وشباك).

   * `void setWindowOpeningCm(int windowIndex, double cm)`: حساب الزاوية المقابلة للفتحة بالـ سم تلقائياً وتطبيقها.

   * تحديث `planRows` في كل `_recomputeSync()` (وليس فقط عند `tab == StudioTab.plan`) حتى لا يظل الرسم البياني جامداً عند التبديل.

3. **شريط التحكم السريع الملاصق للخريطة (`QuickControlDock`) في وضع `تشغيلي`:**

   * يظهر مباشرة أسفل منطقة العرض (المسقط/المقطع/3D) قبل بطاقات KPI، ويحتوي على:

     * **شريط الشفاطات التفاعلي:** أزرار مرقّمة (`ش1`, `ش2`, ...) تضغط على أي شفاط لتشغيله أو فصله فوراً مع مؤشر لوني أخضر/رمادي.

     * **التحكم السريع في الشبابيك:** Slider فوري لزاوية الفتح (`0° – 90°`) يعرض بجانبه تلقائياً: `عدد الشبابيك المفتوحة | الفتحة بالـ سم | المساحة الكلية م² | سرعة الدخول م/ث`.

     * **زر تبديل سريع** للتايمر وخلايا التبريد والتدفئة، مع بقاء لوحة `ScenarioControls` التفصيلية بالأسفل للضبط المتقدم.

4. **النقر المباشر على المسقط (`plan_view_painter.dart`):**

   * تمرير `onFanTap: isActual ? c.toggleFan : null` و`onWindowTap: isActual ? (idx) => _openWindowSheet(context, c, idx) : null`.

   * نافذة `_openWindowSheet`: تعرض رقم الشباك وموقعه بالمتر، شريط سحب للزاوية (`0°..90°`)، شريط متزامن للفتحة بالـ **سم**، وأزرار سريعة (`مغلق 0°`، `ضيق 15°`، `نصف 45°`، `كامل 90°`)، وخيار `"تطبيق على كل شبابيك التحضين"`.

### 4.2 تطوير العرض البصري (2D + المقطع العرضي + 3D)

1. **المسقط (`plan_view_painter.dart` + `palettes.dart`):**

   * إضافة طبقة جديدة `StudioLayer.deadZones` ("مناطق ميتة") تلوّن الخلايا الميتة بالأرجواني/الأحمر الداكن مع نسبة المساحة الميتة `%`، وتعرض نقاط سقوط الهواء (`draftMask`) بتهشير أزرق/أحمر واضح.

   * إضافة أسهم متجهات سرعة واضحة بجانب الجسيمات، وإظهار `ACH` و`% المناطق الميتة` في `_KpiGrid` وجدول `مقارنة`.

2. **المقطع العرضي (`section_view_painter.dart`):**

   * فحص الشبابيك التي يقع `sectionX` ضمن مجال تأثيرها (`(w.centerX - sectionX).abs() <= max(2.5, spacing * 0.6)`). إذا لم يوجد شباك مفتوح في هذا المقطع (أو كان المقطع خارج التحضين)، اعرض بوضوح أن الجدار مغلق عند هذه النقطة.

   * رسم ضلفة الشباك بزاوية الفتح الحقيقية `windowAngleDeg[idx]` مع كتابة الزاوية والفتحة بالـ سم بجوار الشباك.

   * رسم مسار الهواء (Jet Curve) متدرجاً لونياً (أزرق بارد عند الدخول ← سماوي/أخضر مع التسخين عند السقف ← أحمر فقط إذا سقط مبكراً)، مع وضع علامة واضحة على الأرضية: `نقطة السقوط: X.X م`.

3. **مشهد الـ 3D (`barn3d_scene.js` + `barn3d_payload.dart`):**

   * تمرير `throwM`, `dropPointM`, `broodingActive`, `domainX0`, `domainX1`, `deadZoneMask` في `barn3d_payload.dart`.

   * إضافة ستارة تحضين شفافة (Semi-transparent curtain mesh) عند `domainX0` و`domainX1` عندما تكون `broodingActive == true`.

   * تحديث حركة الجسيمات في `animate()` لتتبع مسار قوس ثلاثي الأبعاد (`y` رأسي يصعد نحو السقف عند الشباك ثم ينزل عند `dropPointM`) بدل الحركة الأفقية المسطحة.

   * إضافة `THREE.Raycaster` لإرسال حدث نقر (`DajniChannel.postMessage('fan:idx')` أو `'window:idx'`) عند لمس أي شفاط أو شباك في وضع `تشغيلي`.

### 4.3 تطوير تبويب `خطة 24 س` و`القياسي` (`studio_page.dart`)

* في `_Plan24hTabView`:

  * إضافة أزرار اختيار المؤشر المعروض على الرسم البياني: `الحرارة (°C)` | `الرطوبة (%)` | `CO₂ (ppm)` | `التدفئة (kW)`.

  * رسم منحنى `تشغيلي` بخط متقطع واضح (`dashArray: [6, 3]`) وبسُمك مختلف عن `قياسي` مع تفعيل `LineTouchData` لعرض القيم الفورية عند لمس أي ساعة.

  * تعديل منطق دمج صفوف الجدول (`merged`) ليفصل الفترات تلقائياً عند تغير أي من: عدد الشفاطات، حالة التبريد، `|timerOnSec - prev| >= 10`، `|avgWinAngle - prev| >= 5°`، أو `|requiredHeatKw - prev| >= 5.0`، وعرض كل صف بالتفصيل: `الفترة | الشفاطات والتايمر | فتحة الشباك (زاوية/سم) | التدفئة المطلوبة (kW) | الحرارة المتوقعة`.

* في `_StandardRationaleCard` (تبويب `القياسي`):

  * عرض بطاقة "وصفة التشغيل القياسية" واضحة ومنظمة بالأرقام: عدد الشفاطات، التايمر (`X ث تشغيل / Y ث إيقاف` بدورة `300 ث`)، عدد الشبابيك وزاوية الفتح والفتحة بالـ سم، الضغط الساكن المستهدف (`Pa`)، سرعة الدخول (`م/ث`)، الرمية (`م`)، معدل تغيير الهواء (`ACH`)، وقدرة التدفئة المطلوبة (`kW` وكجم غاز/ساعة).

## 5. دليل سلالات التسمين البيضاء المعتمدة في مصر (`breed_guide.dart`)

المطلوب ترقية `lib/pages/rates/breeds/breed_guide.dart` ليشمل **6 سلالات تسمين بيضاء مستخدمة في السوق المصري** (بإضافة **Indian River / IR** بجانب الروص والكب والأربو والهابرد والإيفيان)، ومدّ الجداول من **يوم 0 حتى يوم 42**، وإضافة حقول: `targetTempC`, `targetRhPct`, `winterMinVentCmhPerBird`, `summerMaxVentCmhPerBird`, `idealAirSpeedMs`, `waterMlPerBird`, `fcrTarget`.

### 5.1 مقارنة سلالات التسمين البيضاء في مصر (بيانات رسمية موثّقة As-Hatched)

| العمر (يوم) | Ross 308 AP وزن (جم) / علف يومي (جم) ([Aviagen 2022](https://aviagen.com/assets/Tech_Center/Ross_Broiler/RossxRoss308AP-BroilerPerformanceObjectives2022-EN.pdf)) | Cobb 500 وزن (جم) / علف يومي (جم) ([Cobb 2022](https://www.cobbgenetics.com/assets/Cobb-Files/2022-Cobb500-Broiler-Performance-Nutrition-Supplement.pdf)) | Arbor Acres Plus وزن (جم) / علف يومي (جم) ([Aviagen 2022](https://eu.aviagen.com/assets/Tech_Center/AA_Broiler/ArborAcres-BroilerPerformanceObjectives2022-EN.pdf)) | Indian River (IR) وزن (جم) / علف يومي (جم) ([Aviagen 2022](https://aviagen.com/assets/Tech_Center/LIR_Broiler/IndianRiver-BroilerPerformanceObjectives2022-EN.pdf)) | Hubbard Classic / Eff. Plus وزن (جم) / علف يومي (جم) ([Hubbard](https://www.hubbardbreeders.com/hubbard-efficiency-plus)) | Avian 48 وزن (جم) / علف يومي (جم) | 
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | 
| **0** | 44 / — | 42 / — | 44 / — | 44 / — | 43 / — | 42 / — | 
| **7** | 214 / 35 (تراكمي 165) | 202 / 34 (تراكمي 180) | 209 / 35 (تراكمي 168) | 211 / 35 (تراكمي 167) | 195 / 32 (تراكمي 160) | 185 / 30 (تراكمي 152) | 
| **14** | 540 / 68 (تراكمي 537) | 570 / 80 (تراكمي 588) | 527 / 67 (تراكمي 538) | 531 / 67 (تراكمي 532) | 505 / 66 (تراكمي 515) | 480 / 63 (تراكمي 490) | 
| **21** | 1033 / 107 (تراكمي 1167) | 1116 / 125 (تراكمي 1320) | 1006 / 106 (تراكمي 1163) | 1010 / 106 (تراكمي 1153) | 980 / 112 (تراكمي 1140) | 945 / 109 (تراكمي 1105) | 
| **28** | 1657 / 148 (تراكمي 2083) | 1783 / 165 (تراكمي 2359) | 1611 / 146 (تراكمي 2069) | 1616 / 147 (تراكمي 2060) | 1595 / 155 (تراكمي 2050) | 1535 / 150 (تراكمي 1980) | 
| **35** | 2360 / 184 (تراكمي 3268) | 2521 / 194 (تراكمي 3635) | 2287 / 181 (تراكمي 3237) | 2295 / 183 (تراكمي 3238) | 2320 / 192 (تراكمي 3280) | 2245 / 186 (تراكمي 3180) | 
| **42** | 3086 / 212 (تراكمي 4674) | 3278 / 220 (تراكمي 5100) | 2981 / 206 (تراكمي 4612) | 2995 / 211 (تراكمي 4636) | 3010 / 214 (تراكمي 4690) | 2920 / 208 (تراكمي 4560) | 

### 5.2 دليل البيئة (الحرارة، الرطوبة، التهوية الشتوية والصيفية، والماء) حسب العمر

يُعتمد كمرجع موحد مع فروق طفيفة لكل سلالة (مثلاً Cobb 500 وArbor Acres يفضلان `+0.5°C` إلى `+1.0°C` في الأسبوع الأول، وRoss 308 وIR يفضلان حرارة أقل من `21°C` بعد يوم 21 وفق [Aviagen Pocket Guide](https://aviagen.com/assets/Tech_Center/Ross_Broiler/Aviagen-ROSS-Broiler-PocketGuide-EN.pdf) و[Cobb Broiler Guide](https://www.cobbgenetics.com/assets/Cobb-Files/Broiler-Guide_English-2021-min.pdf)):

| العمر (يوم) | الحرارة المطلوبة (°C) (عند رطوبة 60–70%) | الرطوبة المثالية (%) | التهوية الدنيا شتاءً (م³/س/طائر) | التهوية القصوى صيفاً (م³/س/طائر) | سرعة الهواء المثالية (م/ث) | استهلاك الماء (مل/طائر/يوم) | نوع العلف المقترح | 
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | 
| **0–3** | 32.0 – 33.0 (أرضية 30°C) | 60 – 70% | 0.08 – 0.14 | 0.25 – 0.45 | ≤ 0.15 | 25 – 40 | بادي 23% بروتين (ناعم/مفتت) | 
| **4–7** | 30.0 – 31.0 | 60 – 65% | 0.17 – 0.26 | 0.55 – 1.00 | ≤ 0.15 | 45 – 75 | بادي 23% بروتين | 
| **8–14** | 27.0 – 29.0 | 55 – 65% | 0.30 – 0.55 | 1.20 – 2.60 | 0.20 – 0.35 | 85 – 145 | نامي 21% بروتين (من يوم 11–14) | 
| **15–21** | 24.0 – 26.5 | 55 – 60% | 0.60 – 0.88 | 3.00 – 5.20 | 0.50 – 1.00 | 155 – 230 | نامي 21% بروتين | 
| **22–28** | 21.0 – 23.5 | 50 – 60% | 0.95 – 1.30 | 5.80 – 8.20 | 1.20 – 2.00 | 245 – 320 | ناهي 19% بروتين (من يوم 25) | 
| **29–35** | 19.5 – 21.0 | 50 – 60% | 1.35 – 1.65 | 8.50 – 11.0 | 2.00 – 2.54 | 335 – 410 | ناهي 19% بروتين | 
| **36–42** | 18.5 – 20.0 | 50 – 55% | 1.70 – 2.05 | 11.0 – 13.5 | 2.50 – 3.00 | 415 – 490 | ناهي 19% بروتين | 

> **ملاحظة تنفيذية لـ `breed_guide.dart`:**
>
> * أضف `indianRiver` إلى `enum BreedType` (`displayName: 'إنديان ريفر (IR)'`).
>
> * احسب القيم اليومية (0–42) لكل سلالة بدقة (مع الاستيفاء السلس بين الأيام للأوزان والعلف والحرارة والرطوبة، وزيادة استهلاك الماء `6%` لكل `+1°C` فوق `21°C` حسب [دليل Aviagen](http://www.dittov.co.za/wp-content/downloads/AA_Brochure__285.pdf)).

## 6. خطة إعادة تصميم إدخال البيانات والتسكين (`barn_setup_page.dart` و`start_cycle_page.dart`)

المطلوب تحويل إدخال البيانات من نماذج نصية طويلة وبدائية إلى تجربة هندسية ذكية وسريعة في 4 خطوات بدل 8:

### 6.1 تطوير شاشة إعداد العنبر (`barn_setup_page.dart`)

1. **قوالب جاهزة للعنابر المصرية (One-Tap Presets) في بداية الشاشة:**

   * `عنبر مغلق صغير (50×12×3 م — 6 شفاطات 140سم — 20 شباك — خلية تبريد)`

   * `عنبر مغلق قياسي (100×12×3 م — 10 شفاطات 140سم — 40 شباك — خلايا تبريد)`

   * `عنبر مغلق كبير (100×15×3.2 م — 12 شفاط 140سم — 44 شباك — خلايا تبريد)`

   * `عنبر مفتوح / شبه مغلق (60×12×3 م — ستائر جانبية — 2 شفاط مساعد)`

   * اختيار أي قالب يملأ كل القيم تلقائياً مع إمكانية تعديل أي رقم بحرية.

2. **معاينة هندسية حية مصغّرة (Live Mini-Plan Preview):**

   * شريط علوي ثابت أو قابل للطي يعرض رسم المسقط الهندسي للعنبر ويتحدث لحظياً كلما غيّر المستخدم الطول أو العرض أو عدد الشفاطات أو الشبابيك أو الدفايات.

3. **إدخال ذكي للمعدات بالبطاقات والـ Stepper بدل TextFields كثيرة:**

   * **الشفاطات:** أزرار قياسات قياسية جاهزة (`140 سم ≈ 44,000 م³/س`، `122 سم ≈ 36,000 م³/س`، `100 سم ≈ 24,000 م³/س`، `80 سم ≈ 15,000 م³/س`) + Stepper للعدد + تفعيل اختياري لقدرات متفاوتة.

   * **الشبابيك:** أبعاد جاهزة (`60×30 سم`، `80×40 سم`، `100×50 سم`) + Stepper للعدد + اختيار التوزيع (`متساوي على الجانبين` / `جانب واحد`) + عرض المساحة الكلية للشبابيك تلقائياً.

   * **الدفايات والحساسات:** بدل كتابة مواقع نصية يدوية، توزيع تلقائي متوازن داخل العنبر مع إمكانية تعديل الموقع بـ Slider أو السحب على المعاينة المصغرة، وإضافة تحذير تلقائي إذا كانت قدرة الدفايات غير كافية لشتاء مصر (`< 60–80 وات/م²`).

### 6.2 تطوير شاشة بدء الدورة والتسكين (`start_cycle_page.dart`)

1. **حاسبة كثافة التسكين التلقائية (Live Stocking Density Assistant):**

   * بمجرد اختيار العنبر وإدخال عدد الطيور، يظهر شريط ملون يحسب فوراً:

     * الكثافة النهائية (`طائر/م²` و`كجم/م²` عند التسويق).

     * تقييم فوري: `ممتاز (10–12 طائر/م² صيفاً / 12–14 شتاءً)` أو `⚠️ كثافة مرتفعة تزيد الإجهاد الحراري`.

   * إضافة أزرار تعبئة سريعة لعدد الطيور (`كثافة صيفي 10/م²`، `معتدل 12/م²`، `شتوي 14/م²`).

2. **حساب وتصميم منطقة التحضين بصرياً:**

   * حساب تلقائي لطول منطقة التحضين المقترح في الأسبوع الأول بناءً على `40–45 كتكوت/م²`:
     

     $$
     \text{SuggestedBroodingLength} = \frac{\text{BirdCount}}{42.0 \times \text{BarnWidth}}
     $$

   * عرض رسم مصغّر للعنبر مع **RangeSlider** يحدد موقع ستارة التحضين (`بداية` و`نهاية` بالمتر)، وتحديد تلقائي للدفايات والحساسات والشبابيك الواقعة داخل منطقة التحضين (بدل اختيار أرقام IDs مجردة لا يفهمها المستخدم).

3. **زر "تعديل سريع للدورة/التحضين" داخل المحاكي (`studio_page.dart`):**

   * أيقونة إعدادات سريعة في الـ AppBar تتيح تعديل (العمر، الوزن الفعلي، عدد الطيور، طول منطقة التحضين) وإعادة المحاكاة فوراً بدون مغادرة الشاشة.

## 7. ترتيب التنفيذ الموصى به واختبارات التحقق (Acceptance Tests)

نفّذ التعديلات بالترتيب التالي مع التأكد من عدم وجود أي أخطاء Compile (`flutter analyze`):

1. **الخطوة 1:** تحديث `breed_guide.dart` (إضافة IR والبيانات حتى يوم 42) + `ventilation_math.dart` (جدول Aviagen 2018) + `thermal_math.dart` (إصلاح الحرارة المحسوسة وWind Chill).

2. **الخطوة 2:** تحديث `scenario.dart` (الزوايا وسرعة المراوح) + `lumped_solver.dart` (مساحة الفتح من الزاوية، منحنى الشفاط، رقم أرخميدس $Ar$، نقطة السقوط، عجز التدفئة) + `field_solver.dart` (حساب `deadZoneMask` و`deadZonePercent`) + `standard_planner.dart` (تايمر 300 ث وحساب الزاوية والـ سم القياسي).

3. **الخطوة 3:** تحديث `studio_controller.dart` + `scenario_controls.dart` + `plan_view_painter.dart` + `section_view_painter.dart` + `studio_page.dart` (التحكم الفردي، Quick Dock، طبقة المناطق الميتة، المقطع الديناميكي، ورسم وجدول 24 ساعة التفاعليين).

4. **الخطوة 4:** تحديث `barn3d_payload.dart` و`barn3d_scene.js` (حركة `vz` للجسيمات، ستارة التحضين، المناطق الميتة، وRaycaster).

5. **الخطوة 5:** إعادة تصميم `barn_setup_page.dart` و`start_cycle_page.dart` بالقوالب الجاهزة وحاسبة الكثافة والمعاينة الحية.

### اختبارات تحقق إلزامية بعد التنفيذ:

* **اختبار 1 (تحكم الشباك بالزاوية):** في عنبر به 20 شباكاً (`1.0×0.5 م`)، عند فتح 10 شبابيك بزاوية `45°` مقابل `15°` مع شفاط واحد شغال: يجب أن تتغير المساحة الفعالة ($\text{م}^2$) والضغط الساكن ($\text{Pa}$) وسرعة الدخول ($\text{م/ث}$) ونقطة السقوط ($\text{م}$) لحظياً وبقيم متطابقة مع معادلة الفتحات.

* **اختبار 2 (تشغيل/فصل شفاط فردي):** عند النقر على الشفاط رقم 2 في المسقط في وضع `تشغيلي`، يجب أن يتوقف الشفاط 2 وحده بينما يظل الشفاط 1 يعمل، وتنخفض السرعة و`ACH` وتظهر مناطق ميتة في الجانب المتأثر.

* **اختبار 3 (التدفئة والحرارة المحسوسة في يوم 0):** عند طقس خارجي `19°C` وعمر يوم 0 (`هدف 33°C`)، يجب أن يحسب الوضع القياسي `requiredHeatKw > 0` ويصل للحرارة المطلوبة (أو يُظهر عجز التدفئة بوضوح لو الدفايات غير كافية)، وألا تكون الحرارة المحسوسة أعلى من الجافة عند `19°C` بوجود حركة هواء.

* **اختبار 4 (المقطع العرضي الديناميكي):** عند تحريك شريط `sectionX` بين منطقة التحضين والمنطقة المعزولة أو بين موقع شباك مفتوح ومغلق، يجب أن يتغير رسم الشباك وزاويته ومسار الهواء ونقطة السقوط فعلياً.

* **اختبار 5 (خطة 24 ساعة التفاعلية):** عند تغيير عدد الشفاطات أو زاوية الشباك في `تشغيلي` والانتقال إلى `خطة 24 س`، يجب أن ينفصل منحنى `تشغيلي` المتقطع فوراً عن منحنى `قياسي`، ويظهر جدول 24 ساعة مقسماً لفترات نهارية وليلية بتفاصيل التايمر والشبابيك والتدفئة.

* **اختبار 6 (السلالات وإدخال البيانات):** التأكد من ظهور السلالات الست (`Ross 308`, `Cobb 500`, `Arbor Acres`, `Indian River`, `Hubbard`, `Avian 48`) ببياناتها حتى يوم 42، وعمل قوالب العنابر وحاسبة الكثافة والتحضين التلقائي بسلاسة.