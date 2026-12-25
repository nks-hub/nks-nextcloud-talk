package com.nkshub.nextcloudtalk.clipboard

import android.annotation.SuppressLint
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.ContentResolver
import android.content.Context
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.Closeable
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * Lets the composer suggest the image waiting on the clipboard.
 *
 * `peek` only reads the clip description. That is the part Android hands out
 * without the "pasted from your clipboard" notice, so it is safe to ask every
 * time the chat returns to the foreground. `read` takes the content, which does raise
 * the notice; Dart calls it once per new clip, when the suggestion is about to
 * be shown.
 *
 * An image that is the newest entry of Samsung's own clipboard comes before
 * Android's clip, see [SamsungImageClip].
 */
class ClipboardImageChannel(
    private val context: Context,
    messenger: BinaryMessenger,
    private val executor: ExecutorService = Executors.newSingleThreadExecutor(),
) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private val kept = KeptClipboardImage(File(context.cacheDir, "clipboard-offer"))

    // Asked only before Android 12: from there on, reading a clipboard shows
    // the paste notice.
    @SuppressLint("WrongConstant")
    private val samsung: Any? = if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
        context.getSystemService("semclipboard")
    } else {
        null
    }

    // Counts the clips seen while the app runs, for releases whose description
    // carries no timestamp.
    @Volatile
    private var changes = 0L
    private val listener = ClipboardManager.OnPrimaryClipChangedListener {
        changes++
        announceChange()
    }

    // Without the focus Android reports no clip whatever the clipboard holds.
    private var focused = false

    init {
        channel.setMethodCallHandler(this)
        clipboard.addPrimaryClipChangedListener(listener)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "peek" -> result.success(peek())
            "read" -> {
                val maximumBytes = (call.arguments as? Number)?.toInt()
                if (maximumBytes == null || maximumBytes <= 0) {
                    result.error("invalid_arguments", "Expected a byte limit.", null)
                    return
                }
                executor.execute {
                    val bytes = try {
                        read(maximumBytes)
                    } catch (_: Exception) {
                        // A revoked URI grant or a vanished provider: no image.
                        null
                    }
                    mainHandler.post { result.success(bytes) }
                }
            }
            "forget" -> {
                forgetKeptBut(null)
                result.success(null)
            }
            "writePng" -> {
                val bytes = call.arguments as? ByteArray
                if (bytes == null || bytes.isEmpty() || bytes.size > MAXIMUM_BYTES) {
                    result.success(false)
                    return
                }
                executor.execute {
                    val written = try {
                        writePng(bytes)
                    } catch (_: IOException) {
                        false
                    } catch (_: SecurityException) {
                        false
                    } catch (_: IllegalArgumentException) {
                        false
                    }
                    mainHandler.post { result.success(written) }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun peek(): String? {
        SamsungImageClip.latest(samsung)?.use { image ->
            forgetKeptBut(null)
            return image.id
        }
        val description = try {
            clipboard.primaryClipDescription
        } catch (_: SecurityException) {
            null
        }
        if (description == null) {
            if (focused) forgetKeptBut(null)
            return null
        }
        return clipId(description, changes).also(::forgetKeptBut)
    }

    // Queued behind a read under way, which would otherwise write its copy
    // after this.
    private fun forgetKeptBut(id: String?) = executor.execute { kept.forgetAllBut(id) }

    private fun read(maximumBytes: Int): ByteArray? {
        SamsungImageClip.latest(samsung)?.use { image -> return image.read(maximumBytes) }
        val clip = clipboard.primaryClip ?: return null
        return kept.read(
            clip,
            clipId(clip.description, changes),
            context.contentResolver,
            maximumBytes,
        )
    }

    private fun writePng(bytes: ByteArray): Boolean {
        val directory = File(context.cacheDir, "clipboard-images")
        if (!directory.mkdirs() && !directory.isDirectory) return false
        val image = File.createTempFile("image-", ".png", directory)
        var published = false
        try {
            image.writeBytes(bytes)
            val uri = FileProvider.getUriForFile(context, "${context.packageName}.clipboard_images", image)
            clipboard.setPrimaryClip(ClipData.newUri(context.contentResolver, "image.png", uri))
            published = true
        } finally {
            if (!published) image.delete()
        }
        val cutoff = System.currentTimeMillis() - TimeUnit.DAYS.toMillis(1)
        directory.listFiles()?.forEach { previous ->
            if (previous != image && previous.lastModified() < cutoff) previous.delete()
        }
        return true
    }

    fun windowFocusChanged(hasFocus: Boolean) {
        focused = hasFocus
        if (hasFocus) announceChange()
    }

    private fun announceChange() {
        channel.invokeMethod("changed", null)
    }

    fun dispose() {
        clipboard.removePrimaryClipChangedListener(listener)
        channel.setMethodCallHandler(null)
        executor.shutdown()
    }

    companion object {
        const val CHANNEL_NAME = "com.nkshub.nextcloudtalk/clipboard_image"
        private const val MAXIMUM_BYTES = 25 * 1024 * 1024
    }
}

class ClipboardImageFileProvider : FileProvider()

/**
 * Keeps the image of the clip read last. Android takes the access to a clip's
 * content back from an app that is updated or force-stopped and does not
 * grant it again for the same clip, so without the copy that clip could be
 * neither previewed nor sent until something else is copied.
 *
 * An owner that has deleted the image looks the same from here, so such a
 * clip is served from the copy as well, for as long as it is on the clipboard.
 */
internal class KeptClipboardImage(private val directory: File) {
    /** The image of [clip], named [id]: from its owner, or else the copy. */
    fun read(
        clip: ClipData,
        id: String?,
        resolver: ContentResolver,
        maximumBytes: Int,
    ): ByteArray? {
        val bytes = readClipboardImage(clip, resolver, maximumBytes)
        val copy = copyOf(id) ?: return bytes
        if (bytes == null) {
            return try {
                copy.takeIf { it.isFile && it.length() <= maximumBytes }?.readBytes()
            } catch (_: IOException) {
                null
            }
        }
        if (!copy.isFile && !clip.description.isSensitive()) {
            try {
                if (directory.mkdirs() || directory.isDirectory) {
                    val part = File(directory, copy.name + PART_SUFFIX)
                    part.writeBytes(bytes)
                    if (!part.renameTo(copy)) part.delete()
                }
            } catch (_: IOException) {
                // The clip stays readable for as long as Android allows it.
            }
        }
        return bytes
    }

    /** Drops every copy but the one of the clip named [id]. */
    fun forgetAllBut(id: String?) {
        val name = copyOf(id)?.name
        directory.listFiles()?.forEach { file ->
            if (name == null || (file.name != name && file.name != name + PART_SUFFIX)) {
                file.delete()
            }
        }
    }

    // The change count starts over with the process, so such a name can come
    // back for another clip.
    private fun copyOf(id: String?): File? =
        id?.takeUnless { it.startsWith(CHANGE_COUNT_PREFIX) }?.let { File(directory, it) }

    // What the copying app asked the system not to show, on Android 13 and
    // later, is not written to disk either.
    private fun ClipDescription.isSensitive(): Boolean =
        extras?.getBoolean(ClipDescription.EXTRA_IS_SENSITIVE) == true

    private companion object {
        const val PART_SUFFIX = ".part"
    }
}

/**
 * The image Samsung's own clipboard holds as its newest entry. One UI on
 * Android 10 puts a screenshot only there, while Android's clipboard goes on
 * reporting what was copied before it, or nothing.
 */
internal class SamsungImageClip private constructor(
    val id: String,
    private val descriptor: ParcelFileDescriptor,
) : Closeable {
    fun read(maximumBytes: Int): ByteArray? = try {
        ParcelFileDescriptor.AutoCloseInputStream(descriptor)
            .use { readCapped(it, maximumBytes) }
            // Empty while the screenshot is still being written.
            ?.takeIf { it.isNotEmpty() }
    } catch (_: IOException) {
        null
    }

    override fun close() {
        try {
            descriptor.close()
        } catch (_: IOException) {
            // Already closed by a read.
        }
    }

    companion object {
        private const val IMAGE_FORMAT = 2

        /**
         * Null when [service] is not Samsung's clipboard, or its newest entry
         * is not an image this app may see.
         */
        fun latest(service: Any?): SamsungImageClip? {
            service ?: return null
            return try {
                val clip = service.javaClass
                    .getMethod("getLatestClip", Int::class.javaPrimitiveType)
                    .invoke(service, IMAGE_FORMAT) ?: return null
                val type = clip.javaClass
                if (type.getMethod("isProtected").invoke(clip) == true) return null
                val id = type.getMethod("getClipId").invoke(clip) ?: return null
                // Missing on every other kind of clip, which newer releases
                // answer with whatever format is asked for.
                val descriptor = type.getMethod("getImageFileDescriptor").invoke(clip)
                    as? ParcelFileDescriptor ?: return null
                SamsungImageClip("android-samsung-$id", descriptor)
            } catch (_: ReflectiveOperationException) {
                null
            } catch (_: RuntimeException) {
                null
            }
        }
    }
}

internal fun readClipboardImage(
    clip: ClipData,
    resolver: ContentResolver,
    maximumBytes: Int,
): ByteArray? {
    if (!clip.description.hasMimeType("image/*")) return null
    for (index in 0 until clip.itemCount) {
        val uri = clip.getItemAt(index).uri ?: continue
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) continue
        val bytes = try {
            openImage(resolver, uri)?.use { readCapped(it, maximumBytes) }
        } catch (_: IOException) {
            null
        } catch (_: SecurityException) {
            null
        }
        if (bytes != null && bytes.isNotEmpty()) return bytes
    }
    return null
}

private fun openImage(resolver: ContentResolver, uri: Uri): InputStream? {
    val type = resolver.getType(uri)
    if (type?.startsWith("image/") == true) return resolver.openInputStream(uri)

    // A provider can expose an image stream separately from the document's MIME type.
    val streamType = resolver.getStreamTypes(uri, "image/*")?.firstOrNull()
    if (streamType != null) {
        return resolver.openTypedAssetFileDescriptor(uri, streamType, null)?.createInputStream()
    }
    return if (type == null || type == "application/octet-stream") {
        resolver.openInputStream(uri)
    } else {
        null
    }
}

/**
 * Names an image clip so that a new copy gets a new name; null for a clip
 * that is not an image.
 */
internal fun clipId(description: ClipDescription, changes: Long): String? {
    if (!description.hasMimeType("image/*")) {
        return null
    }
    val timestamp = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) description.timestamp else 0L
    return if (timestamp > 0L) "android-$timestamp" else "$CHANGE_COUNT_PREFIX$changes"
}

private const val CHANGE_COUNT_PREFIX = "android-change-"

/** The whole stream, or null as soon as it turns out longer than [maximumBytes]. */
internal fun readCapped(input: InputStream, maximumBytes: Int): ByteArray? {
    val out = ByteArrayOutputStream()
    val buffer = ByteArray(64 * 1024)
    while (true) {
        val count = input.read(buffer)
        if (count < 0) {
            return out.toByteArray()
        }
        if (out.size() + count > maximumBytes) {
            return null
        }
        out.write(buffer, 0, count)
    }
}
