package uz.tezkorhimoya.tezkor_himoya_app.recordings

import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.Executors

/**
 * Uchrashuv yozuvlari — kanal `tezkor/recordings` (Dart: `lib/core/recording/recordings_platform.dart`).
 *
 * - `toM4a {src, dst}` → `Boolean`: 16-bit PCM WAV yozuvni AAC (m4a, 32 kbit/s) ga siqadi — Tezkor Himoyaga
 *   yuklashdan oldin (2026-12-03 MD §3.1: ≤ 100 MB). Fon oqimida; o'tmasa — false, ilova WAV yuboradi.
 *
 * Yozuvlar papkasi `no_backup` da bo'lgani uchun `excludeFromBackup` bu yerda yo'q (Dart chaqirmaydi).
 * Yo'llar log qilinmaydi.
 */
class RecordingsPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
  private var channel: MethodChannel? = null
  private val worker = Executors.newSingleThreadExecutor()
  private val main = Handler(Looper.getMainLooper())

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(binding.binaryMessenger, "tezkor/recordings").also { it.setMethodCallHandler(this) }
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel?.setMethodCallHandler(null)
    channel = null
    // Ishlayotgani tugaydi, yangisi qabul qilinmaydi — dvigatel qayta yaratilganda oqim osilib qolmaydi.
    worker.shutdown()
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "toM4a" -> {
        val src = call.argument<String>("src").orEmpty()
        val dst = call.argument<String>("dst").orEmpty()
        if (src.isEmpty() || dst.isEmpty()) {
          result.success(false)
          return
        }
        worker.execute {
          val ok = try {
            toM4a(File(src), File(dst))
          } catch (_: Throwable) {
            File(dst).delete()
            false
          }
          main.post { result.success(ok) }
        }
      }
      else -> result.notImplemented()
    }
  }

  private class Wav(val sampleRate: Int, val channels: Int, val dataOffset: Long, val dataSize: Long)

  /** WAV sarlavhasi: faqat PCM 16-bit; `data` bo'lagining joyi va hajmi. */
  private fun readWav(f: RandomAccessFile): Wav? {
    val head = ByteArray(12)
    f.seek(0)
    if (f.read(head) != 12) return null
    if (String(head, 0, 4) != "RIFF" || String(head, 8, 4) != "WAVE") return null
    var pos = 12L
    var rate = 0
    var channels = 0
    var bits = 0
    var format = 0
    val chunk = ByteArray(8)
    while (pos + 8 <= f.length()) {
      f.seek(pos)
      if (f.read(chunk) != 8) return null
      val id = String(chunk, 0, 4)
      val size = ByteBuffer.wrap(chunk, 4, 4).order(ByteOrder.LITTLE_ENDIAN).int.toLong() and 0xffffffffL
      if (id == "fmt ") {
        val fmt = ByteArray(16)
        if (f.read(fmt) != 16) return null
        val b = ByteBuffer.wrap(fmt).order(ByteOrder.LITTLE_ENDIAN)
        format = b.short.toInt()
        channels = b.short.toInt()
        rate = b.int
        b.int
        b.short
        bits = b.short.toInt()
      } else if (id == "data") {
        if (format != 1 || bits != 16 || rate <= 0 || channels <= 0) return null
        val size2 = minOf(size, f.length() - pos - 8)
        return Wav(rate, channels, pos + 8, size2)
      }
      pos += 8 + size + (size and 1)
    }
    return null
  }

  private fun toM4a(src: File, dst: File): Boolean {
    dst.delete()
    RandomAccessFile(src, "r").use { input ->
      val wav = readWav(input) ?: return false
      val format = MediaFormat.createAudioFormat(MediaFormat.MIMETYPE_AUDIO_AAC, wav.sampleRate, wav.channels).apply {
        setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
        setInteger(MediaFormat.KEY_BIT_RATE, 32000)
        setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 16384)
      }
      val codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC)
      var muxer: MediaMuxer? = null
      var muxerStarted = false
      var muxStopped = false
      try {
        codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        codec.start()
        val mux = MediaMuxer(dst.path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4).also { muxer = it }
        val bytesPerSecond = wav.sampleRate.toLong() * wav.channels * 2
        val frame = wav.channels * 2
        val buf = ByteArray(16384)
        val info = MediaCodec.BufferInfo()
        var track = -1
        var read = 0L
        var inputDone = false
        var outputDone = false
        input.seek(wav.dataOffset)
        while (!outputDone) {
          if (!inputDone) {
            val i = codec.dequeueInputBuffer(10_000)
            if (i >= 0) {
              val ib = codec.getInputBuffer(i) ?: return false
              ib.clear()
              val want = minOf(buf.size.toLong(), ib.remaining().toLong(), wav.dataSize - read).toInt()
              val n = if (want <= 0) -1 else input.read(buf, 0, want - want % frame)
              val pts = read * 1_000_000L / bytesPerSecond
              if (n <= 0) {
                codec.queueInputBuffer(i, 0, 0, pts, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                inputDone = true
              } else {
                ib.put(buf, 0, n)
                codec.queueInputBuffer(i, 0, n, pts, 0)
                read += n
              }
            }
          }
          val o = codec.dequeueOutputBuffer(info, 10_000)
          if (o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
            if (muxerStarted) return false
            track = mux.addTrack(codec.outputFormat)
            mux.start()
            muxerStarted = true
          } else if (o >= 0) {
            val ob = codec.getOutputBuffer(o)
            if (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0) info.size = 0
            if (ob != null && info.size > 0 && muxerStarted) {
              ob.position(info.offset)
              ob.limit(info.offset + info.size)
              mux.writeSampleData(track, ob, info)
            }
            codec.releaseOutputBuffer(o, false)
            if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) outputDone = true
          }
        }
        // Muxer shu yerda yopiladi: xato bo'lsa — false (fayl o'chiriladi), `finally` dan oldin "true" qaytmaydi.
        if (muxerStarted) {
          mux.stop()
          muxStopped = true
        }
        return muxerStarted
      } finally {
        try {
          codec.stop()
        } catch (_: Throwable) {
        }
        codec.release()
        try {
          if (muxerStarted && !muxStopped) muxer?.stop()
        } catch (_: Throwable) {
          muxerStarted = false
        }
        muxer?.release()
        if (!muxerStarted) dst.delete()
      }
    }
  }
}
