package com.nkshub.nextcloudtalk.stickers

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

class StickerSubjectChannel(context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(
        messenger,
        "com.nkshub.nextcloudtalk/sticker_subject",
        StandardMethodCodec.INSTANCE,
        messenger.makeBackgroundTaskQueue(),
    )
    private val extractor = AndroidStickerSubject(context)

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method != "lift") {
                result.notImplemented()
            } else {
                val coverage = try {
                    val width = call.argument<Int>("width")
                    val height = call.argument<Int>("height")
                    val rgba = call.argument<ByteArray>("rgba")
                    val point = call.argument<List<Number>>("point")
                    if (width == null || height == null || rgba == null) null
                    else extractor.lift(width, height, rgba, point)
                } catch (_: Exception) {
                    null
                } catch (_: LinkageError) {
                    // A device without working Google Play services uses the local editor.
                    null
                }
                result.success(coverage)
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        extractor.close()
    }
}
