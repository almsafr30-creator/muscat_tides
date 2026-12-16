import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

const String kGitHubTidesUrl =
    'https://raw.githubusercontent.com/almsafr30-creator/muscat_tides/refs/heads/main/tides_data.json';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MuscatTidesApp());
}

class MuscatTidesApp extends StatelessWidget {
  const MuscatTidesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مواقيت المد والجزر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF061421),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00B4D8),
          brightness: Brightness.dark,
        ),
        cardColor: const Color(0xFF0D253A),
        useMaterial3: true,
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
  Map<String, dynamic> _tidesData = {};
  List<String> _ports = [];
  String _selectedPort = '';
  bool _isLoading = true;
  bool _isOnlineData = false;
  String _sourceLabel = 'جاري تحميل البيانات...';
  String _lastUpdatedText = 'غير متوفر بعد';

  @override
  void initState() {
    super.initState();
    _loadTidesData();
  }

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year.toString();
    final hour24 = dt.hour;
    final period = hour24 >= 12 ? 'م' : 'ص';
    final hour12 = (hour24 % 12 == 0 ? 12 : hour24 % 12)
        .toString()
        .padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/$year - $hour12:$minute $period';
  }

  String _extractDataBaseDate(Map<String, dynamic> data) {
    for (final value in data.values) {
      if (value is Map<String, dynamic> && value['weekly'] is List) {
        final weekly = value['weekly'] as List;
        if (weekly.isNotEmpty && weekly.first is Map<String, dynamic>) {
          final firstDay =
              (weekly.first as Map<String, dynamic>)['day']?.toString() ?? '';
          if (firstDay.isNotEmpty) {
            return firstDay;
          }
        }
      }
    }
    return '';
  }

  Future<void> _loadTidesData() async {
    setState(() {
      _isLoading = true;
    });

    Map<String, dynamic>? loadedData;
    bool fromNetwork = false;

    // 1. الجلب المباشر من GitHub مع منع الكاش القديم
    try {
      final cacheBuster = DateTime.now().millisecondsSinceEpoch;
      final uri = Uri.parse('$kGitHubTidesUrl?t=$cacheBuster');
      final response = await http
          .get(uri, headers: {'Cache-Control': 'no-cache'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> && decoded.isNotEmpty) {
          loadedData = decoded;
          fromNetwork = true;
        }
      }
    } catch (_) {
      // في حال عدم توفر الإنترنت ننتقل للنسخة المحلية الاحتياطية
    }

    // 2. النسخة المحلية الاحتياطية من assets
    if (loadedData == null) {
      try {
        final localJsonStr = await rootBundle.loadString('tides_data.json');
        final decoded = json.decode(localJsonStr);
        if (decoded is Map<String, dynamic>) {
          loadedData = decoded;
          fromNetwork = false;
        }
      } catch (e) {
        debugPrint('خطأ في قراءة النسخة المحلية: $e');
      }
    }

    if (!mounted) return;

    if (loadedData != null && loadedData.isNotEmpty) {
      final portList = loadedData.keys.toList();
      final nextPort =
          portList.contains(_selectedPort) ? _selectedPort : portList.first;
      final baseDay = _extractDataBaseDate(loadedData);
      final nowFormatted = _formatDateTime(DateTime.now());

      setState(() {
        _tidesData = loadedData!;
        _ports = portList;
        _selectedPort = nextPort;
        _isOnlineData = fromNetwork;
        _sourceLabel = fromNetwork
            ? 'محدث تلقائياً من GitHub'
            : 'النسخة المحلية الاحتياطية (بدون إنترنت)';
        _lastUpdatedText = baseDay.isNotEmpty
            ? 'آخر تحديث: $nowFormatted  |  $baseDay'
            : 'آخر تحديث: $nowFormatted';
        _isLoading = false;
      });
    } else {
      setState(() {
        _sourceLabel = 'تعذر تحميل بيانات المد والجزر';
        _lastUpdatedText = 'آخر تحديث: غير متاح';
        _isLoading = false;
      });
    }
  }

  List<FlSpot> _parseSpots(dynamic rawSpots) {
    if (rawSpots is! List) return [];
    final spots = <FlSpot>[];
    for (final item in rawSpots) {
      if (item is List && item.length >= 2) {
        final x = double.tryParse(item[0].toString());
        final y = double.tryParse(item[1].toString());
        if (x != null && y != null) {
          spots.add(FlSpot(x, y));
        }
      }
    }
    return spots;
  }

  void _showDayDetailsDialog(
    BuildContext context,
    String portName,
    Map<String, dynamic> dayMap,
    Map<String, dynamic> portData,
  ) {
    final events = (dayMap['events'] is List)
        ? (dayMap['events'] as List)
        : const [];

    final wind = dayMap['wind'] ?? portData['wind'] ?? '-';
    final wave = dayMap['wave'] ?? portData['wave'] ?? '-';
    final moon = dayMap['moon'] ?? portData['moon'] ?? '-';
    final fishing = dayMap['fishing'] ?? portData['fishing'] ?? '-';
    final status = dayMap['status'] ?? portData['status'] ?? '-';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D253A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Text(
                    dayMap['day']?.toString() ?? 'تفاصيل اليوم',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF48CAE4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$portName — $status',
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  const Divider(height: 22, color: Colors.white12),
                  _infoRow(Icons.air, 'حركة الرياح', wind.toString()),
                  _infoRow(Icons.waves, 'ارتفاع الموج', wave.toString()),
                  _infoRow(Icons.nightlight_round, 'طور القمر', moon.toString()),
                  _infoRow(
                    Icons.phishing,
                    'أيام الحمل والفساد / الصيد',
                    fishing.toString(),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'مواعيد المد والجزر وارتفاعاتها:',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF90E0EF),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (events.isEmpty)
                    const Text(
                      'لا توجد تفاصيل ساعات مسجلة لهذا اليوم.',
                      style: TextStyle(color: Colors.white60),
                    )
                  else
                    ...events.map((ev) {
                      final evMap = (ev is Map<String, dynamic>)
                          ? ev
                          : <String, dynamic>{};
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF061421),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              evMap['type']?.toString() ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${evMap['time'] ?? ''}  |  ${evMap['height'] ?? ''}',
                              style: const TextStyle(color: Color(0xFF48CAE4)),
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0096C7),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('إغلاق'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF48CAE4)),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.white),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final portData = (_tidesData[_selectedPort] is Map<String, dynamic>)
        ? _tidesData[_selectedPort] as Map<String, dynamic>
        : <String, dynamic>{};

    final weeklyList = (portData['weekly'] is List)
        ? (portData['weekly'] as List)
        : const [];

    final spots = _parseSpots(portData['spots']);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مواعيد المد والجزر'),
          backgroundColor: const Color(0xFF0A2A43),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              onPressed: _loadTidesData,
              tooltip: 'تحديث الآن',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _tidesData.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_sourceLabel),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadTidesData,
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadTidesData,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      _isOnlineData
                                          ? Icons.cloud_done
                                          : Icons.offline_pin,
                                      size: 18,
                                      color: _isOnlineData
                                          ? const Color(0xFF4ADE80)
                                          : const Color(0xFFFBBF24),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _sourceLabel,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: _isOnlineData
                                              ? const Color(0xFF4ADE80)
                                              : const Color(0xFFFBBF24),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.update,
                                      size: 16,
                                      color: Colors.white60,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _lastUpdatedText,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedPort,
                          decoration: const InputDecoration(
                            labelText: 'اختر الميناء',
                            border: OutlineInputBorder(),
                          ),
                          items: _ports
                              .map(
                                (port) => DropdownMenuItem<String>(
                                  value: port,
                                  child: Text(port),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedPort = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  portData['status']?.toString() ?? '',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF48CAE4),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('الرياح: ${portData['wind'] ?? '-'}'),
                                Text('الموج: ${portData['wave'] ?? '-'}'),
                                Text('القمر: ${portData['moon'] ?? '-'}'),
                                Text('الصيد: ${portData['fishing'] ?? '-'}'),
                              ],
                            ),
                          ),
                        ),
                        if (spots.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 180,
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: LineChart(
                                  LineChartData(
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: spots,
                                        isCurved: true,
                                        barWidth: 3,
                                        color: const Color(0xFF48CAE4),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        const Text(
                          'توقعات الأسبوع',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...weeklyList.map((dayItem) {
                          final dayMap = (dayItem is Map<String, dynamic>)
                              ? dayItem
                              : <String, dynamic>{};
                          final events = (dayMap['events'] is List)
                              ? (dayMap['events'] as List)
                              : const [];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ExpansionTile(
                              title: Text(
                                dayMap['day']?.toString() ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                dayMap['status']?.toString() ?? '',
                              ),
                              children: [
                                ...events.map((ev) {
                                  final evMap = (ev is Map<String, dynamic>)
                                      ? ev
                                      : <String, dynamic>{};
                                  return ListTile(
                                    dense: true,
                                    title: Text(
                                      evMap['type']?.toString() ?? '',
                                    ),
                                    trailing: Text(
                                      '${evMap['time'] ?? ''}  |  ${evMap['height'] ?? ''}',
                                    ),
                                  );
                                }),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    4,
                                    14,
                                    12,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFF48CAE4),
                                        side: const BorderSide(
                                          color: Color(0xFF0096C7),
                                        ),
                                      ),
                                      onPressed: () => _showDayDetailsDialog(
                                        context,
                                        _selectedPort,
                                        dayMap,
                                        portData,
                                      ),
                                      icon: const Icon(Icons.waves, size: 18),
                                      label: const Text(
                                        'تفاصيل اليوم (الرياح، المد والجزر، الحمل والفساد)',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
      ),
    );
  }
}
