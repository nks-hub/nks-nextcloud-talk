package com.nkshub.nextcloudtalk.stickers

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

class StickerTiltChannel(
    context: Context,
    messenger: BinaryMessenger,
    private val lifecycle: Lifecycle,
) : EventChannel.StreamHandler, SensorEventListener, DefaultLifecycleObserver {
    private val channel = EventChannel(messenger, "com.nkshub.nextcloudtalk/sticker_tilt")
    private val manager = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val sensor = manager.getDefaultSensor(Sensor.TYPE_GRAVITY)
        ?: manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
    private var sink: EventChannel.EventSink? = null
    private var running = false
    private var previousX = 0.0
    private var previousY = 0.0

    init {
        channel.setStreamHandler(this)
        lifecycle.addObserver(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        if (lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)) start()
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        stop()
    }

    private fun start() {
        if (!running && sensor != null && sink != null) {
            running = manager.registerListener(this, sensor, 66_667)
        }
    }

    private fun stop() {
        if (running) manager.unregisterListener(this)
        running = false
    }

    override fun onResume(owner: LifecycleOwner) = start()
    override fun onPause(owner: LifecycleOwner) = stop()

    override fun onSensorChanged(event: SensorEvent) {
        if (!running) return
        val gravity = SensorManager.GRAVITY_EARTH
        val x = (-event.values[0] / gravity).toDouble().coerceIn(-1.0, 1.0)
        val y = (event.values[1] / gravity).toDouble().coerceIn(-1.0, 1.0)
        previousX += 0.4 * (x - previousX)
        previousY += 0.4 * (y - previousY)
        sink?.success(listOf(previousX, previousY))
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    fun dispose() {
        stop()
        sink = null
        lifecycle.removeObserver(this)
        channel.setStreamHandler(null)
    }
}
