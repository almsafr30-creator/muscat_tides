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

  @override
  void initState() {
    super.initState();
    fetchTidesData();
  }

  Future<void> fetchTidesData() async {
    try {
      // ⚠️ استبدل YOUR_GITHUB_USERNAME باسك الحقيقي على غيت هب
      final url = Uri.parse('https://raw.githubusercontent.com/YOUR_GITHUB_USERNAME/muscat_tides/main/tides_data.json');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final decodedData = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          regionsData = decodedData;
          isLoading = false;
        });
      } else {
        throw Exception('فشل في التحميل');
      }
    } catch (e) {
      setState(() {
        regionsData = {
          'ميناء مسقط': {
            'status': 'مد قادم (وضع غير متصل)',
            'height': '1.8 متر',
            'wind': '14 عقدة',
            'wave': '1.5 متر',
            'moon': 'بدر',
            'fishing': 'أيام حمل',
            'spots': [[0, 0.6], [12, 2.1], [24, 0.7]],
            'weekly': []
          }
        };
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
              Text('جاري جلب أحدث بيانات المد والجزر...', style: TextStyle(color: Color(0xFF006699), fontWeight: FontWeight.bold)),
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
                Text('حالة الطقس والبحر', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color
