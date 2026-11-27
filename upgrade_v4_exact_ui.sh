#!/bin/bash
set -e

echo "🎨 DDN USER PORTAL (Exact Dark-Navy Pro UI + 6 Bottom Tabs + Dual Bar Chart + Live Speed Graph) তৈরি হচ্ছে..."

mkdir -p app/src/main/java/com/akter/ddntracker
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/drawable

# 1. Dark Navy & DDN Purple/Cyan Drawables
cat << 'INNER' > app/src/main/res/drawable/bg_package_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="0"
        android:startColor="#4A148C"
        android:centerColor="#311B92"
        android:endColor="#006064"
        android:type="linear" />
    <corners android:radius="20dp" />
    <stroke android:width="1dp" android:color="#33FFFFFF" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_dark_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#151C2C" />
    <corners android:radius="18dp" />
    <stroke android:width="1dp" android:color="#232D42" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_active_session_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#132229" />
    <corners android:radius="18dp" />
    <stroke android:width="1.5dp" android:color="#00E676" />
</shape>
INNER

cat << 'INNER' > app/src/main/res/drawable/bg_pill_badge.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#26FFFFFF" />
    <corners android:radius="14dp" />
</shape>
INNER

# 2. Custom Dual Bar Chart View (DailyBarChartView.kt - হুবহু ১ম স্ক্রিনশটের মতো Down/Up বার চার্ট)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/DailyBarChartView.kt
package com.akter.ddntracker

import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import kotlin.math.max

data class DailyBarItem(
    val label: String, // e.g. "27/11"
    val downMb: Float,
    val upMb: Float
)

class DailyBarChartView @JvmOverloads constructor(
    context: Context, attrs: AttributeSet? = null
) : View(context, attrs) {

    private var items: List<DailyBarItem> = emptyList()

    private val downPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#38BDF8") // Sky Blue Down bar
        style = Paint.Style.FILL
    }
    private val upPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#F97316") // Orange Up bar
        style = Paint.Style.FILL
    }
    private val axisTextPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#94A3B8")
        textSize = 26f
    }
    private val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#1E293B")
        strokeWidth = 2f
    }

    fun setData(newItems: List<DailyBarItem>) {
        items = newItems.takeLast(12)
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        val leftPad = 85f
        val bottomPad = 50f
        val topPad = 24f
        val chartH = h - bottomPad - topPad
        val chartW = w - leftPad - 16f

        val maxVal = max(100f, items.maxOfOrNull { max(it.downMb, it.upMb) }?.times(1.15f) ?: 1024f)

        // Y-axis labels (0, mid, max)
        val maxLabel = if (maxVal >= 1024f) String.format("%.1fG", maxVal / 1024f) else "${maxVal.toInt()}M"
        val midLabel = if (maxVal / 2f >= 1024f) String.format("%.1fG", (maxVal / 2f) / 1024f) else "${(maxVal / 2f).toInt()}M"

        canvas.drawText(maxLabel, 8f, topPad + 18f, axisTextPaint)
        canvas.drawText(midLabel, 8f, topPad + chartH / 2f + 8f, axisTextPaint)
        canvas.drawText("0", 24f, topPad + chartH, axisTextPaint)

        canvas.drawLine(leftPad, topPad, w - 16f, topPad, gridPaint)
        canvas.drawLine(leftPad, topPad + chartH / 2f, w - 16f, topPad + chartH / 2f, gridPaint)
        canvas.drawLine(leftPad, topPad + chartH, w - 16f, topPad + chartH, gridPaint)

        if (items.isEmpty()) return

        val slotW = chartW / items.size
        val barW = (slotW * 0.28f).coerceIn(10f, 26f)

        items.forEachIndexed { idx, item ->
            val centerX = leftPad + slotW * idx + slotW / 2f

            val downH = (item.downMb / maxVal) * chartH
            val upH = (item.upMb / maxVal) * chartH

            val downRect = RectF(centerX - barW - 3f, topPad + chartH - downH, centerX - 3f, topPad + chartH)
            val upRect = RectF(centerX + 3f, topPad + chartH - upH, centerX + barW + 3f, topPad + chartH)

            canvas.drawRoundRect(downRect, 6f, 6f, downPaint)
            canvas.drawRoundRect(upRect, 6f, 6f, upPaint)

            axisTextPaint.textAlign = Paint.Align.CENTER
            canvas.drawText(item.label, centerX, h - 12f, axisTextPaint)
            axisTextPaint.textAlign = Paint.Align.LEFT
        }
    }
}
INNER

# 3. Updated SpeedGraphView.kt (হুবহু ২য় স্ক্রিনশটের মতো ভ্যালু লেবেলসহ গ্রিন লাইন গ্রাফ)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/SpeedGraphView.kt
package com.akter.ddntracker

import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import kotlin.math.max

class SpeedGraphView @JvmOverloads constructor(
    context: Context, attrs: AttributeSet? = null
) : View(context, attrs) {

    private val samples = ArrayDeque<Float>(12)

    private val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#10B981")
        strokeWidth = 5f
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }
    private val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#34D399")
        style = Paint.Style.FILL
    }
    private val valTextPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#34D399")
        textSize = 24f
        textAlign = Paint.Align.CENTER
    }
    private val axisPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#64748B")
        textSize = 24f
    }
    private val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#1E293B")
        strokeWidth = 2f
    }

    init {
        repeat(9) { samples.addLast(0f) }
    }

    fun addSpeedSample(kbps: Float) {
        if (samples.size >= 9) samples.removeFirst()
        samples.addLast(kbps)
        postInvalidateOnAnimation()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        val leftPad = 75f
        val topPad = 36f
        val bottomPad = 24f
        val chartH = h - topPad - bottomPad
        val chartW = w - leftPad - 24f

        val maxKbps = max(500f, (samples.maxOrNull() ?: 500f) * 1.25f)
        val maxLbl = if (maxKbps >= 1024f) String.format("%.0fM", maxKbps / 1024f) else "${maxKbps.toInt()}K"
        val midLbl = if (maxKbps / 2f >= 1024f) String.format("%.1fM", (maxKbps / 2f) / 1024f) else "${(maxKbps / 2f).toInt()}K"

        canvas.drawText(maxLbl, 8f, topPad + 8f, axisPaint)
        canvas.drawText(midLbl, 8f, topPad + chartH / 2f + 8f, axisPaint)
        canvas.drawText("0", 24f, topPad + chartH, axisPaint)

        canvas.drawLine(leftPad, topPad, w - 16f, topPad, gridPaint)
        canvas.drawLine(leftPad, topPad + chartH / 2f, w - 16f, topPad + chartH / 2f, gridPaint)
        canvas.drawLine(leftPad, topPad + chartH, w - 16f, topPad + chartH, gridPaint)

        val list = samples.toList()
        if (list.size < 2) return
        val stepX = chartW / (list.size - 1)
        val path = Path()

        list.forEachIndexed { i, v ->
            val x = leftPad + i * stepX
            val y = topPad + chartH - (v / maxKbps) * chartH
            if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
        }
        canvas.drawPath(path, linePaint)

        list.forEachIndexed { i, v ->
            val x = leftPad + i * stepX
            val y = topPad + chartH - (v / maxKbps) * chartH
            canvas.drawCircle(x, y, 7f, dotPaint)
            val ptLbl = if (v >= 1024f) String.format("%.1fM", v / 1024f) else String.format("%.0fK", v)
            canvas.drawText(ptLbl, x, y - 14f, valTextPaint)
        }
    }
}
INNER

# 4. activity_main.xml (হুবহু PLUSNET CARE স্ক্রিনশটগুলোর মতো 6-Tab Bottom Nav + Top Bar + All Views)
cat << 'INNER' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<RelativeLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/rootDarkContainer"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#0B101D">

    <!-- Top Fixed App Bar (Logo + DDN USER PORTAL + Theme, Refresh, Logout Icons) -->
    <LinearLayout
        android:id="@+id/topBar"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="#0F172A"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="16dp"
        android:paddingVertical="12dp">

        <com.google.android.material.card.MaterialCardView
            android:layout_width="42dp"
            android:layout_height="42dp"
            app:cardCornerRadius="12dp"
            app:cardElevation="2dp">
            <ImageView
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:scaleType="centerCrop"
                android:src="@drawable/app_logo" />
        </com.google.android.material.card.MaterialCardView>

        <LinearLayout
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="12dp"
            android:layout_weight="1"
            android:orientation="vertical">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="DDN USER PORTAL"
                android:textColor="#FFFFFF"
                android:textSize="16.5sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/tvTopSubtitle"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="Online • Connecting..."
                android:textColor="#38BDF8"
                android:textSize="12sp" />
        </LinearLayout>

        <TextView
            android:id="@+id/btnTopTheme"
            android:layout_width="38dp"
            android:layout_height="38dp"
            android:gravity="center"
            android:text="🎨"
            android:textSize="18sp" />

        <TextView
            android:id="@+id/btnTopRefresh"
            android:layout_width="38dp"
            android:layout_height="38dp"
            android:gravity="center"
            android:text="🔄"
            android:textColor="#FFFFFF"
            android:textSize="18sp" />

        <TextView
            android:id="@+id/btnTopLogout"
            android:layout_width="38dp"
            android:layout_height="38dp"
            android:gravity="center"
            android:text="🚪"
            android:textSize="18sp" />
    </LinearLayout>

    <!-- Thin Accent Line below Top Bar -->
    <View
        android:id="@+id/topAccentLine"
        android:layout_width="match_parent"
        android:layout_height="2dp"
        android:layout_below="@id/topBar"
        android:background="#8B5CF6" />

    <!-- Main Scrollable Content Area above Bottom Nav -->
    <androidx.swiperefreshlayout.widget.SwipeRefreshLayout
        android:id="@+id/swipeRefresh"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:layout_above="@id/bottomNavBar"
        android:layout_below="@id/topAccentLine">

        <androidx.core.widget.NestedScrollView
            android:layout_width="match_parent"
            android:layout_height="match_parent">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:orientation="vertical"
                android:padding="14dp">

                <!-- ==================== TAB 1: HOME ==================== -->
                <LinearLayout
                    android:id="@+id/viewHome"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:visibility="visible">

                    <!-- Package Gradient Card -->
                    <LinearLayout
                        android:id="@+id/cardPackageHero"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:background="@drawable/bg_package_card"
                        android:gravity="center_vertical"
                        android:orientation="horizontal"
                        android:padding="20dp">

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:orientation="vertical">

                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="CURRENT PACKAGE"
                                android:textColor="#CBD5E1"
                                android:textSize="11.5sp"
                                android:textStyle="bold" />

                            <TextView
                                android:id="@+id/tvHomePackageName"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="4dp"
                                android:text="15Mbps LitePlus"
                                android:textColor="#FFFFFF"
                                android:textSize="23sp"
                                android:textStyle="bold" />

                            <TextView
                                android:id="@+id/tvHomeOnlineBadge"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="8dp"
                                android:text="● ONLINE • Active"
                                android:textColor="#4ADE80"
                                android:textSize="13sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <TextView
                            android:id="@+id/tvHomeBillAmount"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:background="@drawable/bg_pill_badge"
                            android:paddingHorizontal="16dp"
                            android:paddingVertical="10dp"
                            android:text="৳650.0"
                            android:textColor="#FFFFFF"
                            android:textSize="16sp"
                            android:textStyle="bold" />
                    </LinearLayout>

                    <!-- 2-Column Row: Expiry Date & Live Speed -->
                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:orientation="horizontal"
                        android:weightSum="2">

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_marginEnd="6dp"
                            android:layout_weight="1"
                            android:background="@drawable/bg_dark_card"
                            android:orientation="vertical"
                            android:padding="16dp">

                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="📅  Expiry Date"
                                android:textColor="#94A3B8"
                                android:textSize="12.5sp" />

                            <TextView
                                android:id="@+id/tvHomeExpiry"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="8dp"
                                android:text="Dec 15, 2026"
                                android:textColor="#FFFFFF"
                                android:textSize="16sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_marginStart="6dp"
                            android:layout_weight="1"
                            android:background="@drawable/bg_dark_card"
                            android:orientation="vertical"
                            android:padding="16dp">

                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="⚡  Live Speed"
                                android:textColor="#94A3B8"
                                android:textSize="12.5sp" />

                            <TextView
                                android:id="@+id/tvHomeLiveSpeed"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="8dp"
                                android:text="0.0 KB/s ↓"
                                android:textColor="#34D399"
                                android:textSize="16sp"
                                android:textStyle="bold" />
                        </LinearLayout>
                    </LinearLayout>

                    <!-- This Month Total Usage Card -->
                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:background="@drawable/bg_dark_card"
                        android:orientation="vertical"
                        android:padding="18dp">

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:gravity="center_vertical"
                            android:orientation="horizontal">
                            <TextView
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_weight="1"
                                android:text="This Month Total Usage"
                                android:textColor="#FFFFFF"
                                android:textSize="15.5sp"
                                android:textStyle="bold" />
                            <TextView
                                android:id="@+id/tvHomeMonthTotal"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="0.00 MB"
                                android:textColor="#34D399"
                                android:textSize="17sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="14dp"
                            android:orientation="horizontal"
                            android:weightSum="2">

                            <LinearLayout
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_weight="1"
                                android:orientation="vertical">
                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="Total Download"
                                    android:textColor="#94A3B8"
                                    android:textSize="12sp" />
                                <TextView
                                    android:id="@+id/tvHomeMonthDown"
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:layout_marginTop="2dp"
                                    android:text="0.00 MB"
                                    android:textColor="#38BDF8"
                                    android:textSize="16sp"
                                    android:textStyle="bold" />
                            </LinearLayout>

                            <LinearLayout
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_weight="1"
                                android:gravity="end"
                                android:orientation="vertical">
                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="Total Upload"
                                    android:textColor="#94A3B8"
                                    android:textSize="12sp" />
                                <TextView
                                    android:id="@+id/tvHomeMonthUp"
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:layout_marginTop="2dp"
                                    android:text="0.00 MB"
                                    android:textColor="#F97316"
                                    android:textSize="16sp"
                                    android:textStyle="bold" />
                            </LinearLayout>
                        </LinearLayout>
                    </LinearLayout>

                    <!-- Daily Data Dual Bar Chart Card -->
                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:background="@drawable/bg_dark_card"
                        android:orientation="vertical"
                        android:padding="16dp">

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:gravity="center_vertical"
                            android:orientation="horizontal">
                            <LinearLayout
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_weight="1"
                                android:orientation="vertical">
                                <TextView
                                    android:id="@+id/tvChartMonthTitle"
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="Usage of November 2026"
                                    android:textColor="#FFFFFF"
                                    android:textSize="15.5sp"
                                    android:textStyle="bold" />
                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="Daily Data Breakdown"
                                    android:textColor="#94A3B8"
                                    android:textSize="12sp" />
                            </LinearLayout>
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="● Down   ● Up"
                                android:textColor="#38BDF8"
                                android:textSize="12sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <com.akter.ddntracker.DailyBarChartView
                            android:id="@+id/dailyBarChart"
                            android:layout_width="match_parent"
                            android:layout_height="200dp"
                            android:layout_marginTop="12dp" />
                    </LinearLayout>
                </LinearLayout>

                <!-- ==================== TAB 2: SPEED & SESSIONS ==================== -->
                <LinearLayout
                    android:id="@+id/viewSpeed"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:visibility="gone">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="horizontal"
                        android:weightSum="2">

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_marginEnd="6dp"
                            android:layout_weight="1"
                            android:background="@drawable/bg_dark_card"
                            android:orientation="vertical"
                            android:padding="16dp">
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="⬇️ Download Speed"
                                android:textColor="#94A3B8"
                                android:textSize="12sp" />
                            <TextView
                                android:id="@+id/tvSpeedTabDown"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="6dp"
                                android:text="0.0 KB/s"
                                android:textColor="#FFFFFF"
                                android:textSize="18sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_marginStart="6dp"
                            android:layout_weight="1"
                            android:background="@drawable/bg_dark_card"
                            android:orientation="vertical"
                            android:padding="16dp">
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="⬆️ Upload Speed"
                                android:textColor="#94A3B8"
                                android:textSize="12sp" />
                            <TextView
                                android:id="@+id/tvSpeedTabUp"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="6dp"
                                android:text="0.0 KB/s"
                                android:textColor="#FFFFFF"
                                android:textSize="18sp"
                                android:textStyle="bold" />
                        </LinearLayout>
                    </LinearLayout>

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:background="@drawable/bg_dark_card"
                        android:orientation="vertical"
                        android:padding="16dp">

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:orientation="horizontal">
                            <TextView
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_weight="1"
                                android:text="Live Speed Graph"
                                android:textColor="#FFFFFF"
                                android:textSize="15.5sp"
                                android:textStyle="bold" />
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="● LIVE"
                                android:textColor="#10B981"
                                android:textSize="12.5sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <com.akter.ddntracker.SpeedGraphView
                            android:id="@+id/liveLineGraph"
                            android:layout_width="match_parent"
                            android:layout_height="170dp"
                            android:layout_marginTop="10dp" />
                    </LinearLayout>

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="16dp"
                        android:layout_marginBottom="8dp"
                        android:text="Session Log (Live &amp; Previous Sessions)"
                        android:textColor="#FFFFFF"
                        android:textSize="15.5sp"
                        android:textStyle="bold" />

                    <LinearLayout
                        android:id="@+id/llSpeedSessionsContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical" />
                </LinearLayout>

                <!-- ==================== TAB 3: PAYMENTS ==================== -->
                <LinearLayout
                    android:id="@+id/viewPayments"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:visibility="gone">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:gravity="center_vertical"
                        android:orientation="horizontal">
                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:orientation="vertical">
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="Payment &amp; Billing History"
                                android:textColor="#FFFFFF"
                                android:textSize="17sp"
                                android:textStyle="bold" />
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:text="Fetched from DDN Billing Portal"
                                android:textColor="#94A3B8"
                                android:textSize="12sp" />
                        </LinearLayout>
                        <TextView
                            android:id="@+id/tvPaymentCountBadge"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:background="@drawable/bg_pill_badge"
                            android:paddingHorizontal="12dp"
                            android:paddingVertical="6dp"
                            android:text="0 Records"
                            android:textColor="#34D399"
                            android:textSize="12sp"
                            android:textStyle="bold" />
                    </LinearLayout>

                    <LinearLayout
                        android:id="@+id/llPaymentsContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:orientation="vertical" />
                </LinearLayout>

                <!-- ==================== TAB 4: COMPLAIN / TICKETS ==================== -->
                <LinearLayout
                    android:id="@+id/viewComplain"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:visibility="gone">

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="Support &amp; Complain Categories"
                        android:textColor="#FFFFFF"
                        android:textSize="17sp"
                        android:textStyle="bold" />

                    <LinearLayout
                        android:id="@+id/llTicketsContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:orientation="vertical" />
                </LinearLayout>

                <!-- ==================== TAB 5: CLOUD (DDN BUCKET + MONTH DRILLDOWN) ==================== -->
                <LinearLayout
                    android:id="@+id/viewCloud"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:visibility="gone">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:background="@drawable/bg_package_card"
                        android:orientation="vertical"
                        android:padding="18dp">

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:gravity="center_vertical"
                            android:orientation="horizontal">
                            <LinearLayout
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_weight="1"
                                android:orientation="vertical">
                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="☁️ Monthly Usage Cloud"
                                    android:textColor="#FFFFFF"
                                    android:textSize="16.5sp"
                                    android:textStyle="bold" />
                                <TextView
                                    android:id="@+id/tvCloudFolderPath"
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="Bucket: DDN/"
                                    android:textColor="#CBD5E1"
                                    android:textSize="12sp" />
                            </LinearLayout>
                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:background="@drawable/bg_pill_badge"
                                android:paddingHorizontal="10dp"
                                android:paddingVertical="5dp"
                                android:text="AUTO SYNC"
                                android:textColor="#FFFFFF"
                                android:textSize="11sp"
                                android:textStyle="bold" />
                        </LinearLayout>

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="12dp"
                            android:background="#26000000"
                            android:gravity="center_vertical"
                            android:orientation="horizontal"
                            android:padding="12dp">
                            <LinearLayout
                                android:layout_width="0dp"
                                android:layout_height="wrap_content"
                                android:layout_weight="1"
                                android:orientation="vertical">
                                <TextView
                                    android:id="@+id/tvCloudEmail"
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="Not Connected"
                                    android:textColor="#FFFFFF"
                                    android:textSize="13.5sp"
                                    android:textStyle="bold" />
                                <TextView
                                    android:id="@+id/tvCloudLastSync"
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:text="Tap button to connect Gmail"
                                    android:textColor="#94A3B8"
                                    android:textSize="11.5sp" />
                            </LinearLayout>
                            <Button
                                android:id="@+id/btnCloudPickGmail"
                                android:layout_width="wrap_content"
                                android:layout_height="36dp"
                                android:backgroundTint="#FFFFFF"
                                android:text="Gmail"
                                android:textAllCaps="false"
                                android:textColor="#311B92"
                                android:textSize="12sp"
                                android:textStyle="bold"
                                app:cornerRadius="10dp" />
                        </LinearLayout>

                        <Button
                            android:id="@+id/btnCloudSyncNow"
                            android:layout_width="match_parent"
                            android:layout_height="44dp"
                            android:layout_marginTop="12dp"
                            android:backgroundTint="#26FFFFFF"
                            android:text="🔄 Sync Today's Usage Now"
                            android:textAllCaps="false"
                            android:textColor="#34D399"
                            android:textSize="13.5sp"
                            android:textStyle="bold"
                            app:cornerRadius="12dp" />
                    </LinearLayout>

                    <TextView
                        android:id="@+id/tvCloudSectionTitle"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="16dp"
                        android:layout_marginBottom="8dp"
                        android:text="Saved Monthly Usage (Tap a month to view dates)"
                        android:textColor="#FFFFFF"
                        android:textSize="14.5sp"
                        android:textStyle="bold" />

                    <LinearLayout
                        android:id="@+id/llCloudMonthsContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:orientation="vertical" />
                </LinearLayout>

                <!-- ==================== TAB 6: PROFILE & ABOUT ==================== -->
                <LinearLayout
                    android:id="@+id/viewProfile"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="vertical"
                    android:visibility="gone">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:background="@drawable/bg_dark_card"
                        android:gravity="center"
                        android:orientation="vertical"
                        android:padding="22dp">

                        <com.google.android.material.card.MaterialCardView
                            android:layout_width="76dp"
                            android:layout_height="76dp"
                            app:cardCornerRadius="20dp">
                            <ImageView
                                android:layout_width="match_parent"
                                android:layout_height="match_parent"
                                android:scaleType="centerCrop"
                                android:src="@drawable/app_logo" />
                        </com.google.android.material.card.MaterialCardView>

                        <TextView
                            android:id="@+id/tvProfName"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="12dp"
                            android:text="AKTER HOSSAIN"
                            android:textColor="#FFFFFF"
                            android:textSize="19sp"
                            android:textStyle="bold" />

                        <TextView
                            android:id="@+id/tvProfEmail"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="4dp"
                            android:text="user@gmail.com"
                            android:textColor="#34D399"
                            android:textSize="13sp" />
                    </LinearLayout>

                    <LinearLayout
                        android:id="@+id/llProfileDetailsContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="12dp"
                        android:orientation="vertical" />
                </LinearLayout>

            </LinearLayout>
        </androidx.core.widget.NestedScrollView>
    </androidx.swiperefreshlayout.widget.SwipeRefreshLayout>

    <!-- Bottom Navigation Bar (6 Tabs matching PLUSNET CARE screenshot) -->
    <LinearLayout
        android:id="@+id/bottomNavBar"
        android:layout_width="match_parent"
        android:layout_height="64dp"
        android:layout_alignParentBottom="true"
        android:background="#0F172A"
        android:gravity="center"
        android:orientation="horizontal"
        android:weightSum="6">

        <TextView
            android:id="@+id/navHome"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:gravity="center"
            android:text="⊞\nHome"
            android:textColor="#34D399"
            android:textSize="11.5sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/navSpeed"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:gravity="center"
            android:text="⚡\nSpeed"
            android:textColor="#94A3B8"
            android:textSize="11.5sp" />

        <TextView
            android:id="@+id/navPayments"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:gravity="center"
            android:text="🧾\nPayments"
            android:textColor="#94A3B8"
            android:textSize="11.5sp" />

        <TextView
            android:id="@+id/navComplain"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:gravity="center"
            android:text="🎫\nComplain"
            android:textColor="#94A3B8"
            android:textSize="11.5sp" />

        <TextView
            android:id="@+id/navCloud"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:gravity="center"
            android:text="☁️\nCloud"
            android:textColor="#94A3B8"
            android:textSize="11.5sp" />

        <TextView
            android:id="@+id/navProfile"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:gravity="center"
            android:text="👤\nProfile"
            android:textColor="#94A3B8"
            android:textSize="11.5sp" />
    </LinearLayout>
</RelativeLayout>
INNER

# 5. MainActivity.kt (Exact 6-Tab Switching, Live 1s Session Ticker, Month -> Daily Dates Drilldown, 10 Themes, Auto GB)
cat << 'INNER' > app/src/main/java/com/akter/ddntracker/MainActivity.kt
package com.akter.ddntracker

import android.accounts.AccountManager
import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.View
import android.view.animation.AnimationUtils
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.akter.ddntracker.databinding.ActivityMainBinding
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.*

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private val prefs by lazy { getSharedPreferences("DDN_PREFS", Context.MODE_PRIVATE) }

    private var cachedSessions: List<SessionRecord> = emptyList()
    private var cachedPayments: List<PaymentRecord> = emptyList()
    private var cachedProfile: ClientProfile? = null
    private var cachedTickets: Map<String, String> = emptyMap()

    private var activeSessionId: String = ""
    private var activeUptimeSec: Long = 0L
    private var activeDownMb: Double = 0.0
    private var activeUpMb: Double = 0.0
    private var tvLiveDurationView: TextView? = null

    private var selectedMonthForDrilldown: String? = null

    private val themeNames = arrayOf(
        "1. DDN Royal Purple & Cyan (Default)",
        "2. Emerald Matrix Green",
        "3. Deep Ocean Blue",
        "4. Sunset Crimson Orange",
        "5. Midnight AMOLED Pure Black",
        "6. Neon Indigo Violet",
        "7. Golden Amber Dark",
        "8. Rose Magenta Dark",
        "9. Arctic Teal Slate",
        "10. Cyberpunk Electric"
    )

    private val themePalettes = listOf(
        Triple("#4A148C", "#006064", "#8B5CF6"),
        Triple("#064E3B", "#047857", "#10B981"),
        Triple("#0C4A6E", "#0284C7", "#38BDF8"),
        Triple("#7C2D12", "#EA580C", "#F97316"),
        Triple("#000000", "#1E293B", "#64748B"),
        Triple("#312E81", "#4F46E5", "#818CF8"),
        Triple("#78350F", "#D97706", "#FBBF24"),
        Triple("#831843", "#DB2777", "#F472B6"),
        Triple("#134E4A", "#0D9488", "#2DD4BF"),
        Triple("#581C87", "#C026D3", "#E879F9")
    )

    private val gmailPickerLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            val email = result.data?.getStringExtra(AccountManager.KEY_ACCOUNT_NAME)
            if (!email.isNullOrBlank()) {
                prefs.edit().putString("USER_EMAIL", email).apply()
                updateCloudEmailUi()
                Toast.makeText(this, "Connected: $email", Toast.LENGTH_SHORT).show()
                loadAllData(forceFullBackup = true)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        applySavedTheme()
        updateCloudEmailUi()
        SessionSyncWorker.schedule(this)

        binding.btnTopTheme.setOnClickListener { showThemeDialog() }
        binding.btnTopRefresh.setOnClickListener { loadAllData(forceFullBackup = false) }
        binding.btnTopLogout.setOnClickListener {
            prefs.edit().putBoolean("IS_LOGGED_IN", false).apply()
            startActivity(Intent(this, LoginActivity::class.java))
            finish()
        }

        // Bottom 6 Tabs
        binding.navHome.setOnClickListener { selectTab("HOME") }
        binding.navSpeed.setOnClickListener { selectTab("SPEED") }
        binding.navPayments.setOnClickListener { selectTab("PAYMENTS") }
        binding.navComplain.setOnClickListener { selectTab("COMPLAIN") }
        binding.navCloud.setOnClickListener {
            selectedMonthForDrilldown = null
            selectTab("CLOUD")
        }
        binding.navProfile.setOnClickListener { selectTab("PROFILE") }

        binding.btnCloudPickGmail.setOnClickListener {
            val intent = AccountManager.newChooseAccountIntent(
                null, null, arrayOf("com.google"), null, null, null, null
            )
            gmailPickerLauncher.launch(intent)
        }

        binding.btnCloudSyncNow.setOnClickListener {
            val email = prefs.getString("USER_EMAIL", "") ?: ""
            if (email.isBlank()) {
                Toast.makeText(this, "আগে Gmail বাটনে ট্যাপ করে ইমেইল সিলেক্ট করুন", Toast.LENGTH_SHORT).show()
            } else {
                loadAllData(forceFullBackup = true)
            }
        }

        binding.swipeRefresh.setOnRefreshListener { loadAllData(forceFullBackup = false) }

        selectTab("HOME")
        loadAllData(forceFullBackup = false)
        startLive1SecondCounter()
        startRealtimeTorchLoop()
    }

    private fun selectTab(tab: String) {
        val views = listOf(
            binding.viewHome, binding.viewSpeed, binding.viewPayments,
            binding.viewComplain, binding.viewCloud, binding.viewProfile
        )
        views.forEach { it.visibility = View.GONE }

        val navs = listOf(
            binding.navHome, binding.navSpeed, binding.navPayments,
            binding.navComplain, binding.navCloud, binding.navProfile
        )
        navs.forEach {
            it.setTextColor(Color.parseColor("#94A3B8"))
            it.setTypeface(null, android.graphics.Typeface.NORMAL)
        }

        val activeColor = Color.parseColor("#34D399")
        when (tab) {
            "HOME" -> {
                binding.viewHome.visibility = View.VISIBLE
                binding.viewHome.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navHome.setTextColor(activeColor)
                binding.navHome.setTypeface(null, android.graphics.Typeface.BOLD)
            }
            "SPEED" -> {
                binding.viewSpeed.visibility = View.VISIBLE
                binding.viewSpeed.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navSpeed.setTextColor(activeColor)
                binding.navSpeed.setTypeface(null, android.graphics.Typeface.BOLD)
                renderSpeedSessions()
            }
            "PAYMENTS" -> {
                binding.viewPayments.visibility = View.VISIBLE
                binding.viewPayments.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navPayments.setTextColor(activeColor)
                binding.navPayments.setTypeface(null, android.graphics.Typeface.BOLD)
                renderPayments()
            }
            "COMPLAIN" -> {
                binding.viewComplain.visibility = View.VISIBLE
                binding.viewComplain.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navComplain.setTextColor(activeColor)
                binding.navComplain.setTypeface(null, android.graphics.Typeface.BOLD)
                renderComplainCategories()
            }
            "CLOUD" -> {
                binding.viewCloud.visibility = View.VISIBLE
                binding.viewCloud.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navCloud.setTextColor(activeColor)
                binding.navCloud.setTypeface(null, android.graphics.Typeface.BOLD)
                renderCloudTab()
            }
            "PROFILE" -> {
                binding.viewProfile.visibility = View.VISIBLE
                binding.viewProfile.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
                binding.navProfile.setTextColor(activeColor)
                binding.navProfile.setTypeface(null, android.graphics.Typeface.BOLD)
                renderProfileTab()
            }
        }
    }

    private fun showThemeDialog() {
        val cur = prefs.getInt("THEME_INDEX", 0)
        AlertDialog.Builder(this)
            .setTitle("🎨 Select DDN Portal Theme")
            .setSingleChoiceItems(themeNames, cur) { d, which ->
                prefs.edit().putInt("THEME_INDEX", which).apply()
                applySavedTheme()
                d.dismiss()
            }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun applySavedTheme() {
        val idx = prefs.getInt("THEME_INDEX", 0).coerceIn(0, themePalettes.size - 1)
        val (startHex, endHex, accentHex) = themePalettes[idx]
        val grad = GradientDrawable(
            GradientDrawable.Orientation.LEFT_RIGHT,
            intArrayOf(Color.parseColor(startHex), Color.parseColor(endHex))
        ).apply {
            cornerRadius = 48f
            setStroke(2, Color.parseColor("#33FFFFFF"))
        }
        binding.cardPackageHero.background = grad
        binding.topAccentLine.setBackgroundColor(Color.parseColor(accentHex))
    }

    private fun updateCloudEmailUi() {
        val email = prefs.getString("USER_EMAIL", "") ?: ""
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        binding.tvCloudFolderPath.text = "Folder: DDN/$clientId/"
        if (email.isNotBlank()) {
            binding.tvCloudEmail.text = email
            binding.tvCloudLastSync.text = "Auto-Backup Active (DDN Bucket)"
        } else {
            binding.tvCloudEmail.text = "Gmail Not Connected"
            binding.tvCloudLastSync.text = "Tap Gmail button to link backup"
        }
    }

    // প্রতি ১ সেকেন্ডে লাইভ সেশন আপটাইম কাউন্টার আপডেট করবে
    private fun startLive1SecondCounter() {
        lifecycleScope.launch {
            while (isActive) {
                if (activeSessionId.isNotBlank()) {
                    activeUptimeSec++
                    tvLiveDurationView?.text = DataFormatter.formatSecondsToUptime(activeUptimeSec)
                }
                delay(1000)
            }
        }
    }

    // প্রতি ২ সেকেন্ডে রিয়েল-টাইম স্পিড মিটার ও গ্রাফ আপডেট
    private fun startRealtimeTorchLoop() {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val repo = DdnRepository(clientId, password, "")

        lifecycleScope.launch {
            while (isActive) {
                val speed = repo.fetchTorchSpeed()
                if (speed != null) {
                    binding.tvHomeLiveSpeed.text = "${speed.downLabel}/s ↓"
                    binding.tvSpeedTabDown.text = "${speed.downLabel}/s"
                    binding.tvSpeedTabUp.text = "${speed.upLabel}/s"
                    binding.liveLineGraph.addSpeedSample(speed.downKbps + speed.upKbps)
                }
                delay(2000)
            }
        }
    }

    private fun loadAllData(forceFullBackup: Boolean) {
        val clientId = prefs.getString("CLIENT_ID", "") ?: ""
        val password = prefs.getString("CLIENT_PASS", "") ?: ""
        val email = prefs.getString("USER_EMAIL", "") ?: ""

        binding.swipeRefresh.isRefreshing = true
        val repo = DdnRepository(clientId, password, email)

        lifecycleScope.launch {
            val profile = repo.fetchProfile()
            if (profile != null) {
                cachedProfile = profile
                binding.tvTopSubtitle.text = "${if (profile.isActive) "Online" else "Offline"} • ${profile.clientId}"
                binding.tvHomeExpiry.text = profile.expiry.take(10)
                binding.tvHomeOnlineBadge.text = if (profile.isActive) "● ONLINE • Active" else "● OFFLINE • Inactive"
            }

            val live = repo.fetchLiveSession()
            if (live != null) {
                activeSessionId = live.sessionId
                activeUptimeSec = DataFormatter.parseUptimeToSeconds(live.uptime)
                activeDownMb = live.downloadMb
                activeUpMb = live.uploadMb
                if (email.isNotBlank()) {
                    repo.backupSessionToSupabase(live)
                }
            }

            cachedSessions = repo.fetchCloudSessions()
            cachedPayments = repo.fetchPaymentHistory()
            cachedTickets = repo.fetchTicketCategories()

            // প্যাকেজ ও বিল পেমেন্ট হিস্ট্রি থেকে আপডেট
            cachedPayments.firstOrNull { it.amount.startsWith("-") }?.let { lastBill ->
                binding.tvHomeBillAmount.text = "৳${lastBill.amount.removePrefix("-")}"
            }

            if (forceFullBackup && email.isNotBlank() && cachedPayments.isNotEmpty()) {
                val ok = repo.backupPaymentsToSupabase(cachedPayments)
                Toast.makeText(
                    this@MainActivity,
                    if (ok) "✅ DDN Bucket Synced Successfully!" else "⚠️ Check DDN Bucket Policy",
                    Toast.LENGTH_SHORT
                ).show()
            }

            updateHomeDashboard()
            if (binding.viewSpeed.visibility == View.VISIBLE) renderSpeedSessions()
            if (binding.viewPayments.visibility == View.VISIBLE) renderPayments()
            if (binding.viewCloud.visibility == View.VISIBLE) renderCloudTab()
            if (binding.viewProfile.visibility == View.VISIBLE) renderProfileTab()

            binding.swipeRefresh.isRefreshing = false
        }
    }

    private fun updateHomeDashboard() {
        val currentMonth = SimpleDateFormat("yyyy-MM", Locale.US).format(Date())
        val monthLabel = SimpleDateFormat("MMMM yyyy", Locale.US).format(Date())
        binding.tvChartMonthTitle.text = "Usage of $monthLabel"

        val monthSessions = cachedSessions.filter { it.month == currentMonth }
        val downMb = monthSessions.sumOf { it.downloadMb }
        val upMb = monthSessions.sumOf { it.uploadMb }
        val totalMb = downMb + upMb

        binding.tvHomeMonthTotal.text = DataFormatter.formatMbSmart(totalMb)
        binding.tvHomeMonthDown.text = DataFormatter.formatMbSmart(downMb)
        binding.tvHomeMonthUp.text = DataFormatter.formatMbSmart(upMb)

        // Daily Bar Chart ডাটা সেট
        val dailyMap = monthSessions.groupBy { it.date }.toSortedMap()
        val chartBars = dailyMap.map { (dateStr, list) ->
            val parts = dateStr.split("-")
            val shortDate = if (parts.size == 3) "${parts[2]}/${parts[1]}" else dateStr
            DailyBarItem(
                label = shortDate,
                downMb = list.sumOf { it.downloadMb }.toFloat(),
                upMb = list.sumOf { it.uploadMb }.toFloat()
            )
        }
        binding.dailyBarChart.setData(chartBars)
    }

    private fun renderSpeedSessions() {
        binding.llSpeedSessionsContainer.removeAllViews()
        tvLiveDurationView = null

        // Active Session Card (হুবহু ২য় স্ক্রিনশটের সবুজ বর্ডার কার্ডের মতো)
        if (activeSessionId.isNotBlank()) {
            val activeCard = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_active_session_card)
                setPadding(36, 32, 36, 32)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 24)
                layoutParams = lp
            }

            val topRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            val tvBadge = TextView(this).apply {
                text = "● ACTIVE SESSION"
                textSize = 13f
                setTextColor(Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvUsage = TextView(this).apply {
                text = "↓ ${DataFormatter.formatMbSmart(activeDownMb)}  |  ↑ ${DataFormatter.formatMbSmart(activeUpMb)}"
                textSize = 12.5f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            topRow.addView(tvBadge)
            topRow.addView(tvUsage)

            val bottomRow = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                setPadding(0, 18, 0, 0)
            }
            val tvInfo = TextView(this).apply {
                text = "Session ID: $activeSessionId\nStatus: Connected Now"
                textSize = 12.5f
                setTextColor(Color.parseColor("#94A3B8"))
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvDuration = TextView(this).apply {
                text = DataFormatter.formatSecondsToUptime(activeUptimeSec)
                textSize = 19f
                setTextColor(Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            tvLiveDurationView = tvDuration
            bottomRow.addView(tvInfo)
            bottomRow.addView(tvDuration)

            activeCard.addView(topRow)
            activeCard.addView(bottomRow)
            binding.llSpeedSessionsContainer.addView(activeCard)
        }

        // Previous Completed Sessions
        val pastSessions = cachedSessions.filter { it.sessionId != activeSessionId }
        for (s in pastSessions) {
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_dark_card)
                setPadding(36, 32, 36, 32)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 22)
                layoutParams = lp
            }

            val topRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            val tvBadge = TextView(this).apply {
                text = "COMPLETED SESSION"
                textSize = 12.5f
                setTextColor(Color.parseColor("#38BDF8"))
                setTypeface(null, android.graphics.Typeface.BOLD)
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvUsage = TextView(this).apply {
                text = "↓ ${DataFormatter.formatMbSmart(s.downloadMb)}  |  ↑ ${DataFormatter.formatMbSmart(s.uploadMb)}"
                textSize = 12.5f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            topRow.addView(tvBadge)
            topRow.addView(tvUsage)

            val bottomRow = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                setPadding(0, 16, 0, 0)
            }
            val tvInfo = TextView(this).apply {
                text = "Date: ${s.date}\nSession ID: ${s.sessionId}"
                textSize = 12.5f
                setTextColor(Color.parseColor("#94A3B8"))
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvUptime = TextView(this).apply {
                text = s.uptime
                textSize = 17f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            bottomRow.addView(tvInfo)
            bottomRow.addView(tvUptime)

            card.addView(topRow)
            card.addView(bottomRow)
            binding.llSpeedSessionsContainer.addView(card)
        }
    }

    private fun renderPayments() {
        binding.llPaymentsContainer.removeAllViews()
        binding.tvPaymentCountBadge.text = "${cachedPayments.size} Records"

        for (p in cachedPayments) {
            val isBilled = p.amount.startsWith("-")
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_dark_card)
                setPadding(36, 30, 36, 30)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 20)
                layoutParams = lp
            }

            val topRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            val tvTag = TextView(this).apply {
                text = if (isBilled) "BILLED   ${p.datetime}" else "RECEIVED   ${p.datetime}"
                textSize = 12f
                setTextColor(if (isBilled) Color.parseColor("#F59E0B") else Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val tvAmt = TextView(this).apply {
                text = if (isBilled) "৳ ${p.amount}" else "+৳ ${p.amount}"
                textSize = 15.5f
                setTextColor(if (isBilled) Color.parseColor("#F59E0B") else Color.parseColor("#34D399"))
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            topRow.addView(tvTag)
            topRow.addView(tvAmt)

            val tvDesc = TextView(this).apply {
                text = p.description
                textSize = 13.5f
                setTextColor(Color.parseColor("#E2E8F0"))
                setPadding(0, 14, 0, 0)
            }

            card.addView(topRow)
            card.addView(tvDesc)
            binding.llPaymentsContainer.addView(card)
        }
    }

    private fun renderComplainCategories() {
        binding.llTicketsContainer.removeAllViews()
        for ((id, name) in cachedTickets) {
            val card = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setBackgroundResource(R.drawable.bg_dark_card)
                setPadding(36, 30, 36, 30)
                val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                lp.setMargins(0, 0, 0, 18)
                layoutParams = lp
                setOnClickListener {
                    AlertDialog.Builder(this@MainActivity)
                        .setTitle("🎫 $name")
                        .setMessage("Ticket Category ID: #$id\nUser ID: ${cachedProfile?.clientId}\n\nDDN সাপোর্ট নাম্বারে কল করে এই ক্যাটাগরি আইডিটি বলুন।")
                        .setPositiveButton("OK", null)
                        .show()
                }
            }
            val tv = TextView(this).apply {
                text = "🎫  #$id  •  $name"
                textSize = 15f
                setTextColor(Color.WHITE)
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            card.addView(tv)
            binding.llTicketsContainer.addView(card)
        }
    }

    // Cloud Tab: মাসের নামে ক্লিক করলে ওই মাসের Date-wise Daily Usage দেখাবে (হুবহু ৪র্থ ও ৫ম স্ক্রিনশটের মতো)
    private fun renderCloudTab() {
        binding.llCloudMonthsContainer.removeAllViews()
        val drillMonth = selectedMonthForDrilldown

        if (drillMonth == null) {
            binding.tvCloudSectionTitle.text = "Saved Monthly Usage (Tap a month to view dates)"
            val groupedMonths = cachedSessions.groupBy { it.month }.toSortedMap(reverseOrder())
            if (groupedMonths.isEmpty()) {
                val empty = TextView(this).apply {
                    text = "No cloud data yet. Connect Gmail and tap Sync."
                    setTextColor(Color.parseColor("#94A3B8"))
                }
                binding.llCloudMonthsContainer.addView(empty)
                return
            }

            for ((monthKey, list) in groupedMonths) {
                val downMb = list.sumOf { it.downloadMb }
                val upMb = list.sumOf { it.uploadMb }
                val totalMb = downMb + upMb
                val daysCount = list.map { it.date }.distinct().size

                val card = LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL
                    setBackgroundResource(R.drawable.bg_dark_card)
                    setPadding(36, 32, 36, 32)
                    val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                    lp.setMargins(0, 0, 0, 22)
                    layoutParams = lp
                    setOnClickListener {
                        selectedMonthForDrilldown = monthKey
                        renderCloudTab()
                    }
                }

                val row1 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
                val tvM = TextView(this).apply {
                    text = "📅  $monthKey"
                    textSize = 16.5f
                    setTextColor(Color.WHITE)
                    setTypeface(null, android.graphics.Typeface.BOLD)
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                }
                val tvTot = TextView(this).apply {
                    text = "${DataFormatter.formatMbSmart(totalMb)}  >"
                    textSize = 16f
                    setTextColor(Color.parseColor("#34D399"))
                    setTypeface(null, android.graphics.Typeface.BOLD)
                }
                row1.addView(tvM)
                row1.addView(tvTot)

                val tvSub = TextView(this).apply {
                    text = "↓ Download: ${DataFormatter.formatMbSmart(downMb)}     ↑ Upload: ${DataFormatter.formatMbSmart(upMb)}\n$daysCount days recorded • Tap to see daily dates"
                    textSize = 12.5f
                    setTextColor(Color.parseColor("#38BDF8"))
                    setPadding(0, 14, 0, 0)
                    setLineSpacing(6f, 1f)
                }

                card.addView(row1)
                card.addView(tvSub)
                binding.llCloudMonthsContainer.addView(card)
            }
        } else {
            // Month Drilldown View (Date-wise Daily Usage)
            binding.tvCloudSectionTitle.text = "← Back to Months  |  Daily Usage ($drillMonth)"
            binding.tvCloudSectionTitle.setOnClickListener {
                selectedMonthForDrilldown = null
                binding.tvCloudSectionTitle.setOnClickListener(null)
                renderCloudTab()
            }

            val monthSessions = cachedSessions.filter { it.month == drillMonth }
            val byDate = monthSessions.groupBy { it.date }.toSortedMap(reverseOrder())

            for ((dateStr, dayList) in byDate) {
                val dDown = dayList.sumOf { it.downloadMb }
                val dUp = dayList.sumOf { it.uploadMb }
                val dTot = dDown + dUp

                val card = LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL
                    setBackgroundResource(R.drawable.bg_dark_card)
                    setPadding(36, 28, 36, 28)
                    val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                    lp.setMargins(0, 0, 0, 18)
                    layoutParams = lp
                }

                val row1 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
                val tvD = TextView(this).apply {
                    text = "📅  $dateStr"
                    textSize = 15.5f
                    setTextColor(Color.WHITE)
                    setTypeface(null, android.graphics.Typeface.BOLD)
                    layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
                }
                val tvT = TextView(this).apply {
                    text = "Total: ${DataFormatter.formatMbSmart(dTot)}"
                    textSize = 14.5f
                    setTextColor(Color.parseColor("#34D399"))
                    setTypeface(null, android.graphics.Typeface.BOLD)
                }
                row1.addView(tvD)
                row1.addView(tvT)

                val tvSub = TextView(this).apply {
                    text = "↓ Download: ${DataFormatter.formatMbSmart(dDown)}          ↑ Upload: ${DataFormatter.formatMbSmart(dUp)}"
                    textSize = 12.5f
                    setTextColor(Color.parseColor("#38BDF8"))
                    setPadding(0, 12, 0, 0)
                }

                card.addView(row1)
                card.addView(tvSub)
                binding.llCloudMonthsContainer.addView(card)
            }
        }
    }

    // Profile & About Tab (হুবহু ৬ষ্ঠ স্ক্রিনশটের মতো কপি আইকনসহ কার্ড + About)
    private fun renderProfileTab() {
        binding.llProfileDetailsContainer.removeAllViews()
        val p = cachedProfile
        if (p != null) {
            binding.tvProfName.text = p.fullName.uppercase(Locale.US)
            binding.tvProfEmail.text = p.email.ifBlank { prefs.getString("USER_EMAIL", "") }

            addProfileItemCard("🪪", "User ID", p.clientId, copyable = true)
            addProfileItemCard("📱", "Mobile Number", p.phone, copyable = true)
            addProfileItemCard("🏠", "Connection Address", p.address, copyable = false)
            addProfileItemCard("🔌", "Fiber & ONU Technical Details", p.details, copyable = false)
        }

        // Animated About Card (Visual Studio Code, Gemini AI, GitHub)
        val aboutCard = addProfileItemCard(
            "🚀",
            "About DDN USER PORTAL",
            "এই অ্যাপটি Visual Studio Code (VS Code), Gemini AI এবং GitHub Actions-এর অত্যাধুনিক প্রযুক্তির সমন্বয়ে তৈরি করা হয়েছে। ক্লাউড ব্যাকআপের জন্য Supabase DDN Bucket যুক্ত রয়েছে।",
            copyable = false
        )
        aboutCard.startAnimation(AnimationUtils.loadAnimation(this, R.anim.fade_slide_up))
    }

    private fun addProfileItemCard(icon: String, label: String, value: String, copyable: Boolean): LinearLayout {
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = android.view.Gravity.CENTER_VERTICAL
            setBackgroundResource(R.drawable.bg_dark_card)
            setPadding(36, 30, 36, 30)
            val lp = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
            lp.setMargins(0, 0, 0, 20)
            layoutParams = lp
            if (copyable) {
                setOnClickListener {
                    val cb = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                    cb.setPrimaryClip(ClipData.newPlainText(label, value))
                    Toast.makeText(this@MainActivity, "$label copied!", Toast.LENGTH_SHORT).show()
                }
            }
        }

        val tvIcon = TextView(this).apply {
            text = icon
            textSize = 22f
            setPadding(0, 0, 28, 0)
        }

        val col = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        val tvLbl = TextView(this).apply {
            text = label
            textSize = 12f
            setTextColor(Color.parseColor("#94A3B8"))
        }
        val tvVal = TextView(this).apply {
            text = value
            textSize = 14.5f
            setTextColor(Color.WHITE)
            setTypeface(null, android.graphics.Typeface.BOLD)
            setPadding(0, 4, 0, 0)
            setLineSpacing(4f, 1f)
        }
        col.addView(tvLbl)
        col.addView(tvVal)
        card.addView(tvIcon)
        card.addView(col)

        if (copyable) {
            val tvCopy = TextView(this).apply {
                text = "📋"
                textSize = 18f
            }
            card.addView(tvCopy)
        }

        binding.llProfileDetailsContainer.addView(card)
        return card
    }
}
INNER

rm -f upgrade_v3_windows.sh
git add .
git commit -m "Exact dark-navy 6-tab DDN User Portal UI with daily bar chart, live speed graph, active session timer & month drilldown"
git push
echo "🎉 সফলভাবে পুশ হয়েছে! GitHub Actions থেকে নতুন APK ডাউনলোড করে ইনস্টল করো।"
