package com.alxndrjhn.anchorplus.textmenu

import android.app.Activity
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import io.flutter.embedding.engine.FlutterEngine

/**
 * Gives a Flutter screen Android's own text menu. The activity passes its content view through
 * [wrap], so Back reaches the menu before the keyboard, and calls [attach] and [detach] with its
 * engine.
 */
class TextMenuHost(private val activity: Activity) {
    private var textMenu: TextMenu? = null
    private val backLayout by lazy { TextMenuBackLayout(activity) }

    fun wrap(view: View): View {
        backLayout.addView(
            view,
            FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT),
        )
        return backLayout
    }

    fun attach(engine: FlutterEngine) {
        detach()
        textMenu = TextMenu(activity, engine.dartExecutor.binaryMessenger).also {
            backLayout.textMenu = it
        }
    }

    fun detach() {
        textMenu?.dispose()
        textMenu = null
        backLayout.textMenu = null
    }
}
