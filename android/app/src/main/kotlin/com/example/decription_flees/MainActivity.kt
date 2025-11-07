package com.aaco.encryption_flees

import io.flutter.embedding.android.FlutterFragmentActivity
import android.media.MediaScannerConnection
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel


class MainActivity : FlutterFragmentActivity(){
    private val CHANNEL = "media-scanner"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            if (call.method == "scanFile") {
                val path = call.argument<String>("path")
                val mime = call.argument<String>("mime")
                if (path != null) {
                    MediaScannerConnection.scanFile(this, arrayOf(path), arrayOf(mime), null)
                    result.success(true)
                } else {
                    result.error("INVALID_PATH", "Path is null", null)
                }
            }
        }
    }
}
