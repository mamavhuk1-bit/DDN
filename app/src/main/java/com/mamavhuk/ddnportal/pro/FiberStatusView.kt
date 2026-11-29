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
        set(value) { field = value; invalidate() }

    private var phase = 0f
    private val animator = ValueAnimator.ofFloat(0f, 1f).apply {
        duration = 1600L
        repeatCount = ValueAnimator.INFINITE
        interpolator = LinearInterpolator()
        addUpdateListener {
            phase = it.animatedValue as Float
            invalidate()
        }
    }

    private val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeCap = Paint.Cap.ROUND
    }
    private val nodeFill = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
    private val nodeStroke = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
    private val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textAlign = Paint.Align.CENTER
        typeface = Typeface.create(Typeface.MONOSPACE, Typeface.BOLD)
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        if (!animator.isStarted) animator.start()
    }

    override fun onDetachedFromWindow() {
        animator.cancel()
        super.onDetachedFromWindow()
    }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val d = resources.displayMetrics.density
        val minW = (240 * d).toInt()
        val minH = (86 * d).toInt()
        setMeasuredDimension(
            resolveSize(minW, widthMeasureSpec),
            resolveSize(minH, heightMeasureSpec)
        )
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val d = resources.displayMetrics.density
        val w = width.toFloat()
        val h = height.toFloat()

        val padX = 24f * d
        val oltX = padX
        val onuX = w * 0.50f
        val rtrX = w - padX
        val cy = h * 0.40f
        val r = 14f * d

        if (isOnline) {
            // ১. OLT -> ONU অপটিক্যাল ফাইবার লাইন ও চলমান অ্যারো (>>)
            linePaint.strokeWidth = 2.5f * d
            linePaint.color = Color.parseColor("#3334D399")
            canvas.drawLine(oltX + r, cy, onuX - r, cy, linePaint)

            linePaint.color = Color.parseColor("#34D399")
            linePaint.strokeWidth = 2f * d
            val span1 = (onuX - r) - (oltX + r)
            for (i in 0..2) {
                val p = (phase + i / 3f) % 1f
                val ax = (oltX + r) + span1 * p
                val sz = 3.8f * d
                canvas.drawLine(ax - sz, cy - sz, ax, cy, linePaint)
                canvas.drawLine(ax - sz, cy + sz, ax, cy, linePaint)
            }

            // ২. ONU -> Wi-Fi Router ইথারনেট ক্যাবল ও চলমান বাইনারি 1-0-1-0 ডেটা স্ট্রিম
            linePaint.strokeWidth = 2.2f * d
            linePaint.color = Color.parseColor("#3338BDF8")
            canvas.drawLine(onuX + r, cy, rtrX - r, cy, linePaint)

            val span2 = (rtrX - r) - (onuX + r)
            textPaint.textSize = 10.5f * d
            val bits = arrayOf("1", "0", "1", "0", "1", "0")
            for (i in bits.indices) {
                val p = (phase + i / bits.size.toFloat()) % 1f
                val bx = (onuX + r) + span2 * p
                val alpha = (Math.sin(p * Math.PI) * 255).toInt().coerceIn(40, 255)
                textPaint.color = Color.argb(alpha, 56, 189, 248)
                canvas.drawText(bits[i], bx, cy - 5f * d, textPaint)
            }

            // নোড ১: OLT
            drawNode(canvas, oltX, cy, r, d, "#064E3B", "#34D399", "#A7F3D0", "OLT")
            // নোড ২: ONU
            drawNode(canvas, onuX, cy, r, d, "#064E3B", "#34D399", "#A7F3D0", "ONU")
            // নোড ৩: Wi-Fi Router + উপরে পালসিং ওয়াই-ফাই ওয়েভ
            drawNode(canvas, rtrX, cy, r, d, "#0C4A6E", "#38BDF8", "#BAE6FD", "WiFi")

            linePaint.strokeWidth = 1.6f * d
            for (wIdx in 1..2) {
                val wp = (phase + wIdx * 0.4f) % 1f
                val wr = r + (4f + wp * 7f) * d
                val wa = ((1f - wp) * 220).toInt().coerceIn(0, 255)
                linePaint.color = Color.argb(wa, 56, 189, 248)
                val oval = RectF(rtrX - wr, cy - wr, rtrX + wr, cy + wr)
                canvas.drawArc(oval, -135f, 90f, false, linePaint)
            }

            // নিচের বড় ও স্পষ্ট OLT পোর্ট নাম + LASER OK ব্যানার
            textPaint.textSize = 12.5f * d
            textPaint.color = Color.parseColor("#6EE7B7")
            val banner = if (oltName.isNotBlank()) "$oltName  •  LASER OK" else "OPTICAL SIGNAL  •  LASER OK"
            canvas.drawText(banner, w / 2f, h - 8f * d, textPaint)

        } else {
            // ফাইবার কাট অবস্থা (OLT --- X --- ONU --- Router)
            val midX = (oltX + onuX) / 2f
            linePaint.strokeWidth = 2.5f * d
            linePaint.color = Color.parseColor("#F87171")
            canvas.drawLine(oltX + r, cy, midX - 8f * d, cy, linePaint)

            linePaint.color = Color.parseColor("#475569")
            canvas.drawLine(midX + 8f * d, cy, onuX - r, cy, linePaint)
            canvas.drawLine(onuX + r, cy, rtrX - r, cy, linePaint)

            // লাল ক্রস (Cut Point)
            linePaint.color = Color.parseColor("#EF4444")
            linePaint.strokeWidth = 2.6f * d
            val cs = 5.5f * d
            canvas.drawLine(midX - cs, cy - cs, midX + cs, cy + cs, linePaint)
            canvas.drawLine(midX + cs, cy - cs, midX - cs, cy + cs, linePaint)

            drawNode(canvas, oltX, cy, r, d, "#7F1D1D", "#F87171", "#FCA5A5", "OLT")
            drawNode(canvas, onuX, cy, r, d, "#1E293B", "#64748B", "#94A3B8", "LOS")
            drawNode(canvas, rtrX, cy, r, d, "#1E293B", "#64748B", "#94A3B8", "WiFi")

            textPaint.textSize = 12.5f * d
            textPaint.color = Color.parseColor("#FCA5A5")
            val cutText = if (oltName.isNotBlank()) "$oltName  •  NO LASER (CUT)" else "NO LASER  •  FIBER CUT"
            canvas.drawText(cutText, w / 2f, h - 8f * d, textPaint)
        }
    }

    private fun drawNode(
        canvas: Canvas, cx: Float, cy: Float, r: Float, d: Float,
        fillHex: String, strokeHex: String, txtHex: String, label: String
    ) {
        nodeFill.color = Color.parseColor(fillHex)
        nodeStroke.color = Color.parseColor(strokeHex)
        nodeStroke.strokeWidth = 2f * d
        canvas.drawCircle(cx, cy, r, nodeFill)
        canvas.drawCircle(cx, cy, r, nodeStroke)
        textPaint.color = Color.parseColor(txtHex)
        textPaint.textSize = 8.5f * d
        canvas.drawText(label, cx, cy + 3.2f * d, textPaint)
    }
}
