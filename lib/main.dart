import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MuscatTidesApp());
}

class MuscatTidesApp extends StatelessWidget {
  const MuscatTidesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مواعيد المد والجزر - سلطنة عمان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF006699),
        scaffoldBackgroundColor: const Color(0xFFF4F7F9),
        fontFamily: 'Roboto',
      ),
      home: const TideHomeScreen(),
    );
  }
}

class TideHomeScreen extends StatefulWidget {
  const TideHomeScreen({super.key});

  @override
  State<TideHomeScreen> createState() => _TideHomeScreenState();
}

class _TideHomeScreenState extends State<TideHomeScreen> {
  String selectedRegion = 'ميناء مسقط';
  String? favoriteRegion = 'ميناء مسقط';

  final regionsData = {
    'ميناء مسقط': {
      'status': 'مد قادم',
      'height': '1.8 متر',
      'wind': '14 عقدة - شمالية غربية',
      'wave': '1.2 إلى 1.8 متر (بحر متوسط الموج)',
      'moon': 'بدر (مضاء 98%) - مناسب جداً',
      'fishing': 'أيام حمل (ممتازة جداً للصيد وحركة المياه قوية)',
      'spots': [
        const FlSpot(0, 0.6),
        const FlSpot(6, 2.1),
        const FlSpot(12, 0.8),
        const FlSpot(18, 2.3),
        const FlSpot(24, 0.7),
      ],
      'weekly': [
        {
          'day': 'اليوم (الأربعاء)',
          'status': 'مد قادم (1.8 متر)',
          'wind': '14 عقدة - شمالية غربية',
          'wave': '1.2 إلى 1.8 متر (بحر متوسط الموج)',
          'moon': 'بدر (مضاء 98%) - مناسب جداً',
          'fishing': 'أيام حمل (ممتازة جداً للصيد وحركة المياه قوية)',
          'events': [
            {'time': '03:15 ص', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '09:40 ص', 'type': 'مد (High)', 'height': '2.1 م', 'icon': Icons.arrow_upward},
            {'time': '03:50 م', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '10:15 م', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'غداً (الخميس)',
          'status': 'مد مستقر (1.9 متر)',
          'wind': '12 عقدة - شمالية شرقية',
          'wave': '1.0 إلى 1.5 متر (بحر خفيف إلى معتدل)',
          'moon': 'بدر تناقصي (مضاء 95%)',
          'fishing': 'أيام حمل (جيدة جداً لصيد الأسماك الساحلية)',
          'events': [
            {'time': '04:00 ص', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
            {'time': '10:20 ص', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
            {'time': '04:30 م', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '11:00 م', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'الجمعة',
          'status': 'جزر جاري (0.7 متر)',
          'wind': '10 عقد - شمالية غربية خفيفة',
          'wave': '0.8 إلى 1.2 متر (بحر هادئ نسبياً)',
          'moon': 'أحدب متضائل (مضاء 90%)',
          'fishing': 'أيام حمل (مواتية للصيد في الصباح الباكر)',
          'events': [
            {'time': '04:45 ص', 'type': 'جزر (Low)', 'height': '0.4 م', 'icon': Icons.arrow_downward},
            {'time': '11:05 ص', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
            {'time': '05:15 م', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '11:45 م', 'type': 'مد (High)', 'height': '2.5 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'السبت',
          'status': 'مد عالي (2.2 متر)',
          'wind': '15 عقدة - غربية نشطة',
          'wave': '1.5 إلى 2.0 متر (بحر معتدل الموج)',
          'moon': 'أحدب متضائل (مضاء 85%)',
          'fishing': 'بدء الانتقال لفترة الفساد (حركة مياه متوسطة)',
          'events': [
            {'time': '05:30 ص', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
            {'time': '11:50 ص', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
            {'time': '06:00 م', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الأحد',
          'status': 'جزر قادم (0.6 متر)',
          'wind': '11 عقدة - شرقية',
          'wave': '1.0 متر (بحر خفيف)',
          'moon': 'تربيع أول (مضاء 75%)',
          'fishing': 'أيام فساد (حركة المياه ضعيفة، يفضل الصيد السطحي)',
          'events': [
            {'time': '12:20 ص', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
            {'time': '06:15 ص', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '12:35 م', 'type': 'مد (High)', 'height': '2.1 م', 'icon': Icons.arrow_upward},
            {'time': '06:45 م', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الإثنين',
          'status': 'مد مستقر (2.0 متر)',
          'wind': '9 عقد - متغيرة الاتجاه',
          'wave': '0.8 متر (بحر هادئ)',
          'moon': 'هلال متضائل (مضاء 60%)',
          'fishing': 'أيام فساد (النشاط محصور في الساعات الأولى)',
          'events': [
            {'time': '01:00 ص', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
            {'time': '07:00 ص', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '01:20 م', 'type': 'مد (High)', 'height': '2.0 م', 'icon': Icons.arrow_upward},
            {'time': '07:30 م', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الثلاثاء',
          'status': 'جزر جاري (0.8 متر)',
          'wind': '13 عقدة - شمالية شرقية',
          'wave': '1.2 متر (بحر متوسط)',
          'moon': 'هلال متضائل (مضاء 45%)',
          'fishing': 'أيام فساد (تتحسن تدريجياً نحو المساء)',
          'events': [
            {'time': '01:45 ص', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
            {'time': '07:50 ص', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '02:10 م', 'type': 'مد (High)', 'height': '1.9 م', 'icon': Icons.arrow_upward},
            {'time': '08:20 م', 'type': 'جزر (Low)', 'height': '1.0 م', 'icon': Icons.arrow_downward},
          ]
        },
      ]
    },
    'ميناء صلالة': {
      'status': 'جزر جاري',
      'height': '0.9 متر',
      'wind': '18 عقدة - جنوبية غربية',
      'wave': '2.0 إلى 2.5 متر (بحر هائج نسبياً)',
      'moon': 'بدر (مضاء 98%)',
      'fishing': 'أيام فساد (حركة المياه ضعيفة، يفضل الصيد في الساعات الأولى)',
      'spots': [
        const FlSpot(0, 1.8),
        const FlSpot(6, 0.5),
        const FlSpot(12, 1.9),
        const FlSpot(18, 0.6),
        const FlSpot(24, 1.7),
      ],
      'weekly': [
        {
          'day': 'اليوم (الأربعاء)',
          'status': 'جزر جاري (0.9 متر)',
          'wind': '18 عقدة - جنوبية غربية',
          'wave': '2.0 إلى 2.5 متر (بحر هائج نسبياً)',
          'moon': 'بدر (مضاء 98%)',
          'fishing': 'أيام فساد (حركة المياه ضعيفة، يفضل الصيد في الساعات الأولى)',
          'events': [
            {'time': '02:30 ص', 'type': 'مد (High)', 'height': '1.9 م', 'icon': Icons.arrow_upward},
            {'time': '08:50 ص', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
            {'time': '03:10 م', 'type': 'مد (High)', 'height': '2.0 م', 'icon': Icons.arrow_upward},
            {'time': '09:40 م', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'غداً (الخميس)',
          'status': 'مد قادم (1.8 متر)',
          'wind': '16 عقدة - جنوبية',
          'wave': '1.8 إلى 2.2 متر (بحر متوسط إلى هائج)',
          'moon': 'بدر تناقصي (مضاء 95%)',
          'fishing': 'حركة معتدلة، الحذر عند ارتياد الشواطئ المفتوحة',
          'events': [
            {'time': '03:15 ص', 'type': 'مد (High)', 'height': '1.8 م', 'icon': Icons.arrow_upward},
            {'time': '09:30 ص', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '03:50 م', 'type': 'مد (High)', 'height': '1.9 م', 'icon': Icons.arrow_upward},
            {'time': '10:20 م', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الجمعة',
          'status': 'جزر مستقر (0.7 متر)',
          'wind': '14 عقدة - جنوبية غربية',
          'wave': '1.5 إلى 2.0 متر (بحر معتدل)',
          'moon': 'أحدب متضائل (مضاء 90%)',
          'fishing': 'صيد جيد في الخلجان والمناطق المحمية',
          'events': [
            {'time': '04:00 ص', 'type': 'مد (High)', 'height': '1.7 م', 'icon': Icons.arrow_upward},
            {'time': '10:15 ص', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '04:35 م', 'type': 'مد (High)', 'height': '1.8 م', 'icon': Icons.arrow_upward},
            {'time': '11:00 م', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'السبت',
          'status': 'مد عالي (1.9 متر)',
          'wind': '15 عقدة - جنوبية',
          'wave': '1.6 إلى 2.1 متر (بحر معتدل)',
          'moon': 'أحدب متضائل (مضاء 85%)',
          'fishing': 'نشاط جيد للأسماك الساحلية',
          'events': [
            {'time': '04:45 ص', 'type': 'مد (High)', 'height': '1.8 م', 'icon': Icons.arrow_upward},
            {'time': '11:00 ص', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '05:20 م', 'type': 'مد (High)', 'height': '1.9 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'الأحد',
          'status': 'جزر قادم (0.5 متر)',
          'wind': '12 عقدة - جنوبية غربية',
          'wave': '1.4 إلى 1.8 متر (بحر متوسط الموج)',
          'moon': 'تربيع أول (مضاء 75%)',
          'fishing': 'أيام فساد (حركة المياه هادئة ومناسبة للصيد الخفيف)',
          'events': [
            {'time': '05:30 ص', 'type': 'مد (High)', 'height': '1.9 م', 'icon': Icons.arrow_upward},
            {'time': '11:45 ص', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
            {'time': '06:10 م', 'type': 'مد (High)', 'height': '2.0 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'الإثنين',
          'status': 'مد مستقر (1.8 متر)',
          'wind': '11 عقدة - جنوبية',
          'wave': '1.2 إلى 1.6 متر (بحر معتدل)',
          'moon': 'هلال متضائل (مضاء 60%)',
          'fishing': 'ظروف جيدة للصيد الهادئ',
          'events': [
            {'time': '12:30 ص', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '06:15 ص', 'type': 'مد (High)', 'height': '1.8 م', 'icon': Icons.arrow_upward},
            {'time': '12:30 م', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '07:00 م', 'type': 'مد (High)', 'height': '1.9 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'الثلاثاء',
          'status': 'جزر جاري (0.8 متر)',
          'wind': '13 عقدة - جنوبية غربية',
          'wave': '1.5 إلى 1.9 متر (بحر متوسط)',
          'moon': 'هلال متضائل (مضاء 45%)',
          'fishing': 'حركة مياه متوسطة',
          'events': [
            {'time': '01:15 ص', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '07:00 ص', 'type': 'مد (High)', 'height': '1.7 م', 'icon': Icons.arrow_upward},
            {'time': '01:20 م', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '07:50 م', 'type': 'مد (High)', 'height': '1.8 م', 'icon': Icons.arrow_upward},
          ]
        },
      ]
    },
    'ميناء صحار': {
      'status': 'مد مستقر',
      'height': '2.0 متر',
      'wind': '10 عقد - شرقية خفيفة',
      'wave': '0.8 إلى 1.2 متر (بحر خفيف الموج)',
      'moon': 'بدر (مضاء 98%)',
      'fishing': 'أيام حمل (ممتازة لصيد الأسماك الساحلية)',
      'spots': [
        const FlSpot(0, 1.0),
        const FlSpot(6, 2.4),
        const FlSpot(12, 0.9),
        const FlSpot(18, 2.2),
        const FlSpot(24, 1.1),
      ],
      'weekly': [
        {
          'day': 'اليوم (الأربعاء)',
          'status': 'مد مستقر (2.0 متر)',
          'wind': '10 عقد - شرقية خفيفة',
          'wave': '0.8 إلى 1.2 متر (بحر خفيف الموج)',
          'moon': 'بدر (مضاء 98%)',
          'fishing': 'أيام حمل (ممتازة لصيد الأسماك الساحلية)',
          'events': [
            {'time': '04:10 ص', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
            {'time': '10:30 ص', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
            {'time': '04:50 م', 'type': 'جزر (Low)', 'height': '1.0 م', 'icon': Icons.arrow_downward},
            {'time': '11:10 م', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'غداً (الخميس)',
          'status': 'مد عالي (2.5 متر)',
          'wind': '8 عقد - شمالية شرقية',
          'wave': '0.7 إلى 1.0 متر (بحر هادئ)',
          'moon': 'بدر تناقصي (مضاء 95%)',
          'fishing': 'ممتازة للصيد بالسنارة والشواطئ',
          'events': [
            {'time': '04:55 ص', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '11:15 ص', 'type': 'مد (High)', 'height': '2.5 م', 'icon': Icons.arrow_upward},
            {'time': '05:35 م', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الجمعة',
          'status': 'جزر قادم (0.7 متر)',
          'wind': '9 عقد - شرقية',
          'wave': '0.8 إلى 1.1 متر (بحر خفيف)',
          'moon': 'أحدب متضائل (مضاء 90%)',
          'fishing': 'أيام حمل ممتازة للصيد الوفير',
          'events': [
            {'time': '12:00 ص', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
            {'time': '05:40 ص', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '12:05 م', 'type': 'مد (High)', 'height': '2.6 م', 'icon': Icons.arrow_upward},
            {'time': '06:20 م', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'السبت',
          'status': 'مد عالي (2.4 متر)',
          'wind': '11 عقدة - شمالية غربية',
          'wave': '1.0 إلى 1.4 متر (بحر خفيف إلى معتدل)',
          'moon': 'أحدب متضائل (مضاء 85%)',
          'fishing': 'نشاط جيد في المياه الضحلة',
          'events': [
            {'time': '12:50 ص', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
            {'time': '06:25 ص', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '12:55 م', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
            {'time': '07:05 م', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الأحد',
          'status': 'جزر مستقر (0.9 متر)',
          'wind': '7 عقد - متغيرة الاتجاه',
          'wave': '0.6 إلى 0.9 متر (بحر هادئ)',
          'moon': 'تربيع أول (مضاء 75%)',
          'fishing': 'أيام فساد (حركة المياه هادئة)',
          'events': [
            {'time': '01:40 ص', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
            {'time': '07:15 ص', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
            {'time': '01:45 م', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
            {'time': '07:55 م', 'type': 'جزر (Low)', 'height': '1.0 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الإثنين',
          'status': 'مد مستقر (2.1 متر)',
          'wind': '10 عقد - شرقية',
          'wave': '0.9 متر (بحر هادئ)',
          'moon': 'هلال متضائل (مضاء 60%)',
          'fishing': 'صيد متوسط الاستقرار',
          'events': [
            {'time': '02:30 ص', 'type': 'مد (High)', 'height': '2.1 م', 'icon': Icons.arrow_upward},
            {'time': '08:05 ص', 'type': 'جزر (Low)', 'height': '1.0 م', 'icon': Icons.arrow_downward},
            {'time': '02:35 م', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
            {'time': '08:45 م', 'type': 'جزر (Low)', 'height': '1.1 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الثلاثاء',
          'status': 'جزر جاري (1.1 متر)',
          'wind': '12 عقدة - شمالية شرقية',
          'wave': '1.1 متر (بحر خفيف)',
          'moon': 'هلال متضائل (مضاء 45%)',
          'fishing': 'حركة المياه هادئة ومقبولة للصيد',
          'events': [
            {'time': '03:20 ص', 'type': 'مد (High)', 'height': '2.0 م', 'icon': Icons.arrow_upward},
            {'time': '08:55 ص', 'type': 'جزر (Low)', 'height': '1.1 م', 'icon': Icons.arrow_downward},
            {'time': '03:25 م', 'type': 'مد (High)', 'height': '2.1 م', 'icon': Icons.arrow_upward},
            {'time': '09:35 م', 'type': 'جزر (Low)', 'height': '1.2 م', 'icon': Icons.arrow_downward},
          ]
        },
      ]
    },
    'ميناء الدقم': {
      'status': 'جزر قادم',
      'height': '1.2 متر',
      'wind': '15 عقدة - شمالية شرقية',
      'wave': '1.5 متر (بحر معتدل)',
      'moon': 'بدر (مضاء 98%)',
      'fishing': 'أيام حمل (حركة جيدة ومناسبة للصيد بالجر)',
      'spots': [
        const FlSpot(0, 2.1),
        const FlSpot(6, 0.8),
        const FlSpot(12, 2.3),
        const FlSpot(18, 0.7),
        const FlSpot(24, 2.0),
      ],
      'weekly': [
        {
          'day': 'اليوم (الأربعاء)',
          'status': 'جزر قادم (1.2 متر)',
          'wind': '15 عقدة - شمالية شرقية',
          'wave': '1.5 متر (بحر معتدل)',
          'moon': 'بدر (مضاء 98%)',
          'fishing': 'أيام حمل (حركة جيدة ومناسبة للصيد بالجر)',
          'events': [
            {'time': '01:50 ص', 'type': 'مد (High)', 'height': '2.1 م', 'icon': Icons.arrow_upward},
            {'time': '08:10 ص', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '02:30 م', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
            {'time': '09:00 م', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'غداً (الخميس)',
          'status': 'مد عالي (2.4 متر)',
          'wind': '13 عقدة - شمالية',
          'wave': '1.3 إلى 1.7 متر (بحر معتدل)',
          'moon': 'بدر تناقصي (مضاء 95%)',
          'fishing': 'ممتازة لصيد الأسماك الكبيرة في عرض البحر',
          'events': [
            {'time': '02:40 ص', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
            {'time': '09:00 ص', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '03:20 م', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
            {'time': '09:50 م', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الجمعة',
          'status': 'مد مستقر (2.5 متر)',
          'wind': '11 عقدة - شرقية',
          'wave': '1.2 إلى 1.5 متر (بحر معتدل)',
          'moon': 'أحدب متضائل (مضاء 90%)',
          'fishing': 'حركة تيارات قوية وممتازة للصيد',
          'events': [
            {'time': '03:30 ص', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
            {'time': '09:50 ص', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '04:10 م', 'type': 'مد (High)', 'height': '2.5 م', 'icon': Icons.arrow_upward},
            {'time': '10:40 م', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'السبت',
          'status': 'جزر جاري (0.7 متر)',
          'wind': '14 عقدة - شمالية شرقية',
          'wave': '1.4 إلى 1.8 متر (بحر متوسط الموج)',
          'moon': 'أحدب متضائل (مضاء 85%)',
          'fishing': 'صيد جيد خلال فترات المد والجزر',
          'events': [
            {'time': '04:20 ص', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
            {'time': '10:40 ص', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '05:00 م', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'الأحد',
          'status': 'مد عالي (2.3 متر)',
          'wind': '10 عقد - متغيرة الاتجاه',
          'wave': '1.1 إلى 1.4 متر (بحر خفيف إلى معتدل)',
          'moon': 'تربيع أول (مضاء 75%)',
          'fishing': 'أيام فساد (حركة مياه هادئة، يفضل الصيد المبكر)',
          'events': [
            {'time': '05:10 ص', 'type': 'مد (High)', 'height': '2.1 م', 'icon': Icons.arrow_upward},
            {'time': '11:30 ص', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '05:50 م', 'type': 'مد (High)', 'height': '2.3 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'الإثنين',
          'status': 'جزر مستقر (0.9 متر)',
          'wind': '12 عقدة - شمالية شرقية',
          'wave': '1.3 متر (بحر معتدل)',
          'moon': 'هلال متضائل (مضاء 60%)',
          'fishing': 'صيد متوسط',
          'events': [
            {'time': '12:10 ص', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
            {'time': '06:00 ص', 'type': 'مد (High)', 'height': '2.0 م', 'icon': Icons.arrow_upward},
            {'time': '12:20 م', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
            {'time': '06:40 م', 'type': 'مد (High)', 'height': '2.2 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'الثلاثاء',
          'status': 'مد مستقر (2.1 متر)',
          'wind': '14 عقدة - شمالية',
          'wave': '1.5 متر (بحر معتدل)',
          'moon': 'هلال متضائل (مضاء 45%)',
          'fishing': 'حركة مياه معتدلة',
          'events': [
            {'time': '01:00 ص', 'type': 'جزر (Low)', 'height': '1.0 م', 'icon': Icons.arrow_downward},
            {'time': '06:50 ص', 'type': 'مد (High)', 'height': '1.9 م', 'icon': Icons.arrow_upward},
            {'time': '01:10 م', 'type': 'جزر (Low)', 'height': '1.0 م', 'icon': Icons.arrow_downward},
            {'time': '07:30 م', 'type': 'مد (High)', 'height': '2.1 م', 'icon': Icons.arrow_upward},
          ]
        },
      ]
    },
    'ولاية خصب': {
      'status': 'مد عالي',
      'height': '2.5 متر',
      'wind': '8 عقد - متغيرة الاتجاه',
      'wave': '0.5 إلى 1.0 متر (بحر هادئ)',
      'moon': 'بدر (مضاء 98%)',
      'fishing': 'أيام حمل (ممتازة جداً لصيد الأسماك القاعية)',
      'spots': [
        const FlSpot(0, 0.4),
        const FlSpot(6, 2.8),
        const FlSpot(12, 0.5),
        const FlSpot(18, 2.6),
        const FlSpot(24, 0.6),
      ],
      'weekly': [
        {
          'day': 'اليوم (الأربعاء)',
          'status': 'مد عالي (2.5 متر)',
          'wind': '8 عقد - متغيرة الاتجاه',
          'wave': '0.5 إلى 1.0 متر (بحر هادئ)',
          'moon': 'بدر (مضاء 98%)',
          'fishing': 'أيام حمل (ممتازة جداً لصيد الأسماك القاعية)',
          'events': [
            {'time': '05:00 ص', 'type': 'جزر (Low)', 'height': '0.4 م', 'icon': Icons.arrow_downward},
            {'time': '11:20 ص', 'type': 'مد (High)', 'height': '2.8 م', 'icon': Icons.arrow_upward},
            {'time': '05:40 م', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
            {'time': '11:55 م', 'type': 'مد (High)', 'height': '2.7 م', 'icon': Icons.arrow_upward},
          ]
        },
        {
          'day': 'غداً (الخميس)',
          'status': 'مد مستقر (2.9 متر)',
          'wind': '6 عقد - شمالية غربية خفيفة',
          'wave': '0.4 إلى 0.8 متر (بحر هادئ جداً)',
          'moon': 'بدر تناقصي (مضاء 95%)',
          'fishing': 'ممتازة جداً للصيد في الخلجان ومسندم',
          'events': [
            {'time': '05:50 ص', 'type': 'جزر (Low)', 'height': '0.3 م', 'icon': Icons.arrow_downward},
            {'time': '12:10 م', 'type': 'مد (High)', 'height': '2.9 م', 'icon': Icons.arrow_upward},
            {'time': '06:30 م', 'type': 'جزر (Low)', 'height': '0.4 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الجمعة',
          'status': 'مد قادم (3.0 متر)',
          'wind': '7 عقد - متغيرة',
          'wave': '0.5 إلى 0.9 متر (بحر هادئ)',
          'moon': 'أحدب متضائل (مضاء 90%)',
          'fishing': 'أيام حمل قوية ومثالية للصيد',
          'events': [
            {'time': '12:45 ص', 'type': 'مد (High)', 'height': '2.8 م', 'icon': Icons.arrow_upward},
            {'time': '06:40 ص', 'type': 'جزر (Low)', 'height': '0.4 م', 'icon': Icons.arrow_downward},
            {'time': '01:00 م', 'type': 'مد (High)', 'height': '3.0 م', 'icon': Icons.arrow_upward},
            {'time': '07:20 م', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'السبت',
          'status': 'جزر قادم (0.5 متر)',
          'wind': '9 عقد - شرقية خفيفة',
          'wave': '0.6 إلى 1.0 متر (بحر خفيف)',
          'moon': 'أحدب متضائل (مضاء 85%)',
          'fishing': 'نشاط ممتاز للصيد البحري',
          'events': [
            {'time': '01:35 ص', 'type': 'مد (High)', 'height': '2.7 م', 'icon': Icons.arrow_upward},
            {'time': '07:30 ص', 'type': 'جزر (Low)', 'height': '0.5 م', 'icon': Icons.arrow_downward},
            {'time': '01:50 م', 'type': 'مد (High)', 'height': '2.8 م', 'icon': Icons.arrow_upward},
            {'time': '08:10 م', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الأحد',
          'status': 'مد مستقر (2.6 متر)',
          'wind': '8 عقد - غربية',
          'wave': '0.5 إلى 0.9 متر (بحر هادئ)',
          'moon': 'تربيع أول (مضاء 75%)',
          'fishing': 'أيام فساد (حركة مياه هادئة، ممتازة للجولات البحرية)',
          'events': [
            {'time': '02:25 ص', 'type': 'مد (High)', 'height': '2.6 م', 'icon': Icons.arrow_upward},
            {'time': '08:20 ص', 'type': 'جزر (Low)', 'height': '0.6 م', 'icon': Icons.arrow_downward},
            {'time': '02:40 م', 'type': 'مد (High)', 'height': '2.7 م', 'icon': Icons.arrow_upward},
            {'time': '09:00 م', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الإثنين',
          'status': 'جزر مستقر (0.7 متر)',
          'wind': '7 عقد - متغيرة',
          'wave': '0.6 متر (بحر هادئ)',
          'moon': 'هلال متضائل (مضاء 60%)',
          'fishing': 'صيد هادئ ومناسب',
          'events': [
            {'time': '03:15 ص', 'type': 'مد (High)', 'height': '2.5 م', 'icon': Icons.arrow_upward},
            {'time': '09:10 ص', 'type': 'جزر (Low)', 'height': '0.7 م', 'icon': Icons.arrow_downward},
            {'time': '03:30 م', 'type': 'مد (High)', 'height': '2.6 م', 'icon': Icons.arrow_upward},
            {'time': '09:50 م', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
          ]
        },
        {
          'day': 'الثلاثاء',
          'status': 'مد عالي (2.4 متر)',
          'wind': '9 عقد - شمالية',
          'wave': '0.7 متر (بحر هادئ)',
          'moon': 'هلال متضائل (مضاء 45%)',
          'fishing': 'حركة مياه جيدة',
          'events': [
            {'time': '04:05 ص', 'type': 'مد (High)', 'height': '2.4 م', 'icon': Icons.arrow_upward},
            {'time': '10:00 ص', 'type': 'جزر (Low)', 'height': '0.8 م', 'icon': Icons.arrow_downward},
            {'time': '04:20 م', 'type': 'مد (High)', 'height': '2.5 م', 'icon': Icons.arrow_upward},
            {'time': '10:40 م', 'type': 'جزر (Low)', 'height': '0.9 م', 'icon': Icons.arrow_downward},
          ]
        },
      ]
    },
  };

  @override
  Widget build(BuildContext context) {
    final currentData = regionsData[selectedRegion]!;
    final currentSpots = currentData['spots'] as List<FlSpot>;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواعيد المد والجزر - سلطنة عمان', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF006699),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'مشاركة عبر الواتساب',
            onPressed: () => _shareToWhatsApp(currentData),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildRegionSelectorCard(),
            const SizedBox(height: 15),
            _buildStatusCard(currentData),
            const SizedBox(height: 15),
            _buildWeatherAndSeaCard(currentData),
            const SizedBox(height: 15),
            _buildMoonAndFishingCard(currentData),
            const SizedBox(height: 20),
            _buildChartCard(currentSpots),
            const SizedBox(height: 20),
            _buildWeeklyForecastHeader(),
            const SizedBox(height: 10),
            _buildWeeklyEventsList(currentData['weekly']),
            const SizedBox(height: 30),
            _buildFooterCopyright(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildRegionSelectorCard() {
    bool isFavorite = favoriteRegion == selectedRegion;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: Color(0xFF006699)),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButton<String>(
                value: selectedRegion,
                isExpanded: true,
                underline: const SizedBox(),
                items: regionsData.keys.map((region) {
                  return DropdownMenuItem<String>(
                    value: region,
                    child: Text(region, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF006699))),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() {
                      selectedRegion = newValue;
                    });
                  }
                },
              ),
            ),
            IconButton(
              icon: Icon(
                isFavorite ? Icons.star : Icons.star_border,
                color: isFavorite ? Colors.amber : Colors.grey,
              ),
              tooltip: 'تعيين كموقع مفضل',
              onPressed: () {
                setState(() {
                  favoriteRegion = selectedRegion;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم تعيين $selectedRegion كموقعك المفضل!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(Map<String, dynamic> data) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.water, size: 40, color: Color(0xFF006699)),
            const SizedBox(height: 8),
            Text('الحالة الحالية: ${data['status']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 5),
            Text('مستوى الماء: ${data['height']} ($selectedRegion)', style: const TextStyle(fontSize: 15, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherAndSeaCard(Map<String, dynamic> data) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.air, color: Color(0xFF006699)),
                SizedBox(width: 8),
                Text('حالة الطقس والبحر', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF006699))),
              ],
            ),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.speed, size: 20, color: Colors.teal),
                const SizedBox(width: 8),
                Text('الرياح: ${data['wind']}', style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.waves, size: 20, color: Colors.blueAccent),
                const SizedBox(width: 8),
                Text('الأمواج: ${data['wave']}', style: const TextStyle(fontSize: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoonAndFishingCard(Map<String, dynamic> data) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.nightlight_round, color: Color(0xFF006699)),
                SizedBox(width: 8),
                Text('حالة القمر وأوقات الصيد (الحمل والفساد)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF006699))),
              ],
            ),
            const Divider(),
            Row(
              children: [
                const Icon(Icons.brightness_2, size: 20, color: Colors.amber),
                const SizedBox(width: 8),
                Text('حالة القمر: ${data['moon']}', style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.phishing, size: 20, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(child: Text('تقييم الصيد: ${data['fishing']}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(List<FlSpot> spots) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('مخطط الحركة (24 ساعة) - $selectedRegion', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: const Color(0xFF006699),
                      barWidth: 4,
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(0x33006699),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyForecastHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Text(
          'توقعات الأسبوع (7 أيام)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF006699)),
        ),
        Chip(
          label: Text('جدول أسبوعي كامل', style: TextStyle(color: Colors.white, fontSize: 11)),
          backgroundColor: Colors.teal,
        ),
      ],
    );
  }

  Widget _buildWeeklyEventsList(dynamic weeklyList) {
    return Column(
      children: Iterable.castFrom(weeklyList).map((dayData) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 3,
          child: ExpansionTile(
            initiallyExpanded: dayData['day'].toString().contains('اليوم'),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    dayData['day'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF006699)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline, color: Color(0xFF006699), size: 22),
                  tooltip: 'عرض تفاصيل طقس وبحر هذا اليوم',
                  onPressed: () => _showDayDetailsDialog(context, dayData),
                ),
              ],
            ),
            leading: const Icon(Icons.calendar_today, color: Color(0xFF006699)),
            children: Iterable.castFrom(dayData['events']).map((event) {
              return ListTile(
                leading: Icon(
                  event['icon'] as IconData,
                  color: event['type'].toString().contains('مد') ? Colors.blue : Colors.orange,
                ),
                title: Text(event['type'].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(event['time'].toString()),
                trailing: Text(
                  event['height'].toString(),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF006699)),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  void _showDayDetailsDialog(BuildContext context, Map<String, dynamic> dayData) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.wb_sunny, color: Color(0xFF006699)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تفاصيل: ${dayData['day']}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF006699)),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailRow(Icons.water, 'الحالة:', dayData['status'] ?? 'غير متوفر'),
                const Divider(),
                _detailRow(Icons.air, 'الرياح:', dayData['wind'] ?? 'غير متوفر'),
                const Divider(),
                _detailRow(Icons.waves, 'الأمواج:', dayData['wave'] ?? 'غير متوفر'),
                const Divider(),
                _detailRow(Icons.nightlight_round, 'حالة القمر:', dayData['moon'] ?? 'غير متوفر'),
                const Divider(),
                _detailRow(Icons.phishing, 'تقييم الصيد:', dayData['fishing'] ?? 'غير متوفر'),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006699),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF006699)),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(width: 6),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _buildFooterCopyright() {
    return Column(
      children: const [
        Divider(),
        SizedBox(height: 8),
        Text(
          'جميع الحقوق محفوظة © 2026',
          style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4),
        Text(
          'تصميم وتطوير: ماجد الغزالي',
          style: TextStyle(color: Color(0xFF006699), fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _shareToWhatsApp(Map<String, dynamic> data) {
    String shareText = '''
🌊 *تقرير مواعيد المد والجزر - سلطنة عمان* 🌊
📍 المنطقة: $selectedRegion
🔹 الحالة الحالية: ${data['status']} (${data['height']})
💨 الرياح: ${data['wind']}
🌊 الأمواج: ${data['wave']}
🌙 حالة القمر: ${data['moon']}
🎣 حالة الصيد: ${data['fishing']}
---
🛠️ تطوير: ماجد الغزالي
''';

    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ تفاصيل التقرير مع اسمك! يمكنك لصقه مباشرة في واتساب 📱'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 4),
      ),
    );
  }
}
