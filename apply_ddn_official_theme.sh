#!/bin/bash
set -e

echo "💜 ddnbd.com-এর অফিশিয়াল Deep Purple থিম অ্যাপ্লাই হচ্ছে..."

# 1. DDN Official Purple Drawables
cat << 'INNER' > app/src/main/res/drawable/bg_package_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="135"
        android:startColor="#7E22CE"
        android:centerColor="#581C87"
        android:endColor="#3B0764"
        android:type="linear" />
    <corners android:radius="20dp" />
    <stroke android:width="1.2dp" android:color="#A855F7" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_dark_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#310663" />
    <corners android:radius="18dp" />
    <stroke android:width="1dp" android:color="#4C1D95" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_active_session_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#3B0764" />
    <corners android:radius="18dp" />
    <stroke android:width="1.5dp" android:color="#E879F9" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_login_gradient.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="135"
        android:startColor="#220249"
        android:centerColor="#4C1D95"
        android:endColor="#7E22CE"
        android:type="linear" />
</shape>
INNER

# 2. Update activity_main.xml colors to Official DDN Deep Purple (#220249 / #2B0459)
sed -i 's/#0B101D/#220249/g' app/src/main/res/layout/activity_main.xml
sed -i 's/#0F172A/#2B0459/g' app/src/main/res/layout/activity_main.xml
sed -i 's/#8B5CF6/#C084FC/g' app/src/main/res/layout/activity_main.xml
sed -i 's/#38BDF8/#E879F9/g' app/src/main/res/layout/activity_main.xml

# 3. Update MainActivity.kt Default Theme Palette to Official DDN Purple
sed -i 's/Triple("#4A148C", "#006064", "#8B5CF6")/Triple("#7E22CE", "#3B0764", "#C084FC")/g' app/src/main/java/com/akter/ddntracker/MainActivity.kt
sed -i 's/1. DDN Royal Purple & Cyan (Default)/1. DDN Official Deep Purple (Default)/g' app/src/main/java/com/akter/ddntracker/MainActivity.kt

git add .
git commit -m "Apply official ddnbd.com deep royal purple theme across all screens"
git push
echo "✅ ডান! অফিশিয়াল DDN পার্পল থিমসহ নতুন APK GitHub Actions-এ বিল্ড হচ্ছে।"
