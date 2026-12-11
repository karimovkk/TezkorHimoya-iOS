package uz.tezkorhimoya.tezkor_himoya_app.feedback

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlin.math.sqrt

/**
 * Silkitib xato yuborish (2026-11-30) — kanal `tezkor/shake`.
 *
 * Dart `setEnabled(bool)` beradi (ilova ko'rinib turganda va sozlama yoqiq bo'lsa) — faqat shu paytda
 * akselerometr tinglanadi (tinch turganda batareya sarflanmaydi). 1,2 s ichida 2,6 g dan kuchli ikki
 * silkinish — bitta `shake` (keyingisi 1,5 s dan keyin). Ruxsat kerak emas; hech narsa log qilinmaydi.
 */
class ShakePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, SensorEventListener {
    private var channel: MethodChannel? = null
    private var sensors: SensorManager? = null
    private var listening = false
    private var hits = 0
    private var firstHit = 0L
    private var lastShake = 0L
    private val main = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        sensors = binding.applicationContext.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        channel = MethodChannel(binding.binaryMessenger, "tezkor/shake").also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        setEnabled(false)
        channel?.setMethodCallHandler(null)
        channel = null
        sensors = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setEnabled" -> {
                setEnabled(call.arguments as? Boolean ?: false)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun setEnabled(on: Boolean) {
        val sm = sensors ?: return
        if (on == listening) return
        if (on) {
            val accel = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) ?: return
            listening = sm.registerListener(this, accel, SensorManager.SENSOR_DELAY_UI)
        } else {
            sm.unregisterListener(this)
            listening = false
        }
        hits = 0
    }

    override fun onSensorChanged(event: SensorEvent) {
        val x = event.values[0] / SensorManager.GRAVITY_EARTH
        val y = event.values[1] / SensorManager.GRAVITY_EARTH
        val z = event.values[2] / SensorManager.GRAVITY_EARTH
        val g = sqrt(x * x + y * y + z * z)
        if (g < THRESHOLD_G) return
        val now = SystemClock.elapsedRealtime()
        if (hits == 0 || now - firstHit > WINDOW_MS) {
            hits = 1
            firstHit = now
            return
        }
        hits++
        if (hits >= 2 && now - lastShake > COOLDOWN_MS) {
            hits = 0
            lastShake = now
            main.post { channel?.invokeMethod("shake", null) }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private companion object {
        const val THRESHOLD_G = 2.6f
        const val WINDOW_MS = 1200L
        const val COOLDOWN_MS = 1500L
    }
}
