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
            {"time": "09:10 ص
