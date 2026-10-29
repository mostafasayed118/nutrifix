package com.nutrifix.app

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Health data is on screen: keep it out of task-switcher snapshots and
        // out of screen recordings/mirroring.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
