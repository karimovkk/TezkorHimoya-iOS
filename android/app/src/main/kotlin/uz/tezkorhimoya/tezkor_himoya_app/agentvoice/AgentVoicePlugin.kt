package uz.tezkorhimoya.tezkor_himoya_app.agentvoice

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioDeviceCallback
import android.media.AudioDeviceInfo
import android.media.AudioFocusRequest
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.media.audiofx.AcousticEchoCanceler
import android.media.audiofx.AutomaticGainControl
import android.media.audiofx.NoiseSuppressor
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit

/**
 * Ovozli AI yordamchi (backend `517cf9b`, MD `kdoc.md` §1, §11): mikrofon → 16 kHz mono PCM16 bo'laklari (100 ms,
 * 3200 bayt; EventChannel `tezkor/agent_voice/mic`) va javob ovozi — PCM16 ijrosi (tezlik — backend bergani,
 * standart 16 kHz). Yozish `VOICE_COMMUNICATION` manbasidan (tizim aks-sado bostirishi) + `AcousticEchoCanceler`/
 * `NoiseSuppressor`, ijro — `USAGE_VOICE_COMMUNICATION`. Ovoz hech qayerga yozilmaydi va log qilinmaydi.
 *
 * Kanal `tezkor/agent_voice`:
 * - `start` → "ok" | "denied" (mikrofon ruxsati yo'q) | "failed" (audio sozlanmadi) | "busy" (audio boshqa egada:
 *   LiveKit/WebRTC yoki telefon qo'ng'irog'i — `mode` NORMAL emas; seans allaqachon ishlayapti; audio fokus
 *   berilmadi; yozuv haqiqatda boshlanmadi). "busy" da hech narsa o'zgarmaydi (o'zgargani darhol qaytariladi).
 * - `stop` — takrorlansa ham xavfsiz; faqat shu plagin o'zgartirganini qaytaradi.
 * - `mute(Boolean)` — yozish davom etadi, bo'laklar yuborilmaydi.
 * - `play({bytes, rate})` — navbatga; `flush` — navbat va o'ynayotgan ovoz darhol tashlanadi (keyingi `play` ishlaydi).
 *
 * Mikrofon oqimidagi xatolar (`error` kodi): `interrupted` — tizim audioni oldi (audio fokus LOSS / LOSS_TRANSIENT),
 * `audio_lost` — yozish yoki ijro o'ldi va tiklanmadi. Ikkalasida xato yuboriladi va seans `stop` kabi yopiladi
 * (o'zi qayta boshlanmaydi).
 *
 * Mode, karnay, aloqa qurilmasi va SCO — butun jarayonniki: LiveKit (flutter_webrtc audioswitch) ham shu `AudioManager`
 * bilan ishlaydi. Har yopilishda (`stop`, fokus yo'qolishi, xato) faqat biz o'zgartirgan narsa qaytariladi: mode — NORMAL
 * ga (jarayonimizning NORMAL yozuvi faqat o'z yozuvimizni o'chiradi, telefon qo'ng'irog'i rejimiga tegmaydi), karnay —
 * hali biz qo'ygan holatda bo'lsa, aloqa qurilmasi va SCO — biz ochgan bo'lsa. LiveKit audioni olishidan (mikrofon yoki
 * birinchi ovoz treki — tarmoqdan keyin) oldin Dart seansni `stop` bilan yopadi.
 *
 * Oqimlar: hamma holat asosiy oqimda; mikrofon o'quvchisi va ijro yozuvchisi faqat `@Volatile` bayroqlarni o'qiydi va
 * natijani `main.post` bilan yuboradi (EventSink — faqat asosiy oqimda). Mikrofon ruxsati — `tezkor/voice_note` orqali
 * (Dart avval so'raydi).
 */
class AgentVoicePlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private var appContext: Context? = null
    private var channel: MethodChannel? = null
    private var events: EventChannel? = null
    @Volatile private var sink: EventChannel.EventSink? = null
    private val main = Handler(Looper.getMainLooper())

    /** Joriy seans (faqat asosiy oqim o'zgartiradi). */
    @Volatile private var session: Session? = null
    @Volatile private var muted = false

    /** Tinglovchi yo'q paytda chiqqan xato — keyingi `onListen` da yuboriladi; yangi `start` va `stop` o'chiradi. */
    private var pendingError: String? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        appContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "tezkor/agent_voice").also { it.setMethodCallHandler(this) }
        events = EventChannel(binding.binaryMessenger, "tezkor/agent_voice/mic").also { it.setStreamHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        teardown()
        pendingError = null
        sink = null
        channel?.setMethodCallHandler(null)
        events?.setStreamHandler(null)
        channel = null
        events = null
        appContext = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        if (events == null || pendingError == null) return
        // Seans tinglovchi kelguncha yopilgan — xato `listen` javobidan keyin yuboriladi.
        main.post {
            val code = pendingError
            if (code != null && sink === events) {
                pendingError = null
                events.error(code, null, null)
            }
        }
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> result.success(start())
            "stop" -> {
                pendingError = null
                teardown()
                result.success(null)
            }
            "mute" -> {
                muted = call.arguments as? Boolean ?: false
                result.success(null)
            }
            "play" -> {
                val bytes = call.argument<ByteArray>("bytes")
                val rate = (call.argument<Any>("rate") as? Number)?.toInt() ?: DEFAULT_TTS_RATE
                if (bytes != null && bytes.isNotEmpty()) play(bytes, rate)
                result.success(null)
            }
            "flush" -> {
                flush()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // ── Seans ───────────────────────────────────────────────────────

    /** Bitta seans resurslari va biz o'zgartirgan umumiy holat. `alive` va `player` dan boshqasi — asosiy oqimda. */
    private class Session(val am: AudioManager) {
        @Volatile var alive = true
        var released = false

        var record: AudioRecord? = null
        var aec: AcousticEchoCanceler? = null
        var ns: NoiseSuppressor? = null
        var agc: AutomaticGainControl? = null
        var reader: Thread? = null

        @Volatile var player: Player? = null

        /** Ijro treki ketma-ket ochilmadi yoki o'ldi (muvaffaqiyatli yozuvdan keyin nolga tushadi). */
        var trackFailures = 0

        var focusListener: AudioManager.OnAudioFocusChangeListener? = null
        var focusRequest: AudioFocusRequest? = null
        var deviceCallback: AudioDeviceCallback? = null

        // Biz o'zgartirgan umumiy holat — teardown faqat shularni qaytaradi. Mode oldin doim NORMAL (`start` qoidasi).
        var modeChanged = false
        var savedSpeaker: Boolean? = null
        var scoStarted = false
        var commDeviceSet = false
    }

    private fun start(): String {
        if (session != null) return BUSY
        val ctx = appContext ?: return FAILED
        if (ctx.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            return DENIED
        }
        val am = ctx.getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return FAILED
        // Qo'ng'iroq audiosi band: LiveKit/WebRTC (IN_COMMUNICATION), GSM (IN_CALL), jiringlash va boshqa qo'ng'iroq
        // rejimlari. Hech narsaga tegilmaydi (VoiceNotePlugin.callAudioActive qoidasining kengroq shakli).
        if (am.mode != AudioManager.MODE_NORMAL) return BUSY
        pendingError = null
        muted = false
        val s = Session(am)
        return try {
            begin(s)
        } catch (_: Exception) {
            release(s)
            FAILED
        }
    }

    /** Ketma-ketlik: fokus → mode → ovoz yo'li → yozuv. Xatoda o'zgargan hamma narsa qaytariladi. */
    private fun begin(s: Session): String {
        if (!requestFocus(s)) {
            release(s)
            return BUSY
        }
        // Bayroq oldin: o'rnatish xato bersa ham NORMAL qaytariladi (o'z yozuvimizdan boshqasiga tegmaydi).
        s.modeChanged = true
        s.am.mode = AudioManager.MODE_IN_COMMUNICATION
        route(s)
        val rec = createRecord()
        if (rec == null) {
            release(s)
            return FAILED
        }
        s.record = rec
        attachEffects(s, rec)
        rec.startRecording()
        if (rec.recordingState != AudioRecord.RECORDSTATE_RECORDING) {
            // Mikrofon boshqa egada (yozuv jim qoldi).
            release(s)
            return BUSY
        }
        watchDevices(s)
        s.reader = Thread({ readLoop(s, rec) }, "agent-voice-mic").also { it.start() }
        session = s
        return OK
    }

    /** `stop`, fokus yo'qolishi va xatolar uchun yagona yopish; takror chaqirilsa — hech narsa. */
    private fun teardown() {
        val s = session ?: return
        session = null
        muted = false
        release(s)
    }

    /** Seans resurslari bo'shatiladi va biz o'zgartirgan umumiy holat qaytariladi; takror chaqirilsa — hech narsa. */
    private fun release(s: Session) {
        if (s.released) return
        s.released = true
        s.alive = false
        s.player?.stop()
        s.player = null
        val rec = s.record
        s.record = null
        if (rec != null) {
            // `read` ni darhol bo'shatadi.
            try { rec.stop() } catch (_: Exception) {}
        }
        s.reader?.let {
            it.interrupt()
            try { it.join(READER_JOIN_MS) } catch (_: InterruptedException) {}
        }
        s.reader = null
        s.aec?.let { try { it.release() } catch (_: Exception) {} }
        s.ns?.let { try { it.release() } catch (_: Exception) {} }
        s.agc?.let { try { it.release() } catch (_: Exception) {} }
        s.aec = null
        s.ns = null
        s.agc = null
        if (rec != null) {
            try { rec.release() } catch (_: Exception) {}
        }
        s.deviceCallback?.let { try { s.am.unregisterAudioDeviceCallback(it) } catch (_: Exception) {} }
        s.deviceCallback = null
        restoreRoute(s)
        restoreMode(s)
        abandonFocus(s)
    }

    /** Xato: avval Dart'ga, keyin `stop` kabi yopish. Eskirgan seans uchun — hech narsa. */
    private fun fail(s: Session, code: String) {
        if (session !== s) return
        emitError(code)
        teardown()
    }

    private fun emitError(code: String) {
        val out = sink
        if (out != null) out.error(code, null, null) else pendingError = code
    }

    // ── Mikrofon ────────────────────────────────────────────────────

    @SuppressLint("MissingPermission")
    private fun createRecord(): AudioRecord? {
        val min = AudioRecord.getMinBufferSize(RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
        if (min <= 0) return null
        val rec = try {
            AudioRecord(
                MediaRecorder.AudioSource.VOICE_COMMUNICATION,
                RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                maxOf(min, CHUNK * 2),
            )
        } catch (_: Exception) {
            return null
        }
        if (rec.state != AudioRecord.STATE_INITIALIZED) {
            try { rec.release() } catch (_: Exception) {}
            return null
        }
        return rec
    }

    /** Effektlar seansga yoziladi — yoqib bo'lmasa ham har xatoda bo'shatiladi. */
    private fun attachEffects(s: Session, rec: AudioRecord) {
        if (AcousticEchoCanceler.isAvailable()) {
            val aec = try { AcousticEchoCanceler.create(rec.audioSessionId) } catch (_: Exception) { null }
            s.aec = aec
            try { aec?.enabled = true } catch (_: Exception) {}
        }
        if (NoiseSuppressor.isAvailable()) {
            val ns = try { NoiseSuppressor.create(rec.audioSessionId) } catch (_: Exception) { null }
            s.ns = ns
            try { ns?.enabled = true } catch (_: Exception) {}
        }
        if (AutomaticGainControl.isAvailable()) {
            val agc = try { AutomaticGainControl.create(rec.audioSessionId) } catch (_: Exception) { null }
            s.agc = agc
            try { agc?.enabled = true } catch (_: Exception) {}
        }
    }

    private fun readLoop(s: Session, rec: AudioRecord) {
        try {
            android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_URGENT_AUDIO)
        } catch (_: Exception) {}
        val buf = ByteArray(CHUNK)
        var emptySince = 0L
        while (s.alive) {
            val n = try { rec.read(buf, 0, CHUNK) } catch (_: Exception) { AudioRecord.ERROR }
            if (!s.alive) return
            if (n < 0) {
                // ERROR_INVALID_OPERATION, ERROR_DEAD_OBJECT, ERROR_BAD_VALUE, ERROR — mikrofon o'ldi.
                main.post { fail(s, AUDIO_LOST) }
                return
            }
            if (n == 0) {
                val now = SystemClock.elapsedRealtime()
                if (emptySince == 0L) {
                    emptySince = now
                } else if (now - emptySince >= EMPTY_READ_LIMIT_MS) {
                    main.post { fail(s, AUDIO_LOST) }
                    return
                }
                try { Thread.sleep(EMPTY_READ_SLEEP_MS) } catch (_: InterruptedException) { return }
                continue
            }
            emptySince = 0L
            if (muted) continue
            val chunk = buf.copyOf(n)
            main.post { if (session === s && !muted) sink?.success(chunk) }
        }
    }

    // ── Audio fokus ─────────────────────────────────────────────────

    /** Har seansga yangi tinglovchi — eskirgan fokus xabari keyingi seansni yopmasin. */
    private fun requestFocus(s: Session): Boolean {
        val listener = AudioManager.OnAudioFocusChangeListener { change ->
            if (Looper.myLooper() == Looper.getMainLooper()) {
                onFocusChange(s, change)
            } else {
                main.post { onFocusChange(s, change) }
            }
        }
        s.focusListener = listener
        val result = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(VOICE)
                .setOnAudioFocusChangeListener(listener, main)
                .build()
            s.focusRequest = request
            s.am.requestAudioFocus(request)
        } else {
            requestLegacyFocus(s.am, listener)
        }
        return result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    private fun onFocusChange(s: Session, change: Int) {
        when (change) {
            // Boshqasi oldi — butunlay (musiqa, video) yoki vaqtincha (telefon qo'ng'irog'i, Assistant): yopiladi va
            // o'zimiz o'zgartirgan hamma narsa qaytariladi (aks holda mode/karnay/SCO jarayon o'lguncha qolib ketardi).
            AudioManager.AUDIOFOCUS_LOSS, AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> fail(s, INTERRUPTED)
            // LOSS_TRANSIENT_CAN_DUCK (bildirishnoma) va GAIN — e'tiborsiz.
        }
    }

    private fun abandonFocus(s: Session) {
        val listener = s.focusListener ?: return
        s.focusListener = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = s.focusRequest
            s.focusRequest = null
            if (request != null) {
                try { s.am.abandonAudioFocusRequest(request) } catch (_: Exception) {}
            }
        } else {
            abandonLegacyFocus(s.am, listener)
        }
    }

    @Suppress("DEPRECATION")
    private fun requestLegacyFocus(am: AudioManager, listener: AudioManager.OnAudioFocusChangeListener): Int =
        try {
            am.requestAudioFocus(listener, AudioManager.STREAM_VOICE_CALL, AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
        } catch (_: Exception) {
            AudioManager.AUDIOFOCUS_REQUEST_FAILED
        }

    @Suppress("DEPRECATION")
    private fun abandonLegacyFocus(am: AudioManager, listener: AudioManager.OnAudioFocusChangeListener) {
        try { am.abandonAudioFocus(listener) } catch (_: Exception) {}
    }

    // ── Ovoz yo'li ──────────────────────────────────────────────────

    /**
     * Garnitura yoki quloqchin ulangan bo'lsa — o'sha (maxfiylik: mijoz ismi va summalar baland ovozda o'qilmasin).
     * Aloqa ro'yxatida yo'q USB qurilmada ham karnay majburlanmaydi — tizim standarti. Hech narsa ulanmagan yoki faqat
     * musiqa uchun Bluetooth (A2DP — kolonka, mashina; suhbat ovozi unga bormaydi) — karnay. Qurilma ulansa/uzilsa
     * qayta tanlanadi.
     */
    private fun route(s: Session) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) routeCommunicationDevice(s) else routeLegacy(s)
    }

    private fun routeCommunicationDevice(s: Session) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        val am = s.am
        val devices = try { am.availableCommunicationDevices } catch (_: Exception) { emptyList<AudioDeviceInfo>() }
        val personal = PERSONAL_DEVICES.asList().mapNotNull { type -> devices.firstOrNull { it.type == type } }
        val candidates = when {
            personal.isNotEmpty() -> personal
            privateOutputConnected(am) -> emptyList()
            else -> devices.filter { it.type == AudioDeviceInfo.TYPE_BUILTIN_SPEAKER }
        }
        val current = try { am.communicationDevice } catch (_: Exception) { null }
        for (device in candidates) {
            if (s.commDeviceSet && current?.id == device.id) return
            val set = try { am.setCommunicationDevice(device) } catch (_: Exception) { false }
            if (set) {
                s.commDeviceSet = true
                return
            }
        }
        // Shaxsiy qurilma bor-u, tanlab bo'lmadi: karnay majburlanmaydi — tizim standarti (quloq karnayi) qoladi.
        if (s.commDeviceSet) {
            s.commDeviceSet = false
            try { am.clearCommunicationDevice() } catch (_: Exception) {}
        }
    }

    /**
     * API < 31 (31+ dagi tartib): Bluetooth garnitura → SCO; simli/USB yoki eshitish apparati → karnay o'chiq;
     * hech narsa (yoki faqat A2DP) — karnay.
     */
    private fun routeLegacy(s: Session) {
        val outputs = outputsOf(s.am)
        when {
            outputs.any { it.type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO } -> {
                setSpeaker(s, false)
                // SCO ochilmasa ham karnay yoqilmaydi — simli garnitura yoki quloq karnayi.
                startSco(s)
            }
            outputs.any { it.type in PRIVATE_OUTPUTS } -> {
                stopSco(s)
                setSpeaker(s, false)
            }
            else -> {
                stopSco(s)
                setSpeaker(s, true)
            }
        }
    }

    /** Shaxsiy eshitish qurilmasi ulangan — karnay majburlanmaydi (31+: aloqa ro'yxatida bo'lmasa ham). */
    private fun privateOutputConnected(am: AudioManager): Boolean = outputsOf(am).any { it.type in PRIVATE_OUTPUTS }

    private fun outputsOf(am: AudioManager): Array<AudioDeviceInfo> =
        try {
            am.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
        } catch (_: Exception) {
            emptyArray()
        }

    @Suppress("DEPRECATION")
    private fun setSpeaker(s: Session, on: Boolean) {
        val am = s.am
        try {
            val now = am.isSpeakerphoneOn
            if (now == on) return
            if (s.savedSpeaker == null) s.savedSpeaker = now
            am.isSpeakerphoneOn = on
        } catch (_: Exception) {}
    }

    @Suppress("DEPRECATION")
    private fun startSco(s: Session) {
        if (s.scoStarted) return
        val am = s.am
        try {
            if (!am.isBluetoothScoAvailableOffCall) return
            am.startBluetoothSco()
            s.scoStarted = true
            am.isBluetoothScoOn = true
        } catch (_: SecurityException) {
            // BLUETOOTH ruxsati yo'q — quloq karnayi qoladi.
        } catch (_: Exception) {}
    }

    @Suppress("DEPRECATION")
    private fun stopSco(s: Session) {
        if (!s.scoStarted) return
        s.scoStarted = false
        try { s.am.isBluetoothScoOn = false } catch (_: Exception) {}
        try { s.am.stopBluetoothSco() } catch (_: Exception) {}
    }

    @Suppress("DEPRECATION")
    private fun restoreSpeaker(s: Session) {
        val saved = s.savedSpeaker ?: return
        s.savedSpeaker = null
        try {
            if (s.am.isSpeakerphoneOn != saved) s.am.isSpeakerphoneOn = saved
        } catch (_: Exception) {}
    }

    private fun restoreRoute(s: Session) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            if (s.commDeviceSet) {
                s.commDeviceSet = false
                try { s.am.clearCommunicationDevice() } catch (_: Exception) {}
            }
        } else {
            stopSco(s)
            restoreSpeaker(s)
        }
    }

    /**
     * Biz qo'ygan IN_COMMUNICATION doim olib tashlanadi — joriy rejim qanday ko'rinishidan qat'i nazar. `start` faqat
     * NORMAL da boshlanadi, shuning uchun qaytadigani — NORMAL. AudioService rejimni jarayon bo'yicha saqlaydi:
     * jarayonimizning NORMAL i faqat o'z yozuvimizni o'chiradi, telefon qo'ng'irog'ining IN_CALL/RINGTONE iga tegmaydi.
     * Yozilmasa, qo'ng'iroq tugagach rejim eskirgan IN_COMMUNICATION ga qaytib qolardi (Android 7–11), 12+ da yozuv
     * keyingi seansgacha osilib turardi.
     */
    private fun restoreMode(s: Session) {
        if (!s.modeChanged) return
        s.modeChanged = false
        try { s.am.mode = AudioManager.MODE_NORMAL } catch (_: Exception) {}
    }

    private fun watchDevices(s: Session) {
        val callback = object : AudioDeviceCallback() {
            override fun onAudioDevicesAdded(addedDevices: Array<out AudioDeviceInfo>?) = reroute(s)

            override fun onAudioDevicesRemoved(removedDevices: Array<out AudioDeviceInfo>?) = reroute(s)
        }
        try {
            s.am.registerAudioDeviceCallback(callback, main)
            s.deviceCallback = callback
        } catch (_: Exception) {}
    }

    private fun reroute(s: Session) {
        if (session === s) route(s)
    }

    // ── Ijro ────────────────────────────────────────────────────────

    private fun play(bytes: ByteArray, rate: Int) {
        // Seansdan tashqari (kech kelgan bo'laklar, boshqa egaga o'tgan audio) — ijro yo'q.
        val s = session ?: return
        if (rate < MIN_TTS_RATE || rate > MAX_TTS_RATE) return
        var p = s.player
        if (p != null && p.wrote) s.trackFailures = 0
        if (p == null || p.rate != rate) {
            p?.stop()
            s.player = null
            p = newPlayer(s, rate)
            if (p == null) {
                trackFailed(s)
                return
            }
            s.player = p
        }
        p.offer(bytes)
    }

    /** Barge-in: navbat va o'ynayotgan ovoz darhol tashlanadi; keyingi `play` yangi trek ochadi. */
    private fun flush() {
        val s = session ?: return
        val p = s.player ?: return
        s.player = null
        p.stop()
    }

    /** Yozuvchi `write() < 0` oldi: trek hali joriy bo'lsa — tashlanadi, keyingi `play` qayta quradi. */
    private fun onTrackDead(s: Session, p: Player) {
        if (session !== s || s.player !== p) return
        s.player = null
        if (p.wrote) s.trackFailures = 0
        trackFailed(s)
    }

    /** Trek qayta-qayta ochilmasa yoki o'lsa — ijro tiklanmadi: `audio_lost`. */
    private fun trackFailed(s: Session) {
        s.trackFailures++
        if (s.trackFailures >= TRACK_FAILURE_LIMIT) fail(s, AUDIO_LOST)
    }

    private fun newPlayer(s: Session, rate: Int): Player? {
        val min = AudioTrack.getMinBufferSize(rate, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT)
        if (min <= 0) return null
        val track = try {
            AudioTrack.Builder()
                .setAudioAttributes(VOICE)
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(rate)
                        .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                        .build(),
                )
                .setBufferSizeInBytes(maxOf(min, rate * 2 / 5))
                .setTransferMode(AudioTrack.MODE_STREAM)
                .build()
        } catch (_: Exception) {
            return null
        }
        if (track.state != AudioTrack.STATE_INITIALIZED) {
            try { track.release() } catch (_: Exception) {}
            return null
        }
        try {
            track.play()
        } catch (_: Exception) {
            try { track.release() } catch (_: Exception) {}
            return null
        }
        return Player(s, rate, track).also { it.start() }
    }

    /**
     * Javob ovozi: bitta AudioTrack, o'z navbati va yozuvchi oqimi. Trekni yozuvchi oqimning o'zi bo'shatadi —
     * asosiy oqim kutmaydi va `write` ketayotgan trek bo'shatilmaydi.
     */
    private inner class Player(private val s: Session, val rate: Int, private val track: AudioTrack) {
        private val queue = LinkedBlockingQueue<ByteArray>()
        @Volatile private var alive = true

        /** Kamida bir marta yozildi — trek ishlagan. */
        @Volatile var wrote = false
            private set

        /** Ikki bo'lakka bo'lingan namunaning birinchi bayti (0..255, yo'q — -1); faqat asosiy oqim. */
        private var carry = -1
        private val thread = Thread({ loop() }, "agent-voice-tts")

        fun start() = thread.start()

        /** Faqat asosiy oqimdan. PCM16 juft baytlarda — toq qolgan bayt keyingi bo'lak boshiga o'tadi. */
        fun offer(bytes: ByteArray) {
            val data = if (carry < 0) {
                bytes
            } else {
                ByteArray(bytes.size + 1).also {
                    it[0] = carry.toByte()
                    System.arraycopy(bytes, 0, it, 1, bytes.size)
                }
            }
            val even = data.size and 1.inv()
            carry = if (even == data.size) -1 else data[even].toInt() and 0xFF
            if (even > 0) queue.offer(if (even == data.size) data else data.copyOf(even))
        }

        /** Darhol jim: navbat tashlanadi, trek pauzada (`write` ham to'xtaydi); oqim chiqib trekni bo'shatadi. */
        fun stop() {
            alive = false
            queue.clear()
            try { track.pause() } catch (_: Exception) {}
            thread.interrupt()
        }

        private fun loop() {
            try {
                android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_URGENT_AUDIO)
            } catch (_: Exception) {}
            try {
                while (alive) {
                    val data = try {
                        queue.poll(POLL_MS, TimeUnit.MILLISECONDS)
                    } catch (_: InterruptedException) {
                        null
                    } ?: continue
                    if (!alive) break
                    val n = try { track.write(data, 0, data.size) } catch (_: Exception) { AudioTrack.ERROR }
                    if (n < 0) {
                        if (alive) main.post { onTrackDead(s, this@Player) }
                        break
                    }
                    if (n > 0) wrote = true
                }
            } finally {
                try { track.pause() } catch (_: Exception) {}
                try { track.flush() } catch (_: Exception) {}
                try { track.release() } catch (_: Exception) {}
            }
        }
    }

    private companion object {
        const val RATE = 16000

        /** 100 ms: 16000 × 2 bayt × 0,1. */
        const val CHUNK = 3200

        const val DEFAULT_TTS_RATE = 16000
        const val MIN_TTS_RATE = 8000
        const val MAX_TTS_RATE = 48000

        /** Shuncha vaqt ketma-ket bo'sh o'qish — mikrofon o'lgan (`audio_lost`). */
        const val EMPTY_READ_LIMIT_MS = 1000L
        const val EMPTY_READ_SLEEP_MS = 10L

        /** `stop` asosiy oqimni ko'pi bilan shuncha kutadi (`rec.stop()` o'qishni darhol bo'shatadi). */
        const val READER_JOIN_MS = 50L
        const val POLL_MS = 200L

        /** Ijro treki ketma-ket shuncha marta ochilmasa yoki o'lsa — `audio_lost`. */
        const val TRACK_FAILURE_LIMIT = 3

        const val OK = "ok"
        const val DENIED = "denied"
        const val FAILED = "failed"
        const val BUSY = "busy"
        const val INTERRUPTED = "interrupted"
        const val AUDIO_LOST = "audio_lost"

        val VOICE: AudioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()

        /**
         * API 31+: aloqa qurilmasi sifatida tanlanadigan shaxsiy qurilmalar, ustuvorlik tartibida (keyin — o'rnatilgan
         * karnay). USB qurilma (C-tip adapter) — tizim uni aloqa ro'yxatiga qo'shgan versiyalarda.
         */
        val PERSONAL_DEVICES = intArrayOf(
            AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
            AudioDeviceInfo.TYPE_BLE_HEADSET,
            AudioDeviceInfo.TYPE_HEARING_AID,
            AudioDeviceInfo.TYPE_WIRED_HEADSET,
            AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
            AudioDeviceInfo.TYPE_USB_HEADSET,
            AudioDeviceInfo.TYPE_USB_DEVICE,
        )

        /**
         * Ulangan bo'lsa karnay hech qachon majburlanmaydi (hamma API); simli/USB ga tizimning o'zi yo'naltiradi.
         * Faqat musiqa uchun ulangan Bluetooth (A2DP) bu ro'yxatda yo'q: unga suhbat ovozi bormaydi, ko'pincha bu
         * kolonka yoki mashina — quloq karnayida yordamchi eshitilmay qolardi, shuning uchun karnay.
         */
        val PRIVATE_OUTPUTS = intArrayOf(
            AudioDeviceInfo.TYPE_WIRED_HEADSET,
            AudioDeviceInfo.TYPE_WIRED_HEADPHONES,
            AudioDeviceInfo.TYPE_USB_HEADSET,
            AudioDeviceInfo.TYPE_USB_DEVICE,
            AudioDeviceInfo.TYPE_HEARING_AID,
            AudioDeviceInfo.TYPE_BLE_HEADSET,
        )
    }
}
