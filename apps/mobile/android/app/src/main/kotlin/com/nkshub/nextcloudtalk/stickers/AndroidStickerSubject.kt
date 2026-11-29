package com.nkshub.nextcloudtalk.stickers

import android.content.Context
import android.graphics.Bitmap
import android.os.SystemClock
import com.google.android.gms.common.moduleinstall.ModuleInstall
import com.google.android.gms.common.moduleinstall.ModuleInstallRequest
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.segmentation.subject.Subject
import com.google.mlkit.vision.segmentation.subject.SubjectSegmentation
import com.google.mlkit.vision.segmentation.subject.SubjectSegmenterOptions
import java.util.concurrent.TimeUnit
import kotlin.math.roundToInt

internal class AndroidStickerSubject(context: Context) {
    private val modules by lazy { ModuleInstall.getClient(context) }
    private val client = lazy {
        val masks = SubjectSegmenterOptions.SubjectResultOptions.Builder()
            .enableConfidenceMask()
            .build()
        SubjectSegmentation.getClient(
            SubjectSegmenterOptions.Builder().enableMultipleSubjects(masks).build(),
        )
    }
    private var available = false
    private var nextInstallRequest = 0L
    @Volatile private var disposed = false

    fun lift(width: Int, height: Int, rgba: ByteArray, point: List<Number>?): ByteArray? {
        if (disposed) return null
        if (width !in 1..512 || height !in 1..512 || rgba.size != width * height * 4) return null
        val x = point?.getOrNull(0)?.toDouble()
        val y = point?.getOrNull(1)?.toDouble()
        if (point != null && (x == null || y == null || x !in 0.0..1.0 || y !in 0.0..1.0)) return null
        val segmenter = synchronized(this) { if (disposed) null else client.value } ?: return null
        if (!available) {
            available = Tasks.await(modules.areModulesAvailable(segmenter), 2, TimeUnit.SECONDS)
                .areModulesAvailable()
            if (!available) {
                val now = SystemClock.elapsedRealtime()
                if (now >= nextInstallRequest) {
                    nextInstallRequest = now + TimeUnit.MINUTES.toMillis(2)
                    modules.installModules(ModuleInstallRequest.newBuilder().addApi(segmenter).build())
                }
                return null
            }
        }
        val colors = IntArray(width * height) { i ->
            val p = 4 * i
            ((rgba[p + 3].toInt() and 255) shl 24) or
                ((rgba[p].toInt() and 255) shl 16) or
                ((rgba[p + 1].toInt() and 255) shl 8) or (rgba[p + 2].toInt() and 255)
        }
        val bitmap = Bitmap.createBitmap(colors, width, height, Bitmap.Config.ARGB_8888)
        val inference = segmenter.process(InputImage.fromBitmap(bitmap, 0))
        try {
            val subjects = Tasks.await(inference, 6, TimeUnit.SECONDS).subjects
            if (disposed) return null
            val px = x?.let { (it * width).toInt().coerceAtMost(width - 1) }
            val py = y?.let { (it * height).toInt().coerceAtMost(height - 1) }
            return coverage(subjects, width, height, px, py)
        } catch (error: Exception) {
            available = false
            throw error
        } finally {
            // A timed-out inference may still be reading the bitmap.
            inference.addOnCompleteListener { bitmap.recycle() }
        }
    }

    private fun coverage(subjects: List<Subject>, width: Int, height: Int, x: Int?, y: Int?): ByteArray? {
        var best: Subject? = null
        var score = 0f
        for (subject in subjects) {
            val mask = subject.confidenceMask ?: continue
            val w = subject.width
            val h = subject.height
            val left = subject.startX
            val top = subject.startY
            if (w !in 1..width || h !in 1..height || left !in 0..(width - w) || top !in 0..(height - h) ||
                mask.limit() < w * h
            ) continue
            val weight = if (x != null && y != null) {
                if (x !in left until left + w || y !in top until top + h) continue
                mask[(y - top) * w + (x - left)].takeIf { it >= .5f } ?: continue
            } else {
                var area = 0f
                for (i in 0 until w * h) area += mask[i]
                area
            }
            if (weight > score) {
                best = subject
                score = weight
            }
        }
        val subject = best ?: return null
        val mask = subject.confidenceMask ?: return null
        val output = ByteArray(width * height)
        for (row in 0 until subject.height) {
            val dest = (subject.startY + row) * width + subject.startX
            for (column in 0 until subject.width) {
                val confidence = mask[row * subject.width + column]
                output[dest + column] = (((confidence - .08f) / .84f).coerceIn(0f, 1f) * 255)
                    .roundToInt().toByte()
            }
        }
        return output
    }

    @Synchronized fun close() {
        disposed = true
        if (client.isInitialized()) client.value.close()
    }
}
