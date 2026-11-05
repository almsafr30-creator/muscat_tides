import json
from datetime import datetime

# قراءة ملف البيانات الحالي
try:
    with open('tides_data.json', 'r', encoding='utf-8') as f:
        data = json.load(f)
except Exception as e:
    print(f"خطأ في قراءة الملف: {e}")
    exit(1)

# الحصول على تاريخ اليوم وتنسيقه باللغة العربية
now = datetime.now()
days_map = {
    0: "الإثنين",
    1: "الثلاثاء",
    2: "الأربعاء",
    3: "الخميس",
    4: "الجمعة",
    5: "السبت",
    6: "الأحد"
}
current_day_name = days_map[now.weekday()]

# مثال لتحديث التواريخ أو تدوير أيام الأسبوع تلقائياً في ميناء مسقط والموانئ الأخرى
if "ميناء مسقط" in data and "weekly" in data["ميناء مسقط"]:
    # تحديث تسمية اليوم الأول ليكون متوافقاً مع اليوم الحالي للحاسوب/السيرفر
    data["ميناء مسقط"]["weekly"][0]["day"] = f"اليوم ({current_day_name})"
    
    # تحديث حالة عامة أو إضافة طابع زمني للتحديث الأخير إذا رغبت
    print(f"تم تحديث بيانات ميناء مسقط بنجاح ليوم: {current_day_name}")

# حفظ الملف بعد التحديث
with open('tides_data.json', 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=4)

print("تم تنفيذ التحديث السحابي الآلي بنجاح وحفظ ملف tides_data.json!")
