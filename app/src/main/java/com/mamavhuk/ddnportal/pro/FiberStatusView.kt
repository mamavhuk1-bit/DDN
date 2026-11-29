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
        duration = 1800L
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
    private val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
    private val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE }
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
        setMeasuredDimension(
            resolveSize((260 * d).toInt(), widthMeasureSpec),
            resolveSize((84 * d).toInt(), heightMeasureSpec)
        )
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val d = resources.displayMetrics.density
        val w = width.toFloat()
        val h = height.toFloat()

        val padX = 24f * d
        val oltX = padX
        val onuX = w * 0.46f
        val rtrX = w - padX
        val cy = h * 0.42f
        val r = 14.5f * d

        if (isOnline) {
            // ১. OLT -> ONU অপটিক্যাল ফাইবার লিংক (সবুজ লেজার পালস >>)
            linePaint.strokeWidth = 2.4f * d
            linePaint.color = Color.parseColor("#3334D399")
            canvas.drawLine(oltX + r, cy, onuX - r, cy, linePaint)

            linePaint.color = Color.parseColor("#34D399")
            linePaint.strokeWidth = 2.1f * d
            val span1 = (onuX - r) - (oltX + r)
            for (i in 0..2) {
                val p = (phase + i / 3f) % 1f
                val ax = (oltX + r) + span1 * p
                val sz = 3.8f * d
                canvas.drawLine(ax - sz, cy - sz, ax, cy, linePaint)
                canvas.drawLine(ax - sz, cy + sz, ax, cy, linePaint)
            }

            // ২. ONU <-> Wi-Fi Router ফুল-ডুপ্লেক্স ডিজিটাল ডেটা চ্যানেল
            val linkStart = onuX + r + 2f * d
            val linkEnd = rtrX - r - 2f * d
            val span2 = linkEnd - linkStart

            linePaint.strokeWidth = 2f * d
            linePaint.color = Color.parseColor("#3838BDF8")
            canvas.drawLine(linkStart, cy, linkEnd, cy, linePaint)

            // দাগের ওপরে: ডাউনলোড ডিজিটাল প্যাকেট (ONU -> Wi-Fi : 1-0-1-0)
            val dlBits = arrayOf("1", "0", "1", "0", "1")
            textPaint.textSize = 8.5f * d
            for (i in dlBits.indices) {
                val p = (phase + i / dlBits.size.toFloat()) % 1f
                val bx = linkStart + span2 * p
                val by = cy - 9.5f * d
                val alpha = (Math.sin(p * Math.PI) * 255).toInt().coerceIn(35, 255)
                drawDigitalPacket(canvas, bx, by, d, dlBits[i], alpha, 56, 189, 248)
            }

            // দাগের নিচে: আপলোড ডিজিটাল প্যাকেট ফিরে আসছে (Wi-Fi -> ONU : 0-1-0-1)
            val ulBits = arrayOf("0", "1", "0", "1", "0")
            for (i in ulBits.indices) {
                val p = (phase + i / ulBits.size.toFloat()) % 1f
                val bx = linkEnd - span2 * p
                val by = cy + 9.5f * d
                val alpha = (Math.sin(p * Math.PI) * 255).toInt().coerceIn(35, 255)
                drawDigitalPacket(canvas, bx, by, d, ulBits[i], alpha, 251, 191, 36)
            }

            // নোড ১ ও ২: OLT এবং ONU
            drawNode(canvas, oltX, cy, r, d, "#064E3B", "#34D399", "#A7F3D0", "OLT")
            drawNode(canvas, onuX, cy, r, d, "#064E3B", "#34D399", "#A7F3D0", "ONU")

            // নোড ৩: 4K ক্রিস্প ভেক্টর Wi-Fi রাউটার আইকন + অ্যানিমেটেড ওয়াই-ফাই ওয়েভ
            draw4kWifiRouter(canvas, rtrX, cy, r, d, phase)

            // নিচের বড় ও স্পষ্ট OLT পোর্ট নাম + LASER OK ব্যানার
            textPaint.textSize = 12.5f * d
            textPaint.color = Color.parseColor("#6EE7B7")
            val banner = if (oltName.isNotBlank()) "$oltName  •  LASER OK" else "OPTICAL SIGNAL  •  LASER OK"
            canvas.drawText(banner, w / 2f, h - 5f * d, textPaint)

        } else {
            // ফাইবার কাট অবস্থা
            val midX = (oltX + onuX) / 2f
            linePaint.strokeWidth = 2.5f * d
            linePaint.color = Color.parseColor("#F87171")
            canvas.drawLine(oltX + r, cy, midX - 8f * d, cy, linePaint)

            linePaint.color = Color.parseColor("#475569")
            canvas.drawLine(midX + 8f * d, cy, onuX - r, cy, linePaint)
            canvas.drawLine(onuX + r, cy, rtrX - r, cy, linePaint)

            linePaint.color = Color.parseColor("#EF4444")
            linePaint.strokeWidth = 2.6f * d
            val cs = 5.5f * d
            canvas.drawLine(midX - cs, cy - cs, midX + cs, cy + cs, linePaint)
            canvas.drawLine(midX + cs, cy - cs, midX - cs, cy + cs, linePaint)

            drawNode(canvas, oltX, cy, r, d, "#7F1D1D", "#F87171", "#FCA5A5", "OLT")
            drawNode(canvas, onuX, cy, r, d, "#1E293B", "#64748B", "#94A3B8", "LOS")
            draw4kWifiRouter(canvas, rtrX, cy, r, d, -1f)

            textPaint.textSize = 12.5f * d
            textPaint.color = Color.parseColor("#FCA5A5")
            val cutText = if (oltName.isNotBlank()) "$oltName  •  NO LASER (CUT)" else "NO LASER  •  FIBER CUT"
            canvas.drawText(cutText, w / 2f, h - 5f * d, textPaint)
        }
    }

    private fun drawDigitalPacket(
        canvas: Canvas, cx: Float, cy: Float, d: Float,
        bit: String, alpha: Int, rCol: Int, gCol: Int, bCol: Int
    ) {
        val boxW = 6.2f * d
        val boxH = 5.4f * d
        val rect = RectF(cx - boxW, cy - boxH, cx + boxW, cy + boxH)

        // ডিজিটাল প্যাকেট ক্যাপসুল ব্যাকগ্রাউন্ড ও বর্ডার
        fillPaint.color = Color.argb((alpha * 0.24f).toInt(), rCol, gCol, bCol)
        canvas.drawRoundRect(rect, 2.5f * d, 2.5f * d, fillPaint)

        strokePaint.color = Color.argb((alpha * 0.75f).toInt(), rCol, gCol, bCol)
        strokePaint.strokeWidth = 0.9f * d
        canvas.drawRoundRect(rect, 2.5f * d, 2.5f * d, strokePaint)

        textPaint.color = Color.argb(alpha, rCol, gCol, bCol)
        canvas.drawText(bit, cx, cy + 3.0f * d, textPaint)
    }

    private fun draw4kWifiRouter(
        canvas: Canvas, cx: Float, cy: Float, r: Float, d: Float, animPhase: Float
    ) {
        val active = animPhase >= 0f
        fillPaint.color = Color.parseColor(if (active) "#082F49" else "#1E293B")
        strokePaint.color = Color.parseColor(if (active) "#38BDF8" else "#64748B")
        strokePaint.strokeWidth = 2f * d
        canvas.drawCircle(cx, cy, r, fillPaint)
        canvas.drawCircle(cx, cy, r, strokePaint)

        // ৪কে রাউটার বডি ও ডুয়াল অ্যান্টেনা
        val bodyW = 7.5f * d
        val bodyH = 2.6f * d
        val bodyTop = cy + 3.2f * d
        val bodyRect = RectF(cx - bodyW, bodyTop, cx + bodyW, bodyTop + bodyH * 2f)

        fillPaint.color = Color.parseColor(if (active) "#38BDF8" else "#64748B")
        canvas.drawRoundRect(bodyRect, 1.8f * d, 1.8f * d, fillPaint)

        // রাউটার LED ডট
        fillPaint.color = Color.parseColor(if (active) "#34D399" else "#EF4444")
        canvas.drawCircle(cx - 3.5f * d, bodyTop + bodyH, 1.0f * d, fillPaint)
        canvas.drawCircle(cx, bodyTop + bodyH, 1.0f * d, fillPaint)
        canvas.drawCircle(cx + 3.5f * d, bodyTop + bodyH, 1.0f * d, fillPaint)

        // বাম ও ডান অ্যান্টেনা
        linePaint.color = Color.parseColor(if (active) "#7DD3FC" else "#64748B")
        linePaint.strokeWidth = 1.5f * d
        canvas.drawLine(cx - 5f * d, bodyTop, cx - 6.5f * d, bodyTop - 4.5f * d, linePaint)
        canvas.drawLine(cx + 5f * d, bodyTop, cx + 6.5f * d, bodyTop - 4.5f * d, linePaint)

        // রাউটারের ওপরে ৩টি অ্যানিমেটেড ওয়াই-ফাই সিগন্যাল আর্চ
        val waveCenterY = bodyTop - 1.5f * d
        for (idx in 1..3) {
            val wr = (2.8f + idx * 2.5f) * d
            val alpha = if (active) {
                val wavePulse = ((animPhase * 3f - (idx - 1) * 0.6f) % 3f)
                if (wavePulse in 0f..1.8f) 255 else 95
            } else 80
            linePaint.color = if (active) Color.argb(alpha, 125, 211, 252) else Color.argb(alpha, 100, 116, 139)
            linePaint.strokeWidth = 1.45f * d
            val arcRect = RectF(cx - wr, waveCenterY - wr, cx + wr, waveCenterY + wr)
            canvas.drawArc(arcRect, -135f, 90f, false, linePaint)
        }
    }

    private fun drawNode(
        canvas: Canvas, cx: Float, cy: Float, r: Float, d: Float,
        fillHex: String, strokeHex: String, txtHex: String, label: String
    ) {
        fillPaint.color = Color.parseColor(fillHex)
        strokePaint.color = Color.parseColor(strokeHex)
        strokePaint.strokeWidth = 2f * d
        canvas.drawCircle(cx, cy, r, fillPaint)
        canvas.drawCircle(cx, cy, r, strokePaint)
        textPaint.color = Color.parseColor(txtHex)
        textPaint.textSize = 8.5f * d
        canvas.drawText(label, cx, cy + 3.2f * d, textPaint)
    }
}
