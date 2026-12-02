package com.nkshub.nextcloudtalk.shortcuts

import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import androidx.annotation.RequiresApi
import com.nkshub.nextcloudtalk.push.AndroidWebPushActivity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Publishes recently active conversations as launcher shortcuts.
 *
 * The launcher displays a local bitmap. Opening a shortcut resolves its room
 * link against signed-in accounts without handing credentials to the launcher.
 */
class ConversationShortcuts(private val context: Context) : MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "publish" -> {
                val entries = call.argument<List<Map<String, Any?>>>("shortcuts") ?: emptyList()
                result.success(publish(entries))
            }
            "pinSupported" -> result.success(pinSupported())
            "requestPin" -> {
                val entry = call.argument<Map<String, Any?>>("shortcut")
                result.success(entry != null && requestPin(entry))
            }
            else -> result.notImplemented()
        }
    }

    /**
     * Whether this launcher takes pinned shortcuts at all.
     *
     * Android 8 added the request; a launcher is still free to say no, and
     * several do. Asking first keeps an action that cannot work off the menu
     * instead of failing after it is chosen.
     */
    private fun pinSupported(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return false
        }
        val manager = context.getSystemService(ShortcutManager::class.java) ?: return false
        return runCatching { manager.isRequestPinShortcutSupported }.getOrDefault(false)
    }

    /**
     * Asks the launcher to pin one conversation.
     *
     * `true` means the request reached the launcher, which then asks the
     * person: it is never proof that a pin exists. Nothing here writes to the
     * dynamic set, so a pinned conversation survives the recent list churning.
     */
    private fun requestPin(entry: Map<String, Any?>): Boolean {
        if (!pinSupported()) {
            return false
        }
        val manager = context.getSystemService(ShortcutManager::class.java) ?: return false
        val info = shortcut(entry, forSharing = false) ?: return false
        return runCatching { manager.requestPinShortcut(info, null) }.getOrDefault(false)
    }

    /** Replaces the whole dynamic set and reports how many shortcuts stuck. */
    private fun publish(entries: List<Map<String, Any?>>): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) {
            return 0
        }
        val manager = context.getSystemService(ShortcutManager::class.java) ?: return 0
        val limit = manager.maxShortcutCountPerActivity.coerceAtLeast(0)
        val shortcuts = entries.mapNotNull { shortcut(it) }.take(limit)
        // The system rate-limits a background app rather than throwing, so the
        // returned count is what actually reached the launcher, not what was
        // asked for.
        return runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val previous = manager.getShortcuts(
                    ShortcutManager.FLAG_MATCH_DYNAMIC or ShortcutManager.FLAG_MATCH_CACHED,
                )
                val shareableIds = shortcuts.filter { SHARE_CATEGORY in it.categories.orEmpty() }
                    .map { it.id }.toSet()
                manager.removeLongLivedShortcuts(previous.map { it.id }.filter { it !in shareableIds })
            }
            if (shortcuts.isEmpty()) {
                manager.removeAllDynamicShortcuts()
                return@runCatching 0
            }
            if (manager.setDynamicShortcuts(shortcuts)) shortcuts.size else 0
        }.getOrDefault(0)
    }

    @RequiresApi(Build.VERSION_CODES.N_MR1)
    private fun shortcut(entry: Map<String, Any?>, forSharing: Boolean = true): ShortcutInfo? {
        val id = (entry["id"] as? String)?.takeIf { it.isNotBlank() } ?: return null
        val label = (entry["label"] as? String)?.takeIf { it.isNotBlank() } ?: return null
        val uri = (entry["uri"] as? String)?.takeIf { it.isNotBlank() } ?: return null
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(uri))
            .setClass(context, AndroidWebPushActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val builder = ShortcutInfo.Builder(context, id)
            .setShortLabel(label.take(MAX_SHORT_LABEL))
            .setLongLabel(label.take(MAX_LONG_LABEL))
            .setIcon(conversationIcon(entry["avatarPng"] as? ByteArray, label))
            .setIntent(intent)
        if (forSharing && entry["shareable"] == true) {
            builder.setCategories(setOf(SHARE_CATEGORY))
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                builder.setLongLived(true)
            }
        }
        return builder.build()
    }

    internal fun conversationIcon(png: ByteArray?, label: String): Icon {
        if (png != null && png.size in 1..65536) {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(png, 0, png.size, bounds)
            if (bounds.outWidth in 1..96 && bounds.outHeight in 1..96) {
                BitmapFactory.decodeByteArray(png, 0, png.size)?.let { return Icon.createWithBitmap(it) }
            }
        }
        val bitmap = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.HSVToColor(floatArrayOf((label.hashCode() and 0xffff) % 360f, 0.58f, 0.52f))
        }
        canvas.drawCircle(48f, 48f, 47f, paint)
        paint.color = Color.WHITE
        paint.textSize = 46f
        paint.textAlign = Paint.Align.CENTER
        val first = String(Character.toChars(label.trimStart().codePointAt(0)))
        canvas.drawText(first, 48f, 48f - (paint.ascent() + paint.descent()) / 2, paint)
        return Icon.createWithBitmap(bitmap)
    }

    companion object {
        const val CHANNEL_NAME = "com.nkshub.nextcloudtalk/shortcuts"
        private const val SHARE_CATEGORY = "com.nkshub.nextcloudtalk.category.CONVERSATION"

        // Launchers truncate long names themselves; these caps only keep a
        // pathological room name from being handed to the system verbatim.
        private const val MAX_SHORT_LABEL = 32
        private const val MAX_LONG_LABEL = 96
    }
}
