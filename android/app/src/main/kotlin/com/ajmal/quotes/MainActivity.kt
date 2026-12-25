package com.example.trippass
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread
class MainActivity : FlutterActivity() {
    private val galleryRequest = 4871
    private var pending: MethodChannel.Result? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "trip_uz/gallery")
            .setMethodCallHandler { call, result ->
                if (call.method != "pick" || !Build.MANUFACTURER.equals("samsung", true)) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pending != null) {
                    result.error("busy", null, null)
                    return@setMethodCallHandler
                }
                val intent = Intent(Intent.ACTION_PICK).apply {
                    type = "image/*"
                    setPackage("com.sec.android.gallery3d")
                }
                pending = result
                try {
                    startActivityForResult(intent, galleryRequest)
                } catch (_: ActivityNotFoundException) {
                    pending = null
                    result.notImplemented()
                } catch (_: SecurityException) {
                    pending = null
                    result.error("access_denied", null, null)
                }
            }
    }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != galleryRequest) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        if (uri.scheme != "content") {
            result.error("invalid_image", null, null)
            return
        }
        thread {
            try {
                val bytes = ByteArrayOutputStream()
                val input = contentResolver.openInputStream(uri) ?: throw IOException()
                input.use {
                    val buffer = ByteArray(8192)
                    while (true) {
                        val count = it.read(buffer)
                        if (count < 0) break
                        if (bytes.size() + count > 10 * 1024 * 1024) throw IOException()
                        bytes.write(buffer, 0, count)
                    }
                }
                result.success(bytes.toByteArray())
            } catch (_: SecurityException) {
                result.error("access_denied", null, null)
            } catch (_: Exception) {
                result.error("image_read_failed", null, null)
            }
        }
    }
}
