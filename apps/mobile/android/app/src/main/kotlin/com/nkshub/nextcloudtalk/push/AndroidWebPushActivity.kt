package com.nkshub.nextcloudtalk.push

import android.Manifest
import android.app.RemoteInput
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.FrameLayout
import com.nkshub.nextcloudtalk.attachments.AttachmentSaverActivityLifecycle
import com.nkshub.nextcloudtalk.attachments.AttachmentRuntimeChannel
import com.nkshub.nextcloudtalk.attachments.AttachmentTransferChannel
import com.nkshub.nextcloudtalk.attachments.AttachmentTransferService
import com.nkshub.nextcloudtalk.background.BackgroundDrain
import com.nkshub.nextcloudtalk.background.TextSendOwnershipChannel
import com.nkshub.nextcloudtalk.background.PendingRevocationStorage
import com.nkshub.nextcloudtalk.calls.CallAudioFocus
import com.nkshub.nextcloudtalk.calls.CallForegroundChannel
import com.nkshub.nextcloudtalk.calls.CallForegroundService
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import com.nkshub.nextcloudtalk.calls.CallPictureInPicture
import com.nkshub.nextcloudtalk.calls.CallProximityLock
import com.nkshub.nextcloudtalk.calls.CallTelecom
import com.nkshub.nextcloudtalk.calls.ScreenShareChannel
import com.nkshub.nextcloudtalk.calls.ScreenShareService
import com.nkshub.nextcloudtalk.attachments.ChatAttachmentSaver
import com.nkshub.nextcloudtalk.clipboard.ClipboardImageChannel
import com.nkshub.nextcloudtalk.contacts.ContactPickerChannel
import com.nkshub.nextcloudtalk.emoji.EmojiGlyphChannel
import com.nkshub.nextcloudtalk.stickers.StickerTiltChannel
import com.nkshub.nextcloudtalk.stickers.StickerSubjectChannel
import com.nkshub.nextcloudtalk.updates.AndroidInstallSource
import com.nkshub.nextcloudtalk.window.FlutterWindowInsetsRepair
import com.nkshub.nextcloudtalk.share.AndroidShareCaptureResult
import com.nkshub.nextcloudtalk.share.AndroidShareDelivery
import com.nkshub.nextcloudtalk.share.AndroidShareInbox
import com.nkshub.nextcloudtalk.shortcuts.ConversationShortcuts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.ArrayDeque
import java.util.concurrent.Executors

class AndroidWebPushActivity : FlutterFragmentActivity() {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var methodChannel: MethodChannel? = null
    private var deepLinkChannel: MethodChannel? = null
    private var shareChannel: MethodChannel? = null
    private var deviceKeyChannel: MethodChannel? = null
    private var deviceKeyStore: AndroidPushDeviceKeyStore? = null
    private var fcmChannel: MethodChannel? = null
    private var contactPickerChannel: ContactPickerChannel? = null
    private var emojiGlyphChannel: EmojiGlyphChannel? = null
    private var stickerTilt: StickerTiltChannel? = null
    private var stickerSubject: StickerSubjectChannel? = null
    private var clipboardImageChannel: ClipboardImageChannel? = null
    private var installSourceChannel: MethodChannel? = null
    private var backgroundDrainChannel: MethodChannel? = null
    private var shortcutChannel: MethodChannel? = null
    private var callAudioFocusChannel: EventChannel? = null
    private var callProximityChannel: MethodChannel? = null
    private var callProximity: CallProximityLock? = null
    private var callTelecom: CallTelecom? = null
    private var callPictureInPicture: CallPictureInPicture? = null
    private var screenShareChannel: MethodChannel? = null
    private var attachmentTransferChannel: MethodChannel? = null
    private var callForegroundMethodChannel: MethodChannel? = null
    private var callForegroundChannel: CallForegroundChannel? = null
    private var attachmentSaver: AttachmentSaverActivityLifecycle? = null
    private val shareExecutor = Executors.newSingleThreadExecutor()
    private val shareInbox by lazy { AndroidShareInbox(applicationContext) }
    private val fcmTokenListener: (String) -> Unit = { token ->
        mainHandler.post {
            fcmChannel?.invokeMethod("tokenRefreshed", token)
        }
    }
    private val fcmMessageListener: (String) -> Unit = { accountId ->
        mainHandler.post {
            fcmChannel?.invokeMethod("pushReceived", accountId)
        }
    }
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingCameraPermissionResult: MethodChannel.Result? = null
    private var cameraPermissionChannel: MethodChannel? = null
    private val notificationOpenDelivery = AndroidNotificationOpenDelivery { notification ->
        mainHandler.post {
            methodChannel?.invokeMethod("notificationOpened", notification)
        }
    }
    private val deepLinkDelivery = AndroidNotificationOpenDelivery { link ->
        mainHandler.post {
            deepLinkChannel?.invokeMethod("linkOpened", link)
        }
    }
    private val shareDelivery = AndroidShareDelivery { share ->
        mainHandler.post {
            shareChannel?.invokeMethod("shareOpened", share)
        }
    }
    private val notifierListener: (Int) -> Unit = { count ->
        mainHandler.post {
            methodChannel?.invokeMethod("eventsAvailable", mapOf("count" to count))
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        notificationAction(intent)?.route?.let(notificationOpenDelivery::opened)
        notificationOpen(intent)?.let(notificationOpenDelivery::opened)
        deepLinkOpen(intent)?.let(deepLinkDelivery::opened)
        captureShare(intent, deduplicatePending = true)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        stickerTilt?.dispose()
        stickerTilt = StickerTiltChannel(this, flutterEngine.dartExecutor.binaryMessenger, lifecycle)
        stickerSubject?.dispose()
        stickerSubject = StickerSubjectChannel(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        TextSendOwnershipChannel.attach(flutterEngine)
        AttachmentRuntimeChannel.attach(flutterEngine)
        PendingRevocationStorage.attach(flutterEngine, applicationContext)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        )
        val handler = AndroidWebPushChannel(applicationContext, this)
        channel.setMethodCallHandler(handler)
        methodChannel = channel
        AndroidWebPushNotifier.attach(notifierListener)

        val deepLink = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DEEP_LINK_CHANNEL_NAME,
        )
        deepLink.setMethodCallHandler { call, result ->
            if (call.method == "getLaunchLink") {
                result.success(takeLaunchDeepLink())
            } else {
                result.notImplemented()
            }
        }
        deepLinkChannel = deepLink

        val share = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SHARE_CHANNEL_NAME,
        )
        share.setMethodCallHandler { call, result ->
            when (call.method) {
                "getLaunchShare" -> result.success(shareDelivery.markReadyAndTakeLaunch())
                "completeShare" -> {
                    val id = call.argument<String>("id")
                    if (id == null) {
                        result.error("invalid-share", "A share id is required.", null)
                    } else {
                        shareExecutor.execute {
                            val completed = shareInbox.complete(id)
                            mainHandler.post { result.success(completed) }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        shareChannel = share

        // The camera plugin never reports a refused camera back to Dart on
        // Android, so the QR scanner asks the platform itself.
        val cameraPermission = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CAMERA_PERMISSION_CHANNEL_NAME,
        )
        cameraPermission.setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(cameraPermissionStatus())
                "request" -> requestCameraPermission(result)
                else -> result.notImplemented()
            }
        }
        cameraPermissionChannel = cameraPermission

        shareExecutor.execute {
            shareInbox.pending().forEach(shareDelivery::opened)
        }

        // The push-v2 device key is independent of Web Push: it belongs to the
        // proxy transport, but it lives on the same engine, so it is wired here
        // rather than in a second activity.
        val deviceKey = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AndroidPushDeviceKeyStore.CHANNEL_NAME,
        )
        val deviceKeyHandler = AndroidPushDeviceKeyStore()
        deviceKey.setMethodCallHandler(deviceKeyHandler)
        deviceKeyChannel = deviceKey
        deviceKeyStore = deviceKeyHandler

        val fcm = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AndroidFcmChannel.CHANNEL_NAME,
        )
        fcm.setMethodCallHandler(AndroidFcmChannel(applicationContext))
        fcmChannel = fcm
        AndroidFcmChannel.attach(fcmTokenListener)
        AndroidFcmChannel.attachMessages(fcmMessageListener)

        contactPickerChannel = ContactPickerChannel(
            this,
            flutterEngine.dartExecutor.binaryMessenger,
        )
        emojiGlyphChannel?.dispose()
        emojiGlyphChannel = EmojiGlyphChannel(flutterEngine.dartExecutor.binaryMessenger)
        clipboardImageChannel?.dispose()
        clipboardImageChannel = ClipboardImageChannel(
            applicationContext,
            flutterEngine.dartExecutor.binaryMessenger,
        )
        attachmentSaver?.dispose()
        attachmentSaver = ChatAttachmentSaver(
            this,
            flutterEngine.dartExecutor.binaryMessenger,
        )

        // Both directions of the scheduled wake: Dart registers the job
        // through this, and the job reaches Dart back through it while this
        // engine is the one that exists.
        val drain = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BackgroundDrain.CHANNEL,
        )
        drain.setMethodCallHandler { call, result ->
            when (call.method) {
                "ensureScheduled" -> {
                    BackgroundDrain.ensureScheduled(applicationContext)
                    result.success(null)
                }
                "scheduleOnce" -> {
                    BackgroundDrain.scheduleOnce(applicationContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        backgroundDrainChannel = drain
        BackgroundDrain.attachForeground(drain)

        // Who installed this build, which decides whether the update check is
        // offered at all on Android.
        val installSource = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AndroidInstallSource.CHANNEL_NAME,
        )
        installSource.setMethodCallHandler(AndroidInstallSource(applicationContext))
        installSourceChannel = installSource

        val shortcuts = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ConversationShortcuts.CHANNEL_NAME,
        )
        shortcuts.setMethodCallHandler(ConversationShortcuts(applicationContext))
        shortcutChannel = shortcuts

        // Only streams while a call is listening; the handler takes audio focus
        // on subscribe and gives it back on cancel.
        val audioFocus = EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CallAudioFocus.CHANNEL_NAME,
        )
        audioFocus.setStreamHandler(CallAudioFocus(applicationContext))
        callAudioFocusChannel = audioFocus

        // The screen is blanked by the platform while the lock is held; the
        // activity releases it below so it cannot outlive the call.
        val proximity = CallProximityLock(applicationContext)
        val proximityChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CallProximityLock.CHANNEL_NAME,
        )
        proximityChannel.setMethodCallHandler(proximity)
        callProximityChannel = proximityChannel
        callProximity = proximity

        // Puts a joined call into the system's own call lifecycle. Detached
        // below, which also takes down any call record the system still holds.
        callTelecom?.detach()
        val telecom = CallTelecom(applicationContext)
        telecom.attach(
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                CallTelecom.CHANNEL_NAME,
            ),
        )
        callTelecom = telecom

        callPictureInPicture?.detach()
        val pictureInPicture = CallPictureInPicture(this)
        pictureInPicture.attach(
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                CallPictureInPicture.CHANNEL_NAME,
            ),
        )
        callPictureInPicture = pictureInPicture

        val screenShare = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ScreenShareService.CHANNEL_NAME,
        )
        screenShare.setMethodCallHandler(ScreenShareChannel(applicationContext))
        screenShareChannel = screenShare
        val attachmentTransfer = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AttachmentTransferService.CHANNEL_NAME,
        )
        attachmentTransfer.setMethodCallHandler(AttachmentTransferChannel(applicationContext))
        attachmentTransferChannel = attachmentTransfer
        val foreground = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CallForegroundService.CHANNEL_NAME)
        val foregroundHandler = CallForegroundChannel(this) {
            lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)
        }
        foreground.setMethodCallHandler(foregroundHandler)
        callForegroundMethodChannel = foreground
        callForegroundChannel = foregroundHandler
        lifecycle.addObserver(object : DefaultLifecycleObserver {
            override fun onResume(owner: LifecycleOwner) {
                foregroundHandler.onResume()
            }
        })
    }

    override fun provideRootLayout(context: Context): FrameLayout =
        super.provideRootLayout(context).also { FlutterWindowInsetsRepair.watchKeyboardDismissals(it) }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        clipboardImageChannel?.windowFocusChanged(hasFocus)
        if (!hasFocus) {
            return
        }
        // Coming back from another activity - the picture picker above all - is
        // where Flutter's keyboard-inset deferral gets stuck, and where the
        // whole app is left laying out into a keyboard-sized viewport. Posted,
        // because the window's own insets for this focus are not in yet.
        val content = findViewById<View>(android.R.id.content) ?: return
        content.post {
            FlutterWindowInsetsRepair.flutterViewIn(content)?.let(
                FlutterWindowInsetsRepair::repair,
            )
        }
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        callPictureInPicture?.onUserLeaveHint()
    }

    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration,
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        callPictureInPicture?.onPictureInPictureModeChanged(isInPictureInPictureMode)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (attachmentSaver?.onActivityResult(requestCode, resultCode, data) == true) {
            return
        }
        if (contactPickerChannel?.onActivityResult(requestCode, resultCode, data) == true) {
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        notificationAction(intent)?.route?.let(notificationOpenDelivery::opened)
        notificationOpen(intent)?.let(notificationOpenDelivery::opened)
        deepLinkOpen(intent)?.let(deepLinkDelivery::opened)
        captureShare(intent, deduplicatePending = false)
    }

    internal fun registrationPermissionStatus(): Map<String, String> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return mapOf("status" to "granted")
        }
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
            return mapOf("status" to "granted")
        }
        val asked = getSharedPreferences(PERMISSION_PREFERENCES, MODE_PRIVATE)
            .getBoolean(PERMISSION_ASKED, false)
        return mapOf("status" to if (asked) "denied" else "notDetermined")
    }

    internal fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(mapOf("status" to "granted"))
            return
        }
        if (pendingPermissionResult != null) {
            result.error(
                "permission_request_in_progress",
                "A notification permission request is already active.",
                null,
            )
            return
        }
        pendingPermissionResult = result
        setPermissionAsked(true)
        requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            NOTIFICATION_PERMISSION_REQUEST,
        )
    }

    internal fun cameraPermissionStatus(): Map<String, String> {
        if (checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            return mapOf("status" to "granted")
        }
        val asked = getSharedPreferences(PERMISSION_PREFERENCES, MODE_PRIVATE)
            .getBoolean(CAMERA_PERMISSION_ASKED, false)
        return mapOf("status" to if (asked) "denied" else "notDetermined")
    }

    internal fun requestCameraPermission(result: MethodChannel.Result) {
        if (checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            result.success(mapOf("status" to "granted"))
            return
        }
        if (pendingCameraPermissionResult != null) {
            result.error(
                "permission_request_in_progress",
                "A camera permission request is already active.",
                null,
            )
            return
        }
        pendingCameraPermissionResult = result
        setCameraPermissionAsked(true)
        requestPermissions(
            arrayOf(Manifest.permission.CAMERA),
            CAMERA_PERMISSION_REQUEST,
        )
    }

    internal fun takeLaunchNotification(): Map<String, Any?>? {
        return notificationOpenDelivery.markReadyAndTakeLaunch()
    }

    internal fun takeLaunchDeepLink(): Map<String, Any?>? {
        return deepLinkDelivery.markReadyAndTakeLaunch()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (callForegroundChannel?.onRequestPermissionsResult(requestCode, grantResults) == true) return
        if (requestCode == CAMERA_PERMISSION_REQUEST) {
            // An empty result means the request was interrupted, not refused,
            // so the next attempt must be allowed to prompt again.
            if (grantResults.isEmpty()) {
                setCameraPermissionAsked(false)
            }
            val cameraResult = pendingCameraPermissionResult ?: return
            pendingCameraPermissionResult = null
            cameraResult.success(cameraPermissionStatus())
            return
        }
        if (requestCode != NOTIFICATION_PERMISSION_REQUEST) {
            return
        }
        if (grantResults.isEmpty()) {
            setPermissionAsked(false)
        }
        val result = pendingPermissionResult ?: return
        pendingPermissionResult = null
        result.success(registrationPermissionStatus())
    }

    override fun onStop() {
        // Nothing is on screen any more; Dart reports the room again on resume.
        AndroidSystemNotifications.setOpenRoom(null, null)
        super.onStop()
    }

    override fun onDestroy() {
        stickerTilt?.dispose()
        stickerTilt = null
        stickerSubject?.dispose()
        stickerSubject = null
        AndroidWebPushNotifier.detach(notifierListener)
        if (pendingPermissionResult != null) {
            setPermissionAsked(false)
        }
        pendingPermissionResult?.error(
            "permission_request_cancelled",
            "The notification permission request was cancelled.",
            null,
        )
        pendingPermissionResult = null
        pendingCameraPermissionResult?.error(
            "permission_request_cancelled",
            "The camera permission request was cancelled.",
            null,
        )
        pendingCameraPermissionResult = null
        cameraPermissionChannel?.setMethodCallHandler(null)
        cameraPermissionChannel = null
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        deepLinkChannel?.setMethodCallHandler(null)
        deepLinkChannel = null
        shareChannel?.setMethodCallHandler(null)
        shareChannel = null
        deviceKeyChannel?.setMethodCallHandler(null)
        deviceKeyChannel = null
        deviceKeyStore?.dispose()
        deviceKeyStore = null
        AndroidFcmChannel.detach(fcmTokenListener)
        AndroidFcmChannel.detachMessages(fcmMessageListener)
        fcmChannel?.setMethodCallHandler(null)
        fcmChannel = null
        contactPickerChannel?.dispose()
        contactPickerChannel = null
        emojiGlyphChannel?.dispose()
        emojiGlyphChannel = null
        clipboardImageChannel?.dispose()
        clipboardImageChannel = null
        BackgroundDrain.detachForeground(backgroundDrainChannel)
        backgroundDrainChannel?.setMethodCallHandler(null)
        backgroundDrainChannel = null
        shortcutChannel?.setMethodCallHandler(null)
        shortcutChannel = null
        installSourceChannel?.setMethodCallHandler(null)
        installSourceChannel = null
        callAudioFocusChannel?.setStreamHandler(null)
        callAudioFocusChannel = null
        callProximityChannel?.setMethodCallHandler(null)
        callProximityChannel = null
        callProximity?.release()
        callProximity = null
        callTelecom?.detach()
        callTelecom = null
        callPictureInPicture?.detach()
        callPictureInPicture = null
        screenShareChannel?.setMethodCallHandler(null)
        screenShareChannel = null
        attachmentTransferChannel?.setMethodCallHandler(null)
        attachmentTransferChannel = null
        callForegroundChannel?.dispose()
        callForegroundChannel = null
        callForegroundMethodChannel?.setMethodCallHandler(null)
        callForegroundMethodChannel = null
        disposeAttachmentSaver()
        shareExecutor.shutdown()
        super.onDestroy()
    }

    internal fun installAttachmentSaverForTest(saver: AttachmentSaverActivityLifecycle) {
        attachmentSaver?.dispose()
        attachmentSaver = saver
    }

    internal fun disposeAttachmentSaver() {
        attachmentSaver?.dispose()
        attachmentSaver = null
    }

    internal fun notificationOpen(intent: Intent?): Map<String, Any?>? {
        val openIntent = intent ?: return null
        val token = AndroidSystemNotifications.notificationOpenToken(openIntent, packageName)
            ?: return null
        return runCatching {
            AndroidWebPushStore(applicationContext).consumeNotificationOpen(token)
        }.getOrNull()
    }

    internal fun notificationAction(intent: Intent?): NotificationActionLaunch? {
        val actionIntent = intent ?: return null
        val request = AndroidSystemNotifications.notificationActionRequest(
            actionIntent,
            packageName,
        ) ?: return null
        val (kind, token) = request
        val replyText = if (kind == NotificationActionKind.REPLY) {
            RemoteInput.getResultsFromIntent(actionIntent)
                ?.getCharSequence(AndroidSystemNotifications.REPLY_RESULT_KEY)
                ?.toString()
                ?.trim()
                ?.take(AndroidSystemNotifications.MAX_REPLY_LENGTH)
        } else {
            null
        }
        return runCatching {
            AndroidSystemNotifications.performAction(
                applicationContext,
                kind,
                token,
                replyText,
            )
        }.getOrNull()
    }

    internal fun deepLinkOpen(intent: Intent?): Map<String, Any?>? {
        val openIntent = intent ?: return null
        if (openIntent.action != Intent.ACTION_VIEW) {
            return null
        }
        val uri = openIntent.data ?: return null
        return mapOf("uri" to uri.toString())
    }

    private fun setCameraPermissionAsked(asked: Boolean) {
        getSharedPreferences(PERMISSION_PREFERENCES, MODE_PRIVATE)
            .edit()
            .putBoolean(CAMERA_PERMISSION_ASKED, asked)
            .apply()
    }

    private fun setPermissionAsked(asked: Boolean) {
        getSharedPreferences(PERMISSION_PREFERENCES, MODE_PRIVATE)
            .edit()
            .putBoolean(PERMISSION_ASKED, asked)
            .apply()
    }

    private fun captureShare(intent: Intent?, deduplicatePending: Boolean) {
        shareExecutor.execute {
            when (val result = shareInbox.capture(intent, deduplicatePending)) {
                is AndroidShareCaptureResult.Accepted -> shareDelivery.opened(result.share)
                AndroidShareCaptureResult.Ignored,
                is AndroidShareCaptureResult.Rejected,
                -> Unit
            }
        }
    }

    companion object {
        private const val CHANNEL_NAME = "com.nkshub.nextcloudtalk/android_web_push"
        private const val DEEP_LINK_CHANNEL_NAME = "com.nkshub.nextcloudtalk/deep_link"
        private const val SHARE_CHANNEL_NAME = "com.nkshub.nextcloudtalk/share"
        internal const val PERMISSION_PREFERENCES = "android_web_push_permission"
        internal const val PERMISSION_ASKED = "asked"
        internal const val CAMERA_PERMISSION_ASKED = "camera_asked"
        private const val CAMERA_PERMISSION_CHANNEL_NAME =
            "com.nkshub.nextcloudtalk/camera_permission"
        internal const val NOTIFICATION_PERMISSION_REQUEST = 4107
        internal const val CAMERA_PERMISSION_REQUEST = 4108
    }
}

internal class AndroidNotificationOpenDelivery(
    private val deliver: (Map<String, Any?>) -> Unit,
) {
    private val pending = ArrayDeque<Map<String, Any?>>()
    private var ready = false

    fun opened(notification: Map<String, Any?>) {
        val liveNotification = synchronized(this) {
            if (!ready) {
                if (pending.size >= MAX_PENDING_NOTIFICATION_OPENS) {
                    val launch = pending.removeFirst()
                    pending.removeFirst()
                    pending.addFirst(launch)
                }
                pending.addLast(notification)
                null
            } else {
                notification
            }
        }
        liveNotification?.let(deliver)
    }

    fun markReadyAndTakeLaunch(): Map<String, Any?>? {
        val callbacks = mutableListOf<Map<String, Any?>>()
        val launch = synchronized(this) {
            if (ready) {
                return null
            }
            ready = true
            val first = pending.pollFirst()
            while (pending.isNotEmpty()) {
                callbacks.add(pending.removeFirst())
            }
            first
        }
        callbacks.forEach(deliver)
        return launch
    }

    companion object {
        internal const val MAX_PENDING_NOTIFICATION_OPENS = 128
    }
}
