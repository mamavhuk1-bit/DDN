package com.mamavhuk.ddnportal.pro

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import android.view.animation.LinearInterpolator

class FiberStatusView @JvmOverloads constructor(
    context: Context, attrs: AttributeSet? = null, defStyleAttr: Int = 0
) : View(context, attrs, defStyleAttr) {

    var oltName: String = ""
        set(value) { field = value; invalidate() }
    var isOnline: Boolean = true
        set(value) {
            if (field != value) {
                field = value
                invalidate()
            }
        }

    private var phase = 0f

    private val animator = ValueAnimator.ofFloat(0f, 1f).apply {
        duration = 1400L
        repeatCount = ValueAnimator.INFINITE
        interpolator = LinearInterpolator()
        addUpdateListener {
            phase = it.animatedValue as Float
            invalidate()
        }
    }

    private val fiberPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }

    private val packetPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val nodePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val nodeStroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
    }

    private val labelPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textAlign = Paint.Align.CENTER
        typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        if (!animator.isStarted) animator.start()
    }

    override fun onDetachedFromWindow() {
        animator.cancel()
        super.onDetachedFromWindow()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        val d = resources.displayMetrics.density
        val startX = 22f * d
        val endX = w - 22f * d
        val centerY = h * 0.44f

        labelPaint.textSize = 9.5f * d
        nodeStroke.strokeWidth = 2f * d

        if (isOnline) {
            // 1. Continuous Glowing Fiber Line (OLT -> ONU)
            fiberPaint.strokeWidth = 3.5f * d
            fiberPaint.color = Color.parseColor("#3334D399")
            canvas.drawLine(startX, centerY, endX, centerY, fiberPaint)

            // 2. Flowing Laser Arrows (OLT -> ONU)
            val usableStart = startX + 15f * d
            val usableEnd = endX - 15f * d
            val span = (usableEnd - usableStart).coerceAtLeast(10f * d)
            val arrowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeCap = Paint.Cap.ROUND
                strokeJoin = Paint.Join.ROUND
                strokeWidth = 2.4f * d
            }
            val arrowPath = Path()
            for (i in 0..2) {
                val p = (phase + i * 0.33f) % 1f
                val ax = usableStart + span * p
                val alpha = (kotlin.math.sin(p * Math.PI) * 255).toInt().coerceIn(40, 255)
                arrowPaint.color = Color.argb(alpha, 52, 211, 153)
                val sz = 5.5f * d
                arrowPath.reset()
                arrowPath.moveTo(ax - sz, centerY - sz * 0.85f)
                arrowPath.lineTo(ax + sz * 0.4f, centerY)
                arrowPath.lineTo(ax - sz, centerY + sz * 0.85f)
                canvas.drawPath(arrowPath, arrowPaint)
            }

            // 3. Left Node (ISP OLT)
            nodePaint.color = Color.parseColor("#064E3B")
            nodeStroke.color = Color.parseColor("#34D399")
            canvas.drawCircle(startX, centerY, 12f * d, nodePaint)
            canvas.drawCircle(startX, centerY, 12f * d, nodeStroke)
            labelPaint.color = Color.parseColor("#A7F3D0")
            canvas.drawText("OLT", startX, centerY + 3.5f * d, labelPaint)
        if (oltName.isNotBlank()) {
            val origSz = labelPaint.textSize
            val origAlign = labelPaint.textAlign
            labelPaint.textSize = 7.5f * d
            labelPaint.textAlign = android.graphics.Paint.Align.LEFT
            canvas.drawText(oltName, startX - 10f * d, centerY + 22f * d, labelPaint)
            labelPaint.textSize = origSz
            labelPaint.textAlign = origAlign
        }

            // 4. Right Node (User ONU) with pulse
            val pulseRadius = (12f + 4f * kotlin.math.sin(phase * Math.PI * 2).toFloat()) * d
            packetPaint.color = Color.parseColor("#3334D399")
            canvas.drawCircle(endX, centerY, pulseRadius, packetPaint)
            canvas.drawCircle(endX, centerY, 12f * d, nodePaint)
            canvas.drawCircle(endX, centerY, 12f * d, nodeStroke)
            canvas.drawText("ONU", endX, centerY + 3.5f * d, labelPaint)

            // Bottom status caption
            labelPaint.textSize = 9f * d
            labelPaint.color = Color.parseColor("#34D399")
            canvas.drawText("LASER OK", w / 2f, h - 6f * d, labelPaint)
        } else {
            // FIBER CUT ANIMATION
            val midX = w / 2f
            val gap = 12f * d
            val cutLeftX = midX - gap
            val cutRightX = midX + gap

            // Left segment (OLT to Cut point - Red laser leaking)
            fiberPaint.strokeWidth = 3.5f * d
            fiberPaint.color = Color.parseColor("#EF4444")
            canvas.drawLine(startX, centerY, cutLeftX, centerY - 3f * d, fiberPaint)

            // Right segment (Cut point to ONU - Dead dark line)
            fiberPaint.color = Color.parseColor("#475569")
            canvas.drawLine(cutRightX, centerY + 4f * d, endX, centerY, fiberPaint)

            // Blinking Red Cut Warning & Spark at Break Point
            val blink = kotlin.math.abs(kotlin.math.sin(phase * Math.PI * 2)).toFloat()
            packetPaint.color = Color.argb((80 + 140 * blink).toInt(), 239, 68, 68)
            canvas.drawCircle(cutLeftX, centerY - 3f * d, (6f + 5f * blink) * d, packetPaint)

            // Draw Red 'X' at the fiber break
            fiberPaint.strokeWidth = 2.8f * d
            fiberPaint.color = Color.argb((120 + 135 * blink).toInt(), 248, 113, 113)
            val xSize = 7f * d
            canvas.drawLine(midX - xSize, centerY - xSize, midX + xSize, centerY + xSize, fiberPaint)
            canvas.drawLine(midX + xSize, centerY - xSize, midX - xSize, centerY + xSize, fiberPaint)

            // Left Node (OLT)
            nodePaint.color = Color.parseColor("#450A0A")
            nodeStroke.color = Color.parseColor("#EF4444")
            canvas.drawCircle(startX, centerY, 12f * d, nodePaint)
            canvas.drawCircle(startX, centerY, 12f * d, nodeStroke)
            labelPaint.color = Color.parseColor("#FCA5A5")
            canvas.drawText("OLT", startX, centerY + 3.5f * d, labelPaint)
        if (oltName.isNotBlank()) {
            val origSz = labelPaint.textSize
            val origAlign = labelPaint.textAlign
            labelPaint.textSize = 7.5f * d
            labelPaint.textAlign = android.graphics.Paint.Align.LEFT
            canvas.drawText(oltName, startX - 10f * d, centerY + 22f * d, labelPaint)
            labelPaint.textSize = origSz
            labelPaint.textAlign = origAlign
        }

            // Right Node (Dead ONU - LOS)
            nodePaint.color = Color.parseColor("#1E293B")
            nodeStroke.color = Color.parseColor("#64748B")
            canvas.drawCircle(endX, centerY, 12f * d, nodePaint)
            canvas.drawCircle(endX, centerY, 12f * d, nodeStroke)
            labelPaint.color = Color.parseColor("#94A3B8")
            canvas.drawText("LOS", endX, centerY + 3.5f * d, labelPaint)

            // Bottom LOS Warning text
            labelPaint.textSize = 9f * d
            labelPaint.color = Color.parseColor("#F87171")
            canvas.drawText("NO LASER", w / 2f, h - 6f * d, labelPaint)
        }
    }
}
