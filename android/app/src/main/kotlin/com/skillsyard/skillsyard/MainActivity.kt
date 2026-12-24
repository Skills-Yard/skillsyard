package com.skillsyard.skillsyard

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        requestHighestRefreshRate()
    }

    /**
     * Many phones run apps at 60 Hz unless they ask for more. Picks the fastest
     * mode at the current resolution; the system may still lower it, for
     * example in battery saver.
     */
    @Suppress("DEPRECATION") // Activity.display needs API 30.
    private fun requestHighestRefreshRate() {
        val display = windowManager.defaultDisplay
        val now = display.mode
        val best = display.supportedModes
            .filter { it.physicalWidth == now.physicalWidth && it.physicalHeight == now.physicalHeight }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes = window.attributes.apply { preferredDisplayModeId = best.modeId }
    }
}
