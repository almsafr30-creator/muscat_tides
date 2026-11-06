import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MuscatTidesApp());
}

class MuscatTidesApp extends StatelessWidget {
  const MuscatTidesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ميناء مسقط ومواعيد المد والجزر',
      theme: ThemeData(
        primarySwatch: Colors.blue,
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
  final List<String> ports = ["ميناء مسقط", "ميناء صلالة", "ميناء الدقم", "ميناء صحار"];

  // بيانات افتراضية احتياطية (Fallback)
  final Map<String, dynamic> fallbackData = {
    "ميناء مسقط": {
      "tides": []
    },
    "ميناء صلالة": {
      "tides": []
    },
    "ميناء الدقم": {
      "tides": []
    },
    "ميناء صحار": {
      "tides": []
    }
  };

  // دالة جلب بيانات المد والجزر مبسطة بدون أنواع معقدة
  Future fetchTidesData() async {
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
      body: FutureBuilder(
        future: fetchTidesData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final dataMap = (snapshot.data ?? fallbackData) as Map<String, dynamic>;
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
              // محتوى الصفحة
              Expanded(
                child: Center(
                  child: Text("البيانات جاهزة للعرض للميناء: $selectedPort\nعدد المد والجزر المسجل: ${currentPortData['tides']?.length ?? 0}"),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
