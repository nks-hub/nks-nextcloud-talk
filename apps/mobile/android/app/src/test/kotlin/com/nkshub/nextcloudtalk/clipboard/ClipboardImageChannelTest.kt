package com.nkshub.nextcloudtalk.clipboard

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.pm.ProviderInfo
import android.content.res.AssetFileDescriptor
import android.net.Uri
import android.os.Bundle
import android.os.ParcelFileDescriptor
import android.os.PersistableBundle
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.nio.ByteBuffer
import java.util.concurrent.AbstractExecutorService
import java.util.concurrent.TimeUnit
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.shadows.ShadowContentResolver

@RunWith(RobolectricTestRunner::class)
class ClipboardImageChannelTest {
    @get:Rule
    val files = TemporaryFolder()

    @Test
    fun streamWithinTheLimitIsReadWhole() {
        val bytes = ByteArray(200_000) { it.toByte() }

        assertArrayEquals(bytes, readCapped(bytes.inputStream(), 200_000))
    }

    @Test
    fun streamOverTheLimitIsRefused() {
        assertNull(readCapped(ByteArray(200_001).inputStream(), 200_000))
    }

    @Test
    fun textClipIsNotAnImage() {
        assertNull(clipId(ClipDescription("label", arrayOf("text/plain")), 1))
    }

    @Test
    fun imageClipWithoutTimestampIsNamedByTheChangeCount() {
        // A description built by hand, not one the clipboard stamped.
        val description = ClipDescription("label", arrayOf("image/png"))

        assertEquals("android-change-3", clipId(description, 3))
        assertNotEquals(clipId(description, 3), clipId(description, 4))
    }

    @Test
    fun aGenericUriCanSupplyTheImageAfterAPlainTextItem() {
        val bytes = byteArrayOf(1, 2, 3, 4)
        val image = files.newFile().apply { writeBytes(bytes) }
        val uri = Uri.parse("content://clipboard.test/image")
        val provider = object : FileProvider() {
            override fun getType(uri: Uri) = "application/octet-stream"

            override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor =
                ParcelFileDescriptor.open(image, ParcelFileDescriptor.MODE_READ_ONLY)
        }
        registerProvider(uri, provider)
        val clip = ClipData("image", arrayOf("image/png"), ClipData.Item("caption"))
        clip.addItem(ClipData.Item(uri))

        val resolver = RuntimeEnvironment.getApplication().contentResolver
        assertArrayEquals(bytes, readClipboardImage(clip, resolver, bytes.size))
        assertNull(readClipboardImage(clip, resolver, bytes.size - 1))
    }

    @Test
    fun aDocumentCanExposeItsImageAsATypedStream() {
        val bytes = byteArrayOf(5, 6, 7, 8)
        val image = files.newFile().apply { writeBytes(bytes) }
        val uri = Uri.parse("content://clipboard.test/virtual")
        val provider = object : FileProvider() {
            override fun getType(uri: Uri) = "application/x-document"

            override fun getStreamTypes(uri: Uri, mimeTypeFilter: String) =
                arrayOf("image/png")

            override fun openTypedAssetFile(
                uri: Uri,
                mimeTypeFilter: String,
                opts: Bundle?,
            ): AssetFileDescriptor = AssetFileDescriptor(
                ParcelFileDescriptor.open(image, ParcelFileDescriptor.MODE_READ_ONLY),
                0,
                image.length(),
            )
        }
        registerProvider(uri, provider)
        val clip = ClipData("image", arrayOf("image/png"), ClipData.Item(uri))

        val resolver = RuntimeEnvironment.getApplication().contentResolver
        assertArrayEquals(bytes, readClipboardImage(clip, resolver, bytes.size))
    }

    @Test
    fun anImageReadOnceIsStillReadAfterAndroidTakesTheAccessBack() {
        val bytes = byteArrayOf(9, 8, 7, 6)
        val source = RevocableImage(files.newFile().apply { writeBytes(bytes) })
        val clip = source.publish("content://clipboard.test/revoked")
        val resolver = RuntimeEnvironment.getApplication().contentResolver
        val kept = KeptClipboardImage(files.newFolder())

        assertArrayEquals(bytes, kept.read(clip, "android-17", resolver, bytes.size))
        source.revoked = true

        assertArrayEquals(bytes, kept.read(clip, "android-17", resolver, bytes.size))
        assertNull(kept.read(clip, "android-17", resolver, bytes.size - 1))
    }

    @Test
    fun theKeptImageIsDroppedOnceTheClipboardHoldsAnotherClip() {
        val bytes = byteArrayOf(9, 8, 7, 6)
        val source = RevocableImage(files.newFile().apply { writeBytes(bytes) })
        val clip = source.publish("content://clipboard.test/replaced")
        val resolver = RuntimeEnvironment.getApplication().contentResolver
        val directory = files.newFolder()
        val kept = KeptClipboardImage(directory)
        kept.read(clip, "android-17", resolver, bytes.size)

        kept.forgetAllBut("android-17")
        assertEquals(listOf("android-17"), directory.list()?.toList())
        kept.forgetAllBut("android-18")
        source.revoked = true

        assertEquals(emptyList<String>(), directory.list()?.toList())
        assertNull(kept.read(clip, "android-17", resolver, bytes.size))
    }

    @Test
    fun aClipNamedByTheChangeCountIsNotKept() {
        // The count starts over with the process, so the name can come back
        // for another clip.
        val bytes = byteArrayOf(9, 8, 7, 6)
        val source = RevocableImage(files.newFile().apply { writeBytes(bytes) })
        val clip = source.publish("content://clipboard.test/unnamed")
        val resolver = RuntimeEnvironment.getApplication().contentResolver
        val kept = KeptClipboardImage(files.newFolder())

        assertArrayEquals(bytes, kept.read(clip, "android-change-1", resolver, bytes.size))
        source.revoked = true

        assertNull(kept.read(clip, "android-change-1", resolver, bytes.size))
    }

    @Test
    fun samsungsNewestImageIsReadThroughItsDescriptor() {
        val bytes = byteArrayOf(4, 3, 2, 1)
        val image = files.newFile().apply { writeBytes(bytes) }
        val service = FakeSamsungClipboard(FakeSamsungImageClip(77, image))

        val clip = checkNotNull(SamsungImageClip.latest(service))

        assertEquals(listOf(2), service.formats)
        assertEquals("android-samsung-77", clip.id)
        assertArrayEquals(bytes, clip.use { it.read(bytes.size) })
        assertNull(checkNotNull(SamsungImageClip.latest(service)).use { it.read(bytes.size - 1) })
    }

    @Test
    fun aSamsungClipboardWithoutANewestImageOffersNothing() {
        val image = files.newFile().apply { writeBytes(byteArrayOf(1)) }

        assertNull(SamsungImageClip.latest(null))
        assertNull(SamsungImageClip.latest(FakeSamsungClipboard(null)))
        // One UI 7 answers with the Android clip whatever format is asked for.
        assertNull(SamsungImageClip.latest(FakeSamsungClipboard(FakeSamsungUriClip())))
        assertNull(SamsungImageClip.latest(FakeSamsungClipboard(FakeSamsungImageClip(78, image, secret = true))))
        assertNull(SamsungImageClip.latest(Any()))
    }

    @Test
    fun aSamsungImageThatReadsEmptyIsNoImage() {
        // The file is there before the screenshot has been written into it.
        val service = FakeSamsungClipboard(FakeSamsungImageClip(79, files.newFile()))

        assertNull(checkNotNull(SamsungImageClip.latest(service)).use { it.read(1024) })
    }

    @Test
    fun anImageItsSourceMarkedSensitiveIsNotKept() {
        val bytes = byteArrayOf(9, 8, 7, 6)
        val source = RevocableImage(files.newFile().apply { writeBytes(bytes) })
        val clip = source.publish("content://clipboard.test/sensitive")
        clip.description.extras = PersistableBundle().apply {
            putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
        }
        val resolver = RuntimeEnvironment.getApplication().contentResolver
        val directory = files.newFolder()
        val kept = KeptClipboardImage(directory)

        assertArrayEquals(bytes, kept.read(clip, "android-17", resolver, bytes.size))
        source.revoked = true

        assertEquals(emptyList<String>(), directory.list()?.toList())
        assertNull(kept.read(clip, "android-17", resolver, bytes.size))
    }

    @Test
    fun onlyAFocusedWindowThatFindsNoClipDropsTheKeptImage() {
        val fixture = channelWithKeptImage("content://clipboard.test/cleared")
        fixture.clipboard.clearPrimaryClip()

        // Without the focus Android reports no clip whatever is there.
        fixture.channel.windowFocusChanged(false)
        fixture.call("peek")
        assertEquals(1, fixture.kept().size)

        fixture.channel.windowFocusChanged(true)
        fixture.call("peek")
        assertEquals(emptyList<String>(), fixture.kept())
    }

    @Test
    fun anAnsweredClipIsNoLongerKept() {
        val fixture = channelWithKeptImage("content://clipboard.test/answered")

        fixture.call("forget")

        assertEquals(emptyList<String>(), fixture.kept())
    }

    private fun channelWithKeptImage(address: String): ChannelFixture {
        val context = RuntimeEnvironment.getApplication()
        val clip = RevocableImage(files.newFile().apply { writeBytes(byteArrayOf(9, 8, 7, 6)) })
            .publish(address)
        val clipboard = context.getSystemService(ClipboardManager::class.java)
        clipboard.setPrimaryClip(clip)
        val fixture = ChannelFixture(
            ClipboardImageChannel(context, NoopMessenger(), InlineExecutor()),
            clipboard,
            File(context.cacheDir, "clipboard-offer"),
        )
        fixture.call("read", 1024)
        assertEquals(1, fixture.kept().size)
        return fixture
    }

    private class ChannelFixture(
        val channel: ClipboardImageChannel,
        val clipboard: ClipboardManager,
        private val directory: File,
    ) {
        fun call(method: String, arguments: Any? = null) =
            channel.onMethodCall(MethodCall(method, arguments), IgnoredResult())

        fun kept(): List<String> = directory.list()?.toList().orEmpty()
    }

    private inner class RevocableImage(private val image: File) {
        var revoked = false

        fun publish(address: String): ClipData {
            val uri = Uri.parse(address)
            registerProvider(uri, object : FileProvider() {
                override fun getType(uri: Uri) = if (revoked) null else "image/png"

                override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
                    if (revoked) throw SecurityException("no access to $uri")
                    return ParcelFileDescriptor.open(image, ParcelFileDescriptor.MODE_READ_ONLY)
                }
            })
            return ClipData("image", arrayOf("image/png"), ClipData.Item(uri))
        }
    }

    private fun registerProvider(uri: Uri, provider: FileProvider) {
        val authority = checkNotNull(uri.authority)
        provider.attachInfo(RuntimeEnvironment.getApplication(), ProviderInfo().apply {
            this.authority = authority
            grantUriPermissions = true
        })
        ShadowContentResolver.registerProviderInternal(authority, provider)
    }
}

class FakeSamsungClipboard(private val latest: Any?) {
    val formats = mutableListOf<Int>()

    fun getLatestClip(format: Int): Any? {
        formats += format
        return latest
    }
}

class FakeSamsungImageClip(
    val clipId: Long,
    private val image: File,
    private val secret: Boolean = false,
) {
    fun getImageFileDescriptor(): ParcelFileDescriptor =
        ParcelFileDescriptor.open(image, ParcelFileDescriptor.MODE_READ_ONLY)

    fun isProtected() = secret
}

class FakeSamsungUriClip {
    val clipId = 5L

    fun isProtected() = false
}

private class InlineExecutor : AbstractExecutorService() {
    private var down = false

    override fun execute(command: Runnable) = command.run()

    override fun shutdown() {
        down = true
    }

    override fun shutdownNow(): List<Runnable> {
        down = true
        return emptyList()
    }

    override fun isShutdown() = down

    override fun isTerminated() = down

    override fun awaitTermination(timeout: Long, unit: TimeUnit) = true
}

private class IgnoredResult : MethodChannel.Result {
    override fun success(result: Any?) = Unit

    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) = Unit

    override fun notImplemented() = Unit
}

private class NoopMessenger : BinaryMessenger {
    override fun send(channel: String, message: ByteBuffer?) = Unit

    override fun send(
        channel: String,
        message: ByteBuffer?,
        callback: BinaryMessenger.BinaryReply?,
    ) = Unit

    override fun setMessageHandler(
        channel: String,
        handler: BinaryMessenger.BinaryMessageHandler?,
    ) = Unit
}
