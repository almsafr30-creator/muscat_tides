import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ملاحظة: تأكد من وضع هذه المتغيرات داخل كلاس _TidesHomePageState لديك
class _TidesHomePageState extends State<TidesHomePage> {
  String selectedPort = "ميناء مسقط";
  List<String> ports = ["ميناء مسقط", "ميناء صلالة", "ميناء الدقم", "ميناء صحار"]; // أو الموانئ المعتمدة لديك

  // بيانات افتراضية احتياطية (Fallback) في حال عدم اتصال الإنترنت
  final Map<String, dynamic> fallbackData = {
    "ميناء مسقط": {
      "tides": []
    }
  };

  // دالة جلب بيانات المد والجزر من السحابة مع منع التخزين المؤقت
  Future> fetchTidesData() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final url = Uri.parse('https://raw.githubusercontent.com/almsafr30-creator/muscat_tides/main/tides_data.json?v=$timestamp');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return json.decode(response.body);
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
        title: const Text('ميناء مسقط ومواعيد المد والجزر'),
        backgroundColor: const Color(0xFF0F2C59),
      ),
      body: FutureBuilder>(
        future: fetchTidesData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final dataMap = snapshot.data ?? fallbackData;
          final currentPortData = dataMap[selectedPort] ?? fallbackData["ميناء مسقط"];

          return Column(
            children: [
              // قائمة اختيار الموانئ الأفقية
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: ports.length,
                  itemBuilder: (context, index) {
                    final port = ports[index];
                    final isSelected = port == selectedPort;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected ? const Color(0xFF0F2C59) : Colors.grey[200],
                          foregroundColor: isSelected ? Colors.white : Colors.black,
                        ),
                        onPressed: () {
                          setState(() {
                            selectedPort = port;
                          });
                        },
                        child: Text(port),
                      ),
                    );
                  },
                ),
              ),
              // عرض اسم الميناء المحدد
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  selectedPort,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F2C59)),
                ),
              ),
              // باقي محتوى الصفحة لعرض بيانات المد والجزر
              Expanded(
                child: Center(
                  child: Text("البيانات جاهزة للعرض للميناء: $selectedPort"),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// تعريف وهمي لـ TidesHomePage إن لم يكن موجوداً عندك بهذا الاسم تماماً
class TidesHomePage extends StatefulWidget {
  const TidesHomePage({super.key});

  @override
  State<TidesHomePage> createState() => _TidesHomePageState();
}
