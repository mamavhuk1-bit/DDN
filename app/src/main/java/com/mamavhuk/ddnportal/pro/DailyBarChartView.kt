package com.mamavhuk.ddnportal.pro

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
