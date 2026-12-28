package app.fourequalstwenty.four_equals_twenty

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val AUDIO_CHANNEL = "app.fourequalstwenty/audio"
        private const val BACKUP_CHANNEL = "app.fourequalstwenty/backup"
        private const val REQ_SAVE_BACKUP = 4201
        private const val REQ_OPEN_BACKUP = 4202
        private const val MAX_BACKUP_BYTES = 512 * 1024 // 512 KB safety cap
    }

    private var soundPool: SoundPool? = null
    private val sfxMap = mutableMapOf<String, Int>()
    private var musicPlayer: MediaPlayer? = null
    private var musicEnabled: Boolean = true
    private var sfxEnabled: Boolean = true
    private var wasPlayingBeforePause: Boolean = false

    private var pendingBackupResult: MethodChannel.Result? = null
    private var pendingBackupBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initSoundPool()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "configure" -> {
                        sfxEnabled = call.argument<Boolean>("sfxEnabled") ?: true
                        val wantMusic = call.argument<Boolean>("musicEnabled") ?: true
                        setMusicEnabled(wantMusic)
                        result.success(null)
                    }
                    "playSfx" -> {
                        val name = call.argument<String>("name") ?: ""
                        if (sfxEnabled) {
                            playSfx(name)
                        }
                        result.success(null)
                    }
                    "setSfxEnabled" -> {
                        sfxEnabled = call.argument<Boolean>("enabled") ?: true
                        result.success(null)
                    }
                    "setMusicEnabled" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: true
                        setMusicEnabled(enabled)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveBackupFile" -> {
                        val fileName = call.argument<String>("fileName") ?: "4-equals-20.420sav"
                        val bytes = call.argument<ByteArray>("bytes")
                        if (bytes == null || bytes.isEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        pendingBackupResult?.success(false)
                        pendingBackupResult = result
                        pendingBackupBytes = bytes
                        try {
                            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "application/octet-stream"
                                putExtra(Intent.EXTRA_TITLE, fileName)
                            }
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, REQ_SAVE_BACKUP)
                        } catch (_: Exception) {
                            pendingBackupResult = null
                            pendingBackupBytes = null
                            result.success(false)
                        }
                    }
                    "shareBackupFile" -> {
                        val rawName = call.argument<String>("fileName") ?: "4-equals-20.420sav"
                        val bytes = call.argument<ByteArray>("bytes")
                        val title = call.argument<String>("title") ?: "4=20 Backup"
                        if (bytes == null || bytes.isEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val safeName = rawName.replace(Regex("[^A-Za-z0-9._-]"), "_")
                            val dir = File(cacheDir, "backups").apply { mkdirs() }
                            dir.listFiles()?.forEach { old -> old.delete() }
                            val outFile = File(dir, safeName)
                            outFile.writeBytes(bytes)
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                outFile
                            )
                            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                                type = "application/octet-stream"
                                putExtra(Intent.EXTRA_STREAM, uri)
                                putExtra(Intent.EXTRA_SUBJECT, title)
                                clipData = ClipData.newRawUri(safeName, uri)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            startActivity(Intent.createChooser(sendIntent, title))
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "openBackupFile" -> {
                        pendingBackupResult?.success(null)
                        pendingBackupResult = result
                        try {
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "*/*"
                            }
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, REQ_OPEN_BACKUP)
                        } catch (_: Exception) {
                            pendingBackupResult = null
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQ_SAVE_BACKUP) {
            val res = pendingBackupResult
            val bytes = pendingBackupBytes
            pendingBackupResult = null
            pendingBackupBytes = null
            if (resultCode == Activity.RESULT_OK && data?.data != null && bytes != null) {
                try {
                    contentResolver.openOutputStream(data.data!!)?.use { out ->
                        out.write(bytes)
                        out.flush()
                    }
                    res?.success(true)
                } catch (_: Exception) {
                    res?.success(false)
                }
            } else {
                res?.success(false)
            }
            return
        }

        if (requestCode == REQ_OPEN_BACKUP) {
            val res = pendingBackupResult
            pendingBackupResult = null
            if (resultCode == Activity.RESULT_OK && data?.data != null) {
                try {
                    val bytes = contentResolver.openInputStream(data.data!!)?.use { input ->
                        val buffer = ByteArrayOutputStream()
                        val chunk = ByteArray(8192)
                        var total = 0
                        while (true) {
                            val read = input.read(chunk)
                            if (read <= 0) break
                            total += read
                            if (total > MAX_BACKUP_BYTES) {
                                return@use null
                            }
                            buffer.write(chunk, 0, read)
                        }
                        buffer.toByteArray()
                    }
                    res?.success(bytes)
                } catch (_: Exception) {
                    res?.success(null)
                }
            } else {
                res?.success(null)
            }
            return
        }

        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun initSoundPool() {
        if (soundPool != null) return
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        val sp = SoundPool.Builder()
            .setMaxStreams(6)
            .setAudioAttributes(attrs)
            .build()

        sfxMap["button"] = sp.load(this, R.raw.sfx_button, 1)
        sfxMap["pickup"] = sp.load(this, R.raw.sfx_pickup, 1)
        sfxMap["drop"] = sp.load(this, R.raw.sfx_drop, 1)
        sfxMap["remove"] = sp.load(this, R.raw.sfx_remove, 1)
        sfxMap["wrong"] = sp.load(this, R.raw.sfx_wrong, 1)
        sfxMap["win"] = sp.load(this, R.raw.sfx_win, 1)
        soundPool = sp
    }

    private fun playSfx(name: String) {
        val sp = soundPool ?: return
        val id = sfxMap[name] ?: return
        val vol = when (name) {
            "button" -> 0.58f
            "pickup" -> 0.62f
            "drop" -> 0.80f
            "remove" -> 0.62f
            "wrong" -> 0.55f
            "win" -> 0.90f
            else -> 0.60f
        }
        sp.play(id, vol, vol, 1, 0, 1.0f)
    }

    private fun ensureMusicPlayer(): MediaPlayer? {
        if (musicPlayer == null) {
            val mp = MediaPlayer.create(this, R.raw.ambient_calm)
            if (mp != null) {
                mp.isLooping = true
                mp.setVolume(0.32f, 0.32f)
                musicPlayer = mp
            }
        }
        return musicPlayer
    }

    private fun setMusicEnabled(enabled: Boolean) {
        musicEnabled = enabled
        if (enabled) {
            val mp = ensureMusicPlayer()
            if (mp != null && !mp.isPlaying) {
                mp.start()
            }
        } else {
            val mp = musicPlayer
            if (mp != null && mp.isPlaying) {
                mp.pause()
            }
        }
    }

    override fun onPause() {
        super.onPause()
        val mp = musicPlayer
        if (mp != null && mp.isPlaying) {
            wasPlayingBeforePause = true
            mp.pause()
        } else {
            wasPlayingBeforePause = false
        }
    }

    override fun onResume() {
        super.onResume()
        if (musicEnabled && wasPlayingBeforePause) {
            musicPlayer?.start()
        }
    }

    override fun onDestroy() {
        musicPlayer?.release()
        musicPlayer = null
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }
}
