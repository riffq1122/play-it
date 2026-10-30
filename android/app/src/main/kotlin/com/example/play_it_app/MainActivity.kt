package com.example.play_it_app

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setHighRefreshRate()
    }

    override fun onResume() {
        super.onResume()
        setHighRefreshRate()
    }

    private fun setHighRefreshRate() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val display = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    display
                } else {
                    @Suppress("DEPRECATION")
                    windowManager.defaultDisplay
                }

                val modes = display?.supportedModes ?: return
                var maxRate = 0f
                var bestModeId = 0
                for (mode in modes) {
                    if (mode.refreshRate > maxRate) {
                        maxRate = mode.refreshRate
                        bestModeId = mode.modeId
                    }
                }
                if (bestModeId != 0) {
                    val params = window.attributes
                    params.preferredDisplayModeId = bestModeId
                    window.attributes = params
                }
            } catch (_: Exception) {
                // Fallback gracefully on devices without display mode switching
            }
        }
    }
}
