package com.mamavhuk.ddnportal.pro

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
