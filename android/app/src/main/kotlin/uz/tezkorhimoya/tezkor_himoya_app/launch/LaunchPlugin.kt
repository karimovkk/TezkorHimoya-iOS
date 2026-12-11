package uz.tezkorhimoya.tezkor_himoya_app.launch

import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/**
 * Tashqaridan ochishlar (bosh ekran vidjetlari, Google Assistant —
 * `res/xml/shortcuts.xml`, boshqa aniq Intent'lar) → Flutter. Kanal:
 * `tezkor/launch` (iOS'dagi `LaunchBridge.swift` bilan bir xil shartnoma).
 *
 * Dart → Android: `take` → `{to, source}` yoki null (o'rin bo'shaydi).
 * Android → Dart: `opened` — faqat signal (ma'lumotni Dart `take` bilan
 * oladi; sovuq ishga tushishda ham yo'qolmaydi).
 *
 * Intent: `tezkorhimoya://open?to=<kalit>`. Undan faqat manzil olinadi
 * (`^[a-z_]{1,24}$`, boshqasi — `home`): Activity eksport qilingan, Intent'ni
 * istalgan ilova yuborishi mumkin — u hech narsa yubormaydi, savol ham
 * keltirmaydi. Tezkor menyu (`quick_actions` plagini) bu yerdan o'tmaydi.
 *
 * To'lovdan qaytish (2026-11-23): `tezkorhimoya://pay/return` (Click/ATMOS
 * `return_url`) → `{to: payment_return, source: link}` — faqat signal.
 *
 * Taklif havolasi (2026-11-21): `tezkorhimoya://register?ref=<kod>` (brauzer
 * va messenjerdan — `AndroidManifest.xml` dagi VIEW + BROWSABLE filtr) →
 * `{to: register, ref, source: link}`. Bu "faqat manzil" qoidasining ONGLI
 * kengaytmasi: kod qat'iy ko'rinishda (`^[A-Za-z0-9_-]{3,32}$`, boshqasi —
 * hech narsa), u faqat ro'yxatdan o'tish formasidagi ko'rinadigan,
 * tahrirlanadigan maydonni to'ldiradi — hech narsa yuborilmaydi. Sayt havolasi
 * (`https://tezkorhimoya.uz/{uz,ru,en}/register?ref=`, App Link) — o'chiq
 * `.ReferralAppLinks` taxallusi yoqilgandagina keladi (egasi qarori 12).
 */
class LaunchPlugin :
    FlutterPlugin,
    ActivityAware,
    PluginRegistry.NewIntentListener,
    MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var activity: ActivityPluginBinding? = null
    private var pending: Map<String, String>? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        attach(binding)
        handle(binding.activity.intent, initial = true)
    }

    // Burilish va h.k.: Intent o'sha — qayta ko'rib chiqilmaydi.
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = attach(binding)

    override fun onDetachedFromActivityForConfigChanges() = detach()

    override fun onDetachedFromActivity() = detach()

    override fun onNewIntent(intent: Intent): Boolean = handle(intent, initial = false)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "take" -> {
                result.success(pending)
                pending = null
            }
            else -> result.notImplemented()
        }
    }

    private fun attach(binding: ActivityPluginBinding) {
        activity = binding
        binding.addOnNewIntentListener(this)
    }

    private fun detach() {
        activity?.removeOnNewIntentListener(this)
        activity = null
    }

    private fun handle(intent: Intent?, initial: Boolean): Boolean {
        if (intent == null) return false
        // Vazifaning eski Intent'i — sahifa qayta ochilmasin: "So'nggi
        // ilovalar"dan qayta qurilgan vazifa (FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY)
        // yoki jarayon o'lgandan keyingi tiklanish (MainActivity.onCreate
        // EXTRA_HANDLED qo'yadi — tizim Activity'ni asl Intent bilan qayta yaratadi,
        // bu yerda qo'yilgan belgi unda bo'lmaydi).
        if (initial && (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) return false
        if (intent.getBooleanExtra(EXTRA_HANDLED, false)) return false
        val data = intent.data ?: return false
        if (SCHEME.equals(data.scheme, ignoreCase = true) && PAY_HOST.equals(data.host, ignoreCase = true)) {
            // To'lovdan qaytish (Click/ATMOS `return_url`, 2026-11-23): faqat signal —
            // havoladagi hech narsa olinmaydi; Dart to'lov holatini backenddan qayta o'qiydi.
            intent.putExtra(EXTRA_HANDLED, true)
            pending = mapOf("to" to "payment_return", "source" to "link")
            channel?.invokeMethod("opened", null)
            return true
        }
        if (isReferralLink(data)) {
            val ref = data.getQueryParameter("ref")?.trim()
            intent.putExtra(EXTRA_HANDLED, true)
            // Noto'g'ri kod — ilova shunchaki ochiladi.
            if (ref == null || !REFERRAL.matches(ref)) return true
            pending = mapOf("to" to "register", "ref" to ref, "source" to "link")
            channel?.invokeMethod("opened", null)
            return true
        }
        if (!SCHEME.equals(data.scheme, ignoreCase = true) || !HOST.equals(data.host, ignoreCase = true)) return false
        val raw = data.getQueryParameter("to")
        val to = if (raw != null && KEY.matches(raw)) raw else "home"
        val source = if (intent.getStringExtra(EXTRA_SOURCE) == "widget") "widget" else "shortcut"
        intent.putExtra(EXTRA_HANDLED, true)
        pending = mapOf("to" to to, "source" to source)
        channel?.invokeMethod("opened", null)
        return true
    }

    /** `tezkorhimoya://register` yoki sayt havolasi `https://(www.)tezkorhimoya.uz/{uz,ru,en}/register`. */
    private fun isReferralLink(data: android.net.Uri): Boolean {
        if (SCHEME.equals(data.scheme, ignoreCase = true)) return REGISTER_HOST.equals(data.host, ignoreCase = true)
        if (!"https".equals(data.scheme, ignoreCase = true)) return false
        val host = data.host?.lowercase() ?: return false
        return host in WEB_HOSTS && WEB_REGISTER_PATH.matches(data.path ?: "")
    }

    companion object {
        private const val CHANNEL = "tezkor/launch"
        const val SCHEME = "tezkorhimoya"
        const val HOST = "open"

        /** Vidjet Intent'idagi manba belgisi ([LaunchIntents]). */
        const val EXTRA_SOURCE = "tezkor.launch.source"

        /** Intent ko'rib chiqilgan — qayta ochilmaydi (MainActivity tiklanishda ham qo'yadi). */
        const val EXTRA_HANDLED = "tezkor.launch.handled"
        private val KEY = Regex("^[a-z_]{1,24}$")

        /** Taklif havolasi: `tezkorhimoya://register?ref=<kod>`. */
        const val REGISTER_HOST = "register"

        /** To'lovdan qaytish: `tezkorhimoya://pay/return` (2026-11-23). */
        const val PAY_HOST = "pay"

        /** Taklif kodi (web `law/lib/referral.ts`). */
        private val REFERRAL = Regex("^[A-Za-z0-9_-]{3,32}$")
        private val WEB_HOSTS = setOf("tezkorhimoya.uz", "www.tezkorhimoya.uz")
        private val WEB_REGISTER_PATH = Regex("^/(uz|ru|en)/register/?$")
    }
}
