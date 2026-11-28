package com.mamavhuk.ddnportal.pro

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import android.view.animation.LinearInterpolator

class SpeedGraphView @JvmOverloads constructor(
    context: Context, attrs: AttributeSet? = null, defStyleAttr: Int = 0
) : View(context, attrs, defStyleAttr) {

    private val samples = mutableListOf<Float>()
    private val maxSamples = 16
    private var pulsePhase = 0f

    private val pulseAnimator = ValueAnimator.ofFloat(0f, 1f).apply {
        duration = 1500L
        repeatCount = ValueAnimator.INFINITE
        interpolator = LinearInterpolator()
        addUpdateListener {
            pulsePhase = it.animatedValue as Float
            invalidate()
        }
    }

    private val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#1FC084FC")
        style = Paint.Style.STROKE
        pathEffect = DashPathEffect(floatArrayOf(8f, 8f), 0f)
    }

    private val barPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
        color = Color.parseColor("#5538BDF8")
    }

    private val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
    }

    private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val hudBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
        color = Color.parseColor("#B3160330")
    }

    private val hudBorderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        color = Color.parseColor("#5534D399")
    }

    private val axisPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#94A3B8")
        typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
    }

    private val hudTextPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.parseColor("#ECFEFF")
        typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        if (!pulseAnimator.isStarted) pulseAnimator.start()
    }

    override fun onDetachedFromWindow() {
        pulseAnimator.cancel()
        super.onDetachedFromWindow()
    }

    fun addSpeedSample(bytesPerSec: Float) {
        samples.add(bytesPerSec.coerceAtLeast(0f))
        if (samples.size > maxSamples) {
            samples.removeAt(0)
        }
        invalidate()
    }

    private fun formatCompact(bps: Float): String {
        return when {
            bps >= 1024f * 1024f -> String.format("%.1f MB/s", bps / (1024f * 1024f))
            bps >= 1024f -> String.format("%.0f KB/s", bps / 1024f)
            else -> "${bps.toInt()} B/s"
        }
    }

    private fun formatAxis(bps: Float): String {
        return when {
            bps >= 1024f * 1024f -> String.format("%.1fM", bps / (1024f * 1024f))
            bps >= 1024f -> String.format("%.0fK", bps / 1024f)
            else -> "${bps.toInt()}B"
        }
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        val d = resources.displayMetrics.density
        val padLeft = 42f * d
        val padRight = 16f * d
        val padTop = 34f * d
        val padBottom = 14f * d

        val chartW = w - padLeft - padRight
        val chartH = h - padTop - padBottom
        if (chartW <= 0f || chartH <= 0f) return

        gridPaint.strokeWidth = 1f * d
        glowPaint.strokeWidth = 9f * d
        linePaint.strokeWidth = 3.2f * d
        hudBorderPaint.strokeWidth = 1f * d
        axisPaint.textSize = 9.5f * d
        hudTextPaint.textSize = 10f * d

        // Subtle inner glass backdrop
        bgPaint.shader = LinearGradient(
            0f, 0f, 0f, h,
            Color.parseColor("#1A38BDF8"),
            Color.parseColor("#05120229"),
            Shader.TileMode.CLAMP
        )
        canvas.drawRoundRect(RectF(0f, 0f, w, h), 14f * d, 14f * d, bgPaint)

        val data = if (samples.isEmpty()) listOf(0f, 0f) else if (samples.size == 1) listOf(0f, samples[0]) else samples
        val rawMax = data.maxOrNull() ?: 1024f
        val maxVal = (rawMax * 1.25f).coerceAtLeast(1024f)

        // Horizontal & Vertical Dashed Gridlines
        for (i in 0..2) {
            val ratio = i / 2f
            val y = padTop + chartH * (1f - ratio)
            canvas.drawLine(padLeft, y, w - padRight, y, gridPaint)
            val label = if (i == 0) "0" else formatAxis(maxVal * ratio)
            canvas.drawText(label, 6f * d, y + 3.5f * d, axisPaint)
        }

        val stepX = chartW / (data.size - 1).coerceAtLeast(1)
        val pts = data.mapIndexed { idx, v ->
            val x = padLeft + idx * stepX
            val y = padTop + chartH * (1f - (v / maxVal).coerceIn(0f, 1f))
            PointF(x, y)
        }

        // Subtle vertical equalizer bars behind the curve
        val barW = (stepX * 0.35f).coerceIn(3f * d, 8f * d)
        pts.forEachIndexed { idx, pt ->
            if (data[idx] > 0f) {
                barPaint.shader = LinearGradient(
                    0f, pt.y, 0f, padTop + chartH,
                    Color.parseColor("#3334D399"),
                    Color.parseColor("#0034D399"),
                    Shader.TileMode.CLAMP
                )
                canvas.drawRoundRect(
                    RectF(pt.x - barW / 2f, pt.y, pt.x + barW / 2f, padTop + chartH),
                    barW / 2f, barW / 2f, barPaint
                )
            }
        }

        // Smooth Cubic Bezier Curve & Neon Gradient Area
        val linePath = Path()
        val fillPath = Path()
        linePath.moveTo(pts[0].x, pts[0].y)
        fillPath.moveTo(pts[0].x, padTop + chartH)
        fillPath.lineTo(pts[0].x, pts[0].y)

        for (i in 0 until pts.size - 1) {
            val p0 = pts[i]
            val p1 = pts[i + 1]
            val ctrlX = (p0.x + p1.x) / 2f
            linePath.cubicTo(ctrlX, p0.y, ctrlX, p1.y, p1.x, p1.y)
            fillPath.cubicTo(ctrlX, p0.y, ctrlX, p1.y, p1.x, p1.y)
        }

        fillPath.lineTo(pts.last().x, padTop + chartH)
        fillPath.close()

        fillPaint.shader = LinearGradient(
            0f, padTop, 0f, padTop + chartH,
            intArrayOf(
                Color.parseColor("#7338BDF8"),
                Color.parseColor("#3334D399"),
                Color.parseColor("#00120229")
            ),
            floatArrayOf(0f, 0.5f, 1f),
            Shader.TileMode.CLAMP
        )
        canvas.drawPath(fillPath, fillPaint)

        linePaint.shader = LinearGradient(
            padLeft, 0f, w - padRight, 0f,
            intArrayOf(
                Color.parseColor("#A855F7"),
                Color.parseColor("#38BDF8"),
                Color.parseColor("#34D399")
            ),
            floatArrayOf(0f, 0.5f, 1f),
            Shader.TileMode.CLAMP
        )
        canvas.drawPath(linePath, glowPaint)
        canvas.drawPath(linePath, linePaint)

        // Live Pulsing Beacon on Latest Sample
        val lastPt = pts.last()
        val pulseR = (6f + 8f * pulsePhase) * d
        val pulseAlpha = ((1f - pulsePhase) * 180).toInt().coerceIn(0, 255)
        dotPaint.color = Color.argb(pulseAlpha, 52, 211, 153)
        canvas.drawCircle(lastPt.x, lastPt.y, pulseR, dotPaint)

        dotPaint.color = Color.parseColor("#FFFFFF")
        canvas.drawCircle(lastPt.x, lastPt.y, 4.5f * d, dotPaint)
        dotPaint.color = Color.parseColor("#10B981")
        canvas.drawCircle(lastPt.x, lastPt.y, 2.8f * d, dotPaint)

        // Clean Floating Top HUD Pill (Peak & Now — Zero Overlap!)
        val nowVal = data.lastOrNull() ?: 0f
        val peakVal = data.maxOrNull() ?: 0f
        val hudStr = "NOW: ${formatCompact(nowVal)}   •   PEAK: ${formatCompact(peakVal)}"
        val textW = hudTextPaint.measureText(hudStr)
        val pillW = textW + 20f * d
        val pillH = 20f * d
        val pillLeft = padLeft
        val pillTop = 5f * d
        val hudRect = RectF(pillLeft, pillTop, pillLeft + pillW, pillTop + pillH)
        canvas.drawRoundRect(hudRect, 10f * d, 10f * d, hudBgPaint)
        canvas.drawRoundRect(hudRect, 10f * d, 10f * d, hudBorderPaint)
        canvas.drawText(hudStr, pillLeft + 10f * d, pillTop + 14f * d, hudTextPaint)
    }
}
