import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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
  Map<String, dynamic> regionsData = {};
  bool isLoading = true;

  // البيانات الاحتياطية الشاملة لجميع الموانئ لـ 7 أيام كاملة
  final Map<String, dynamic> fallbackData = {
    "ميناء مسقط": {
      "status": "مد قادم",
      "height": "1.8 متر",
      "wind": "14 عقدة - شمالية غربية",
      "wave": "1.2 إلى 1.8 متر (بحر متوسط الموج)",
      "moon": "بدر (مضاء 98%) - مناسب جداً",
      "fishing": "أيام حمل (ممتازة جداً للصيد وحركة المياه قوية)",
      "spots": [[0, 0.6], [6, 2.1], [12, 0.8], [18, 2.3], [24, 0.7]],
      "weekly": [
        {
          "day": "اليوم",
          "status": "مد قادم (1.8 متر)",
          "wind": "14 عقدة - شمالية غربية",
          "wave": "1.2 إلى 1.8 متر",
          "moon": "بدر (مضاء 98%)",
          "fishing": "أيام حمل (ممتازة جداً للصيد)",
          "events": [
            {"time": "03:15 ص", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "09:40 ص", "type": "مد (High)", "height": "2.1 م"},
            {"time": "03:50 م", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "10:15 م", "type": "مد (High)", "height": "2.3 م"}
          ]
        },
        {
          "day": "غداً",
          "status": "مد مستقر (1.9 متر)",
          "wind": "12 عقدة - شمالية شرقية",
          "wave": "1.0 إلى 1.5 متر",
          "moon": "بدر تناقصي (95%)",
          "fishing": "أيام حمل (جيدة جداً للصيد)",
          "events": [
            {"time": "04:00 ص", "type": "جزر (Low)", "height": "0.5 م"},
            {"time": "10:20 ص", "type": "مد (High)", "height": "2.2 م"},
            {"time": "04:30 م", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "11:00 م", "type": "مد (High)", "height": "2.4 م"}
          ]
        },
        {
          "day": "الجمعة",
          "status": "جزر جاري (0.7 متر)",
          "wind": "10 عقد - شمالية خفيفة",
          "wave": "0.8 متر",
          "moon": "أحدب متضائل (90%)",
          "fishing": "أيام حمل (مواتية للصيد)",
          "events": [
            {"time": "04:45 ص", "type": "جزر (Low)", "height": "0.4 م"},
            {"time": "11:05 ص", "type": "مد (High)", "height": "2.3 م"},
            {"time": "05:15 م", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "11:45 م", "type": "مد (High)", "height": "2.5 م"}
          ]
        },
        {
          "day": "السبت",
          "status": "مد عالي (2.2 متر)",
          "wind": "15 عقدة - غربية نشطة",
          "wave": "1.5 متر",
          "moon": "أحدب (85%)",
          "fishing": "انتقال لفترة الفساد",
          "events": [
            {"time": "05:30 ص", "type": "جزر (Low)", "height": "0.5 م"},
            {"time": "11:50 ص", "type": "مد (High)", "height": "2.2 م"},
            {"time": "06:00 م", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "11:59 م", "type": "مد (High)", "height": "2.4 م"}
          ]
        },
        {
          "day": "الأحد",
          "status": "جزر قادم (0.6 متر)",
          "wind": "11 عقدة - شرقية",
          "wave": "1.0 متر",
          "moon": "تربيع أول (75%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "12:20 ص", "type": "مد (High)", "height": "2.4 م"},
            {"time": "06:15 ص", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "12:35 م", "type": "مد (High)", "height": "2.1 م"},
            {"time": "06:45 م", "type": "جزر (Low)", "height": "0.8 م"}
          ]
        },
        {
          "day": "الإثنين",
          "status": "مد مستقر (2.0 متر)",
          "wind": "9 عقد",
          "wave": "0.8 متر",
          "moon": "هلال (60%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "01:00 ص", "type": "مد (High)", "height": "2.3 م"},
            {"time": "07:00 ص", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "01:20 م", "type": "مد (High)", "height": "2.0 م"},
            {"time": "07:30 م", "type": "جزر (Low)", "height": "0.9 م"}
          ]
        },
        {
          "day": "الثلاثاء",
          "status": "جزر جاري (0.8 متر)",
          "wind": "13 عقدة",
          "wave": "1.2 متر",
          "moon": "هلال (45%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "01:45 ص", "type": "مد (High)", "height": "2.2 م"},
            {"time": "07:50 ص", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "02:10 م", "type": "مد (High)", "height": "1.9 م"},
            {"time": "08:20 م", "type": "جزر (Low)", "height": "1.0 م"}
          ]
        }
      ]
    },
    "ميناء صلالة": {
      "status": "جزر جاري",
      "height": "0.9 متر",
      "wind": "18 عقدة - جنوبية غربية",
      "wave": "2.0 إلى 2.5 متر",
      "moon": "بدر (مضاء 98%)",
      "fishing": "أيام فساد",
      "spots": [[0, 1.8], [6, 0.5], [12, 1.9], [18, 0.6], [24, 1.7]],
      "weekly": [
        {
          "day": "اليوم",
          "status": "جزر جاري (0.9 متر)",
          "wind": "18 عقدة",
          "wave": "2.0 متر",
          "moon": "بدر (98%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "02:30 ص", "type": "مد (High)", "height": "1.9 م"},
            {"time": "08:50 ص", "type": "جزر (Low)", "height": "0.5 م"},
            {"time": "03:10 م", "type": "مد (High)", "height": "2.0 م"},
            {"time": "09:40 م", "type": "جزر (Low)", "height": "0.6 م"}
          ]
        },
        {
          "day": "غداً",
          "status": "مد قادم (1.8 متر)",
          "wind": "16 عقدة",
          "wave": "1.8 متر",
          "moon": "بدر تناقصي (95%)",
          "fishing": "حركة معتدلة",
          "events": [
            {"time": "03:15 ص", "type": "مد (High)", "height": "1.8 م"},
            {"time": "09:30 ص", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "03:50 م", "type": "مد (High)", "height": "1.9 م"},
            {"time": "10:20 م", "type": "جزر (Low)", "height": "0.7 م"}
          ]
        },
        {
          "day": "الجمعة",
          "status": "مد مستقر (2.0 متر)",
          "wind": "14 عقدة",
          "wave": "1.5 متر",
          "moon": "أحدب (90%)",
          "fishing": "صيد ممتاز",
          "events": [
            {"time": "04:00 ص", "type": "مد (High)", "height": "2.0 م"},
            {"time": "10:10 ص", "type": "جزر (Low)", "height": "0.5 م"},
            {"time": "04:30 م", "type": "مد (High)", "height": "2.1 م"},
            {"time": "11:00 م", "type": "جزر (Low)", "height": "0.6 م"}
          ]
        },
        {
          "day": "السبت",
          "status": "جزر قادم (0.8 متر)",
          "wind": "12 عقدة",
          "wave": "1.2 متر",
          "moon": "أحدب (85%)",
          "fishing": "جيدة جداً",
          "events": [
            {"time": "04:45 ص", "type": "جزر (Low)", "height": "0.5 م"},
            {"time": "11:00 ص", "type": "مد (High)", "height": "1.9 م"},
            {"time": "05:15 م", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "11:30 م", "type": "مد (High)", "height": "2.0 م"}
          ]
        },
        {
          "day": "الأحد",
          "status": "مد عالي (2.1 متر)",
          "wind": "10 عقد",
          "wave": "1.0 متر",
          "moon": "تربيع أول (75%)",
          "fishing": "أيام حمل",
          "events": [
            {"time": "05:20 ص", "type": "مد (High)", "height": "2.1 م"},
            {"time": "11:40 ص", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "06:00 م", "type": "مد (High)", "height": "2.2 م"},
            {"time": "11:55 م", "type": "جزر (Low)", "height": "0.5 م"}
          ]
        },
        {
          "day": "الإثنين",
          "status": "جزر جاري (0.6 متر)",
          "wind": "11 عقدة",
          "wave": "1.1 متر",
          "moon": "هلال (60%)",
          "fishing": "ممتازة",
          "events": [
            {"time": "06:00 ص", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "12:15 م", "type": "مد (High)", "height": "2.0 م"},
            {"time": "06:30 م", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "11:45 م", "type": "مد (High)", "height": "2.1 م"}
          ]
        },
        {
          "day": "الثلاثاء",
          "status": "مد قادم (1.9 متر)",
          "wind": "13 عقدة",
          "wave": "1.3 متر",
          "moon": "هلال (45%)",
          "fishing": "جيدة",
          "events": [
            {"time": "06:40 ص", "type": "مد (High)", "height": "1.9 م"},
            {"time": "01:00 م", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "07:10 م", "type": "مد (High)", "height": "2.0 م"},
            {"time": "11:55 م", "type": "جزر (Low)", "height": "0.6 م"}
          ]
        }
      ]
    },
    "ميناء صحار": {
      "status": "مد مستقر",
      "height": "2.0 متر",
      "wind": "10 عقد - شرقية خفيفة",
      "wave": "0.8 متر",
      "moon": "بدر (مضاء 98%)",
      "fishing": "أيام حمل",
      "spots": [[0, 1.0], [6, 2.4], [12, 0.9], [18, 2.2], [24, 1.1]],
      "weekly": [
        {
          "day": "اليوم",
          "status": "مد مستقر (2.0 متر)",
          "wind": "10 عقد",
          "wave": "0.8 متر",
          "moon": "بدر (98%)",
          "fishing": "أيام حمل",
          "events": [
            {"time": "03:10 ص", "type": "مد (High)", "height": "2.3 م"},
            {"time": "09:10 ص", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "03:40 م", "type": "مد (High)", "height": "2.4 م"},
            {"time": "10:30 م", "type": "جزر (Low)", "height": "0.9 م"}
          ]
        },
        {
          "day": "غداً",
          "status": "مد عالي (2.2 متر)",
          "wind": "11 عقدة",
          "wave": "1.0 متر",
          "moon": "بدر (95%)",
          "fishing": "أيام حمل",
          "events": [
            {"time": "03:50 ص", "type": "مد (High)", "height": "2.2 م"},
            {"time": "09:50 ص", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "04:20 م", "type": "مد (High)", "height": "2.3 م"},
            {"time": "11:15 م", "type": "جزر (Low)", "height": "0.8 م"}
          ]
        },
        {
          "day": "الجمعة",
          "status": "جزر قادم (0.7 متر)",
          "wind": "9 عقد",
          "wave": "0.7 متر",
          "moon": "أحدب (90%)",
          "fishing": "ممتازة",
          "events": [
            {"time": "04:30 ص", "type": "مد (High)", "height": "2.1 م"},
            {"time": "10:30 ص", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "05:00 م", "type": "مد (High)", "height": "2.2 م"},
            {"time": "12:00 م", "type": "جزر (Low)", "height": "0.7 م"}
          ]
        },
        {
          "day": "السبت",
          "status": "مد مستقر (2.1 متر)",
          "wind": "12 عقدة",
          "wave": "1.1 متر",
          "moon": "أحدب (85%)",
          "fishing": "جيدة",
          "events": [
            {"time": "05:10 ص", "type": "مد (High)", "height": "2.0 م"},
            {"time": "11:10 ص", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "05:40 م", "type": "مد (High)", "height": "2.1 م"},
            {"time": "12:40 م", "type": "جزر (Low)", "height": "0.8 م"}
          ]
        },
        {
          "day": "الأحد",
          "status": "جزر جاري (0.8 متر)",
          "wind": "10 عقد",
          "wave": "0.9 متر",
          "moon": "تربيع (75%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "05:50 ص", "type": "مد (High)", "height": "1.9 م"},
            {"time": "11:50 ص", "type": "جزر (Low)", "height": "0.9 م"},
            {"time": "06:20 م", "type": "مد (High)", "height": "2.0 م"},
            {"time": "01:20 م", "type": "جزر (Low)", "height": "0.8 م"}
          ]
        },
        {
          "day": "الإثنين",
          "status": "مد قادم (1.9 متر)",
          "wind": "8 عقد",
          "wave": "0.6 متر",
          "moon": "هلال (60%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "06:30 ص", "type": "مد (High)", "height": "1.8 م"},
            {"time": "12:30 م", "type": "جزر (Low)", "height": "0.9 م"},
            {"time": "07:00 م", "type": "مد (High)", "height": "1.9 م"},
            {"time": "02:00 م", "type": "جزر (Low)", "height": "0.9 م"}
          ]
        },
        {
          "day": "الثلاثاء",
          "status": "مد قادم (0.9 متر)",
          "wind": "11 عقدة",
          "wave": "1.0 متر",
          "moon": "هلال (45%)",
          "fishing": "معتدلة",
          "events": [
            {"time": "07:10 ص", "type": "مد (High)", "height": "1.7 م"},
            {"time": "01:10 م", "type": "جزر (Low)", "height": "1.0 م"},
            {"time": "07:40 م", "type": "مد (High)", "height": "1.8 م"},
            {"time": "02:45 م", "type": "جزر (Low)", "height": "0.9 م"}
          ]
        }
      ]
    },
    "ميناء الدقم": {
      "status": "جزر قادم",
      "height": "1.2 متر",
      "wind": "15 عقدة",
      "wave": "1.5 متر",
      "moon": "بدر (مضاء 98%)",
      "fishing": "أيام حمل",
      "spots": [[0, 2.1], [6, 0.8], [12, 2.3], [18, 0.7], [24, 2.0]],
      "weekly": [
        {
          "day": "اليوم",
          "status": "جزر قادم (1.2 متر)",
          "wind": "15 عقدة",
          "wave": "1.5 متر",
          "moon": "بدر (98%)",
          "fishing": "أيام حمل",
          "events": [
            {"time": "01:50 ص", "type": "مد (High)", "height": "2.1 م"},
            {"time": "08:10 ص", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "02:40 م", "type": "مد (High)", "height": "2.2 م"},
            {"time": "09:00 م", "type": "جزر (Low)", "height": "0.7 م"}
          ]
        },
        {
          "day": "غداً",
          "status": "مد قادم (2.0 متر)",
          "wind": "14 عقدة",
          "wave": "1.4 متر",
          "moon": "بدر (95%)",
          "fishing": "أيام حمل",
          "events": [
            {"time": "02:30 ص", "type": "مد (High)", "height": "2.0 م"},
            {"time": "08:50 ص", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "03:20 م", "type": "مد (High)", "height": "2.1 م"},
            {"time": "09:40 م", "type": "جزر (Low)", "height": "0.6 م"}
          ]
        },
        {
          "day": "الجمعة",
          "status": "مد عالي (2.2 متر)",
          "wind": "12 عقدة",
          "wave": "1.2 متر",
          "moon": "أحدب (90%)",
          "fishing": "ممتازة",
          "events": [
            {"time": "03:10 ص", "type": "مد (High)", "height": "2.2 م"},
            {"time": "09:30 ص", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "04:00 م", "type": "مد (High)", "height": "2.3 م"},
            {"time": "10:20 م", "type": "جزر (Low)", "height": "0.5 م"}
          ]
        },
        {
          "day": "السبت",
          "status": "جزر جاري (0.7 متر)",
          "wind": "13 عقدة",
          "wave": "1.3 متر",
          "moon": "أحدب (85%)",
          "fishing": "جيدة",
          "events": [
            {"time": "03:50 ص", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "10:10 ص", "type": "مد (High)", "height": "2.1 م"},
            {"time": "04:40 م", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "11:00 م", "type": "مد (High)", "height": "2.0 م"}
          ]
        },
        {
          "day": "الأحد",
          "status": "مد مستقر (2.1 متر)",
          "wind": "11 عقدة",
          "wave": "1.1 متر",
          "moon": "تربيع (75%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "04:30 ص", "type": "مد (High)", "height": "2.1 م"},
            {"time": "10:50 ص", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "05:20 م", "type": "مد (High)", "height": "2.2 م"},
            {"time": "11:40 م", "type": "جزر (Low)", "height": "0.7 م"}
          ]
        },
        {
          "day": "الإثنين",
          "status": "جزر قادم (0.8 متر)",
          "wind": "10 عقد",
          "wave": "1.0 متر",
          "moon": "هلال (60%)",
          "fishing": "أيام فساد",
          "events": [
            {"time": "05:10 ص", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "11:30 ص", "type": "مد (High)", "height": "2.0 م"},
            {"time": "06:00 م", "type": "جزر (Low)", "height": "0.9 م"},
            {"time": "12:15 م", "type": "مد (High)", "height": "1.9 م"}
          ]
        },
        {
          "day": "الثلاثاء",
          "status": "مد قادم (1.9 متر)",
          "wind": "12 عقدة",
          "wave": "1.2 متر",
          "moon": "هلال (45%)",
          "fishing": "معتدلة",
          "events": [
            {"time": "05:50 ص", "type": "مد (High)", "height": "1.9 م"},
            {"time": "12:10 م", "type": "جزر (Low)", "height": "0.9 م"},
            {"time": "06:40 م", "type": "مد (High)", "height": "1.8 م"},
            {"time": "01:00 م", "type": "جزر (Low)", "height": "1.0 م"}
          ]
        }
      ]
    }
  };

  @override
  void initState() {
    super.initState();
    fetchTidesData();
  }

  // استخدام الرابط الصحيح والدائم للـ Raw بدون رموز مؤقتة منتهية
  Future<void> fetchTidesData() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final url = Uri.parse('https://raw.githubusercontent.com/almsafr30-creator/muscat_tides/main/tides_data.json?v=$timestamp');
      
      final response = await http.get(
        url,
        headers: {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      if (response.statusCode == 200) {
        final decodedData = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          regionsData = decodedData;
          isLoading = false;
        });
      } else {
        setState(() {
          regionsData = fallbackData;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        regionsData = fallbackData;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(color: Color(0xFF006699)),
              SizedBox(height: 16),
              Text(
                'جاري جلب أحدث بيانات المد والجزر...',
                style: TextStyle(color: Color(0xFF006699), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    if (!regionsData.containsKey(selectedRegion)) {
      selectedRegion = regionsData.keys.first;
    }

    final currentData = regionsData[selectedRegion]!;
    
    List<dynamic> rawSpots = currentData['spots'] ?? [[0, 1], [24, 1]];
    List<FlSpot> currentSpots = rawSpots.map<FlSpot>((spot) {
      return FlSpot((spot[0] as num).toDouble(), (spot[1] as num).toDouble());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواعيد المد والجزر - سلطنة عمان', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF006699),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث البيانات',
            onPressed: () {
              setState(() => isLoading = true);
              fetchTidesData();
            },
          ),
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
            _buildWeeklyEventsList(currentData['weekly'] ?? []),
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
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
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
          label: Text('تحديث سحابي آلي', style: TextStyle(color: Colors.white, fontSize: 11)),
          backgroundColor: Colors.teal,
        ),
      ],
    );
  }

  Widget _buildWeeklyEventsList(List<dynamic> weeklyList) {
    if (weeklyList.isEmpty) {
      return const Center(child: Text('لا توجد توقعات أسبوعية متاحة حالياً'));
    }
    return Column(
      children: weeklyList.map((dayData) {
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
            children: (dayData['events'] as List<dynamic>).map((event) {
              bool isHigh = event['type'].toString().contains('مد');
              return ListTile(
                leading: Icon(
                  isHigh ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isHigh ? Colors.blue : Colors.orange,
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
