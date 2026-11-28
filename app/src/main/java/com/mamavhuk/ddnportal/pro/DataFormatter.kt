package com.mamavhuk.ddnportal.pro

import java.util.Locale

object DataFormatter {
    fun formatMbSmart(mb: Double): String {
        return if (mb >= 1024.0) {
            String.format(Locale.US, "%.2f GB", mb / 1024.0)
        } else {
            String.format(Locale.US, "%.2f MB", mb)
        }
    }

    fun parseUptimeToSeconds(uptime: String): Long {
        var total = 0L
        val dMatch = Regex("(\\d+)d").find(uptime)
        val hMatch = Regex("(\\d+)h").find(uptime)
        val mMatch = Regex("(\\d+)m").find(uptime)
        val sMatch = Regex("(\\d+)s").find(uptime)
        if (dMatch != null) total += dMatch.groupValues[1].toLong() * 86400
        if (hMatch != null) total += hMatch.groupValues[1].toLong() * 3600
        if (mMatch != null) total += mMatch.groupValues[1].toLong() * 60
        if (sMatch != null) total += sMatch.groupValues[1].toLong()
        return total
    }

    fun formatSecondsToUptime(totalSec: Long): String {
        val d = totalSec / 86400
        val h = (totalSec % 86400) / 3600
        val m = (totalSec % 3600) / 60
        val s = totalSec % 60
        return buildString {
            if (d > 0) append("${d}d ")
            if (h > 0 || d > 0) append("${h}h ")
            append("${m}m ${s}s")
        }
    }
}
