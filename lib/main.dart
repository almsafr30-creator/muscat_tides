import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MuscatTidesApp());
}

class MuscatTidesApp extends StatelessWidget {
  const MuscatTidesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ميناء مسقط ومواعيد المد والجزر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const TidesHomePage(),
    );
  }
}

class TidesHomePage extends StatefulWidget {
  const TidesHomePage({super.key});

  @override
  State<TidesHomePage> createState() => _TidesHomePageState();
}

class _TidesHomePageState extends State<TidesHomePage> {
  String selectedPort = "ميناء مسقط";
  
  // قائمة الموانئ الخمسة المطلوبة
  final List<String> ports = [
    "ميناء مسقط",
    "ميناء صلالة",
    "ميناء صحار",
    "ميناء الدقم",
    "ميناء خصب"
  ];

  // البيانات الاحتياطية الشاملة لضمان استقرار التشغيل المحلي وفي وضع عدم الاتصال
  final Map<String, dynamic> fallbackData = {
    "ميناء مسقط": {
      "status": "مد قادم",
      "height": "1.8 متر",
      "wind": "14 عقدة - شمالية غربية",
      "wave": "إلى 1.8 متر (بحر متوسط الموج)",
      "moon": "بدر (مضاء 98%) - مناسب جداً",
      "fishing": "أيام حمل (ممتازة جداً للصيد وحركة المياه قوية)",
      "spots": [[0, 0.6], [6, 2.1], [12, 0.8], [18, 2.3], [24, 0.7]],
      "weekly": [
        {
          "day": "اليوم (الأربعاء)",
          "status": "مد قادم (1.8 متر)",
          "wind": "14 عقدة - شمالية غربية",
          "wave": "إلى 1.8 متر (بحر متوسط الموج)",
          "moon": "بدر (مضاء 98%) - مناسب جداً",
          "fishing": "أيام حمل (ممتازة جداً للصيد وحركة المياه قوية)",
          "events": [
            {"time": "03:15 ص", "type": "جزر (Low)", "height": "0.6 م"},
            {"time": "09:40 ص", "type": "مد (High)", "height": "2.1 م"},
            {"time": "03:50 م", "type": "جزر (Low)", "height": "0.8 م"},
            {"time": "10:15 م", "type": "مد (High)", "height": "2.3 م"}
          ]
        },
        {
          "day": "غداً (الخميس)",
          "status": "مد مستقر (1.9 متر)",
          "wind": "12 عقدة - شمالية شرقية",
          "wave": "إلى 1.5 متر (بحر خفيف إلى معتدل)",
          "moon": "بدر تناقصي (مضاء 95%)",
          "fishing": "أيام حمل (جيدة جداً لصيد الأسماك الساحلية)",
          "events": [
            {"time": "04:00 ص", "type": "جزر (Low)", "height": "0.5 م"},
            {"time": "10:20 ص", "type": "مد (High)", "height": "2.2 م"},
            {"time": "04:30 م", "type": "جزر (Low)", "height": "0.7 م"},
            {"time": "11:00 م", "type": "مد (High)", "height": "2.4 م"}
          ]
        }
      ]
    },
    "ميناء صلالة": {
      "status": "مد قادم",
      "height": "1.6 متر",
      "wind": "10 عقد - جنوبية غربية",
      "wave": "1.4 متر",
      "moon": "بدر",
      "fishing": "جيدة",
      "spots": [[0, 0.5], [6, 1.8], [12, 0.7], [18, 2.0], [24, 0.6]],
      "weekly": [
        {
          "day": "اليوم (الأربعاء)",
          "status": "مد قادم (1.6 متر)",
          "wind": "10 عقد - جنوبية غربية",
          "wave": "1.4 متر",
          "moon": "بدر",
          "fishing": "جيدة",
          "events": [
            {"time": "04:00 ص", "type": "جزر", "height": "0.5 م"},
            {"time": "10:00 ص", "type": "مد", "height": "1.8 م"}
          ]
        }
      ]
    },
    "ميناء صحار": {
      "status": "جزر",
      "height": "0.4 متر",
      "wind": "8 عقد - شرقية",
      "wave": "1.0 متر",
      "moon": "بدر",
      "fishing": "متاحة",
      "spots": [[0, 0.4], [6, 1.5], [12, 0.5], [18, 1.7], [24, 0.4]],
      "weekly": [
        {
          "day": "اليوم (الأربعاء)",
          "status": "جزر (0.4 متر)",
          "wind": "8 عقد - شرقية",
          "wave": "1.0 متر",
          "moon": "بدر",
          "fishing": "متاحة",
          "events": [
            {"time": "05:00 ص", "type": "جزر", "height": "0.4 م"},
            {"time": "11:00 ص", "type": "مد", "height": "1.5 م"}
          ]
        }
      ]
    },
    "ميناء الدقم": {
      "status": "مد قادم",
      "height": "2.0 متر",
      "wind": "15 عقدة - شمالية",
      "wave": "2.0 متر",
      "moon": "بدر",
      "fishing": "ممتازة",
      "spots": [[0, 0.8], [6, 2.4], [12, 0.9], [18, 2.5], [24, 0.7]],
      "weekly": [
        {
          "day": "اليوم (الأربعاء)",
          "status": "مد قادم (2.0 متر)",
          "wind": "15 عقدة - شمالية",
          "wave": "2.0 متر",
          "moon": "بدر",
          "fishing": "ممتازة",
          "events": [
            {"time": "02:30 ص", "type": "جزر", "height": "0.8 م"},
            {"time": "08:30 ص", "type": "مد", "height": "2.4 م"}
          ]
        }
      ]
    },
    "ميناء خصب": {
      "status": "مد مستقر",
      "height": "1.5 متر",
      "wind": "6 عقد - هادئة",
      "wave": "0.8 متر",
      "moon": "بدر",
      "fishing": "متوسطة",
      "spots": [[0, 0.3], [6, 1.4], [12, 0.4], [18, 1.5], [24, 0.3]],
      "weekly": [
        {
          "day": "اليوم (الأربعاء)",
          "status": "مد مستقر (1.5 متر)",
          "wind": "6 عقد - هادئة",
          "wave": "0.8 متر",
          "moon": "بدر",
          "fishing": "متوسطة",
          "events": [
            {"time": "06:00 ص", "type": "جزر", "height": "0.3 م"},
            {"time": "12:00 ص", "type": "مد", "height": "1.4 م"}
          ]
        }
      ]
    }
  };

  // دالة جلب البيانات السحابية مباشرة من مستودع GitHub مع تجاوز التخزين المؤقت
  Future> fetchTidesData() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final url = Uri.parse('https://raw.githubusercontent.com/almsafr30-creator/muscat_tides/main/tides_data.json?v=$timestamp');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(utf8.decode(response.bodyBytes));
      } else {
        return fallbackData;
      }
    } catch (e) {
      return fallbackData;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ميناء مسقط ومواعيد المد والجزر', style: TextStyle(color: Colors.white, fontSize: 18)),
        backgroundColor: const Color(0xFF0F2C59),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder>(
        future: fetchTidesData(),
        builder: (context, snapshot) {
          // جلب بيانات الميناء المحدد بناءً على السحاب أو الاحتياطي
          final dataMap = snapshot.data ?? fallbackData;
          final currentPortData = dataMap[selectedPort] ?? fallbackData["ميناء مسقط"];
          final weeklyList = currentPortData["weekly"] as List? ?? [];

          return Column(
            children: [
              // شريط اختيار الموانئ الأفقية
              Container(
                height: 60,
                color: Colors.white,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: ports.length,
                  itemBuilder: (context, index) {
                    final port = ports[index];
                    final isSelected = port == selectedPort;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedPort = port;
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF0F2C59) : Colors.grey[200],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          port,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // المحتوى الرئيسي للميناء المختار
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12.0),
                  children: [
                    // بطاقة الحالة الحالية
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(selectedPort, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F2C59))),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(6)),
                                  child: Text(currentPortData["status"] ?? "", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            Text("🌊 حالة البحر: ${currentPortData["wave"] ?? ""}"),
                            const SizedBox(height: 6),
                            Text("💨 الرياح: ${currentPortData["wind"] ?? ""}"),
                            const SizedBox(height: 6),
                            Text("🌙 حالة القمر: ${currentPortData["moon"] ?? ""}"),
                            const SizedBox(height: 6),
                            Text("🎣 الصيد: ${currentPortData["fishing"] ?? ""}"),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // التوقعات الأسبوعية اليومية
                    const Text("التوقعات اليومية والأسبوعية:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 8),

                    ...weeklyList.map((dayItem) {
                      final events = dayItem["events"] as List? ?? [];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ExpansionTile(
                          title: Text(dayItem["day"] ?? "", style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(dayItem["status"] ?? ""),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("💨 الرياح: ${dayItem["wind"] ?? ""}"),
                                  Text("🌊 الموج: ${dayItem["wave"] ?? ""}"),
                                  Text("🌙 القمر: ${dayItem["moon"] ?? ""}"),
                                  Text("🎣 الصيد: ${dayItem["fishing"] ?? ""}"),
                                  const Divider(),
                                  const Text("مواعيد المد والجزر:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                                  const SizedBox(height: 5),
                                  ...events.map((e) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("${e["type"]}"),
                                        Text("${e["time"]} (الارتفاع: ${e["height"]})", style: const TextStyle(fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  )),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
