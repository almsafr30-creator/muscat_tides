name: Auto Update Tides Data

on:
  schedule:
    # يعمل تلقائياً كل يوم في منتصف الليل بتوقيت UTC (الساعة 4 صباحاً بتوقيت سلطنة عمان)
    - cron: '0 0 * * *'
  workflow_dispatch: # يسمح لك بتشغيل التحديث يدوياً متى ما أردت من لوحة تحكم GitHub

jobs:
  update-data:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.10'

      - name: Run update script
        run: |
          python update_tides.py

      - name: Commit and push updated data
        run: |
          git config --global user.name 'Majid AlGhazali Bot'
          git config --global user.email 'actions@github.com'
          git add tides_data.json
          git commit -m "تحديث تلقائي لبيانات المد والجزر والتواريخ [skip ci]" || echo "لا توجد تغيرات جديدة"
          git push
