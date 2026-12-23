package com.example.hitster_youtube

import android.content.Intent
import android.media.MediaRouter2
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hitster_youtube/audio_output")
            .setMethodCallHandler { call, result ->
                if (call.method == "show") {
                    showAudioOutputPicker()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    // Die Auswahl der Tonausgabe gibt es erst ab Android 14, davor und falls
    // sie sich nicht öffnen lässt, helfen die Bluetooth-Einstellungen.
    private fun showAudioOutputPicker() {
        val shown = Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE &&
            MediaRouter2.getInstance(this).showSystemOutputSwitcher()
        if (!shown) startActivity(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
    }
}
