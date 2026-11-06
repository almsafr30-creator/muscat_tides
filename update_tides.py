import json
import datetime

def generate_daily_tides():
    today = datetime.date.today()
    days_ar = ["الإثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت", "الأحد"]
    
    ports = ["ميناء مسقط", "ميناء صلالة", "ميناء صحار", "ميناء الدقم"]
    
    data = {}
    
    for port in ports:
        weekly_list = []
        for i in range(7):
            current_date = today + datetime.timedelta(days=i)
            day_name = days_ar[current_date.weekday()]
            
            if i == 0:
                day_title = f"اليوم ({day_name})"
            elif i == 1:
                day_title = f"غداً ({day_name})"
            else:
                day_title = day_name
                
            weekly_list.append({
                "day": day_title,
                "status": "مد قادم (1.8 متر)",
                "wind": "12 عقدة - شمالية شرقية",
                "wave": "1.2 متر (بحر معتدل)",
                "moon": "بدر (مضاء 95%)",
                "fishing": "أيام حمل (مناسبة جداً للصيد)",
                "events": [
                    {"time": "03:30 ص", "type": "جزر (Low)", "height": "0.6 م"},
                    {"time": "09:50 ص", "type": "مد (High)", "height": "2.1 م"},
                    {"time": "04:10 م", "type": "جزر (Low)", "height": "0.7 م"},
                    {"time": "10:30 م", "type": "مد (High)", "height": "2.3 م"}
                ]
            })
            
        data[port] = {
            "status": "مد قادم",
            "height": "1.8 متر",
            "wind": "14 عقدة - شمالية غربية",
            "wave": "1.2 إلى 1.8 متر (بحر متوسط الموج)",
            "moon": "بدر (مضاء 98%)",
            "fishing": "أيام حمل (ممتازة للصيد)",
            "spots": [[0, 0.6], [6, 2.1], [12, 0.8], [18, 2.3], [24, 0.7]],
            "weekly": weekly_list
        }

    with open("tides_data.json", "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print("تم تحديث توقعات الـ 7 أيام لجميع الموانئ بنجاح!")

if __name__ == "__main__":
    generate_daily_tides()
