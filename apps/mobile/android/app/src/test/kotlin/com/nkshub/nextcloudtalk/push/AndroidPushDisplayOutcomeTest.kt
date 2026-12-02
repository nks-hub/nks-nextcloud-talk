package com.nkshub.nextcloudtalk.push

import android.app.NotificationManager
import android.content.Context
import android.graphics.Bitmap
import java.io.File
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [29])
class AndroidPushDisplayOutcomeTest {
    private val context: Context = RuntimeEnvironment.getApplication()
    private val manager = context.getSystemService(NotificationManager::class.java)

    @After
    fun resetOpenRoom() {
        AndroidSystemNotifications.setOpenRoom(null, null)
        manager.cancelAll()
    }

    @Test
    fun reportsWhyAMessageWasNotPosted() {
        val otherApp = message(app = "files")
        val openChat = message(app = "spreed")
        AndroidSystemNotifications.setOpenRoom("account-a", "room-a")

        assertEquals(
            PushDisplayOutcome.FILTERED_OTHER_APP,
            AndroidSystemNotifications.apply(context, "account-a", otherApp),
        )
        assertEquals(
            PushDisplayOutcome.SUPPRESSED_OPEN_ROOM,
            AndroidSystemNotifications.apply(context, "account-a", openChat),
        )
        assertEquals(0, shadowOf(manager).allNotifications.size)
    }

    @Test
    fun reportsMissingFieldsWithoutOpeningTheEncryptedStore() {
        val missingSubject = message(app = "spreed", subject = null)

        assertEquals(
            PushDisplayOutcome.MISSING_FIELDS,
            AndroidSystemNotifications.apply(context, "account-a", missingSubject),
        )
        assertEquals(0, shadowOf(manager).allNotifications.size)
    }

    @Test
    fun loadsOnlyThePortraitForThisAccountAndRoom() {
        val account = "fc164f8250803ea8d41834f1de85821035d27d3747e83610789e0f8e5313b9c3"
        val room = "5bf7613fd327d969d279c233fc1a00049747b5f6eef11b8ef5bd381962571a28"
        val file = File(context.cacheDir, "notification-portraits/$account/$room.png")
        file.parentFile!!.mkdirs()
        try {
            val bitmap = Bitmap.createBitmap(8, 8, Bitmap.Config.ARGB_8888)
            file.outputStream().use { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
            assertEquals(8, AndroidSystemNotifications.cachedPortrait(context, "account-a", "room123")?.width)
            assertNull(AndroidSystemNotifications.cachedPortrait(context, "account-b", "room123"))
            assertNull(AndroidSystemNotifications.cachedPortrait(context, "account-a", "other123"))
            file.writeBytes(ByteArray(65537))
            assertNull(AndroidSystemNotifications.cachedPortrait(context, "account-a", "room123"))
        } finally {
            file.delete()
        }
    }

    private fun message(
        app: String,
        subject: String? = "Message",
        notificationId: Long = 901,
    ) = AndroidWebPushPayload.Message(
        notificationId = notificationId,
        app = app,
        subject = subject,
        type = "chat",
        objectId = "room-a",
    )
}
