package com.finlog.finlog_fe

import android.app.ActivityManager.TaskDescription
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    private lateinit var recentsIcon: Bitmap

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val icon = applicationInfo.loadIcon(packageManager)
        recentsIcon = Bitmap.createBitmap(
            icon.intrinsicWidth, icon.intrinsicHeight, Bitmap.Config.ARGB_8888
        )
        icon.setBounds(0, 0, recentsIcon.width, recentsIcon.height)
        icon.draw(Canvas(recentsIcon))
        setTaskDescription(TaskDescription(applicationInfo.loadLabel(packageManager).toString()))
    }

    // Supply the actual image during startup and when Flutter updates the task title.
    @Suppress("DEPRECATION")
    override fun setTaskDescription(description: TaskDescription) {
        if (::recentsIcon.isInitialized && description.label != null) {
            super.setTaskDescription(
                TaskDescription(description.label, recentsIcon, description.primaryColor)
            )
        } else {
            super.setTaskDescription(description)
        }
    }
}
