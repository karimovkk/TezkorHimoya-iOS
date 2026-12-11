package uz.tezkorhimoya.tezkor_himoya_app.device

import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Qurilma modeli (2026-12-01, MD §2: `device_label`) — kanal `tezkor/device_info`: `model` →
 * `{manufacturer, model}` (masalan, "samsung", "SM-S918B"). Nomni Dart yig'adi (`device_identity.dart`).
 * Ruxsat kerak emas; foydalanuvchi bergan qurilma nomi olinmaydi.
 */
class DeviceInfoPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "tezkor/device_info").also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "model" -> result.success(mapOf("manufacturer" to Build.MANUFACTURER.orEmpty(), "model" to Build.MODEL.orEmpty()))
            // OS versiyasi (2026-12-03 MD §1.1: `os_version`) — "14".
            "os" -> result.success(Build.VERSION.RELEASE.orEmpty())
            else -> result.notImplemented()
        }
    }
}
