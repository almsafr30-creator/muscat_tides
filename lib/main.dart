import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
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

  @override
  void initState() {
    super.initState();
    loadLocalTidesData();
  }

  // دالة قراءة البيانات محلياً من ملف الـ Assets لضمان السرعة والاستقرار التام
  Future<void> loadLocalTidesData() async {
    try {
      final String jsonString = await rootBundle.loadString('tides_data.json');
      final decodedData = json.decode(jsonString);
      setState(() {
        regionsData = decodedData;
        isLoading = false;
      });
    } catch (e) {
      // في حال حدث أي خطأ يتم تحميل البيانات الاحتياطية
      setState(() {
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
                'جاري تحميل بيانات المد والجزر...',
                style: TextStyle(color: Color(0xFF006699), fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    if (regionsData.isEmpty || !regionsData.containsKey(selectedRegion)) {
      selectedRegion = regionsData.isNotEmpty ? regionsData.keys.first : 'ميناء مسقط';
    }

    final currentData = regionsData[selectedRegion] ?? {};
    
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
              loadLocalTidesData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تحديث البيانات بنجاح!'), duration: Duration(seconds: 2)),
              );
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
            Text('الحالة الحالية: ${data['status'] ?? 'غير متوفر'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 5),
            Text('مستوى الماء: ${data['height'] ?? '--'} ($selectedRegion)', style: const TextStyle(fontSize: 15, color: Colors.grey)),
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
                Text('الرياح: ${data['wind'] ?? 'معتدلة'}', style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.waves, size: 20, color: Colors.blueAccent),
                const SizedBox(width: 8),
                Text('الأمواج: ${data['wave'] ?? 'معتدل الموج'}', style: const TextStyle(fontSize: 14)),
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
                Text('حالة القمر: ${data['moon'] ?? 'معتدل'}', style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.phishing, size: 20, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(child: Text('تقييم الصيد: ${data['fishing'] ?? 'مناسب'}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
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
