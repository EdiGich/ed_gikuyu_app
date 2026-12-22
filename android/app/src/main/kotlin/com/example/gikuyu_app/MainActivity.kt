package com.example.gikuyu_app

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Opens Android's own file chooser so a learning backup can be restored from a file.
 * The chooser grants access to the one file picked, so the app needs no storage permission.
 */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "pick") return@setMethodCallHandler result.notImplemented()
            if (pending != null) return@setMethodCallHandler result.error("busy", "A file is already being chosen", null)
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "*/*"
                putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/plain", "application/octet-stream"))
            }
            pending = result
            try {
                startActivityForResult(intent, PICK_REQUEST)
            } catch (e: Exception) {
                pending = null
                result.error("unavailable", "No file chooser on this device", null)
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK_REQUEST) return
        val result = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) return result.success(null)
        try {
            val bytes = contentResolver.openInputStream(uri)?.use { input ->
                val buffer = java.io.ByteArrayOutputStream()
                val chunk = ByteArray(64 * 1024)
                while (true) {
                    val read = input.read(chunk)
                    if (read < 0) break
                    buffer.write(chunk, 0, read)
                    if (buffer.size() > MAX_BYTES) throw IllegalStateException("too large")
                }
                buffer.toByteArray()
            }
            if (bytes == null) result.error("unreadable", "The file could not be opened", null)
            else result.success(String(bytes, Charsets.UTF_8))
        } catch (e: IllegalStateException) {
            result.error("too_large", "The file is larger than 20 MB", null)
        } catch (e: Exception) {
            result.error("unreadable", "The file could not be read", null)
        }
    }

    companion object {
        private const val CHANNEL = "learn_gikuyu/backup_file"
        private const val PICK_REQUEST = 4207
        private const val MAX_BYTES = 20 * 1024 * 1024
    }
}
