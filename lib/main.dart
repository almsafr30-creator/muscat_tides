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
