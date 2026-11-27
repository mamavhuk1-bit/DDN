package com.akter.ddntracker

import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import kotlin.math.max

class SpeedGraphView @JvmOverloads constructor(
    context: Context, attrs: AttributeSet? = null
) : View(context, attrs) {

    private val downHistory = ArrayDeque<Float>(25)
    private val upHistory = ArrayDeque<Float>(25)

    private val downLinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#00E676")
        strokeWidth = 6f
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }

    private val upLinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#FFEA00")
        strokeWidth = 5f
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }

    private val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#33FFFFFF")
        strokeWidth = 2f
    }

    private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    init {
        repeat(20) {
            downHistory.addLast(0f)
            upHistory.addLast(0f)
        }
    }

    fun addSpeedSample(downKbps: Float, upKbps: Float) {
        if (downHistory.size >= 20) downHistory.removeFirst()
        if (upHistory.size >= 20) upHistory.removeFirst()
        downHistory.addLast(downKbps)
        upHistory.addLast(upKbps)
        postInvalidateOnAnimation()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        // Subtle Grid Lines
        for (i in 1..3) {
            val y = h * i / 4f
            canvas.drawLine(0f, y, w, y, gridPaint)
        }

        val maxVal = max(100f, max(downHistory.maxOrNull() ?: 100f, upHistory.maxOrNull() ?: 100f) * 1.2f)

        drawSmoothCurve(canvas, downHistory.toList(), maxVal, w, h, downLinePaint, true)
        drawSmoothCurve(canvas, upHistory.toList(), maxVal, w, h, upLinePaint, false)
    }

    private fun drawSmoothCurve(
        canvas: Canvas,
        data: List<Float>,
        maxVal: Float,
        w: Float,
        h: Float,
        paint: Paint,
        withFill: Boolean
    ) {
        if (data.size < 2) return
        val path = Path()
        val stepX = w / (data.size - 1)

        var prevX = 0f
        var prevY = h - (data[0] / maxVal) * (h - 16f) - 8f
        path.moveTo(prevX, prevY)

        for (i in 1 until data.size) {
            val curX = i * stepX
            val curY = h - (data[i] / maxVal) * (h - 16f) - 8f
            val midX = (prevX + curX) / 2f
            path.cubicTo(midX, prevY, midX, curY, curX, curY)
            prevX = curX
            prevY = curY
        }

        if (withFill) {
            val fillPath = Path(path)
            fillPath.lineTo(w, h)
            fillPath.lineTo(0f, h)
            fillPath.close()
            fillPaint.shader = LinearGradient(
                0f, 0f, 0f, h,
                Color.parseColor("#5500E676"),
                Color.TRANSPARENT,
                Shader.TileMode.CLAMP
            )
            canvas.drawPath(fillPath, fillPaint)
        }

        canvas.drawPath(path, paint)
    }
}
