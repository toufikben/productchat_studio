package com.productchat.aiphotostudio

import android.content.Intent
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.productchat.aiphotostudio.native.SeikaChannel
import com.productchat.aiphotostudio.native.ModelComparisonChannel
import com.productchat.aiphotostudio.native.MODNetChannel
import com.productchat.aiphotostudio.native.U2NetChannel
import com.productchat.aiphotostudio.native.NafnetChannel
import com.productchat.aiphotostudio.native.MagicTouchChannel
import com.productchat.aiphotostudio.native.MIGanChannel
import com.productchat.aiphotostudio.native.BiRefNetChannel
import com.productchat.aiphotostudio.native.LitertChannel
import com.productchat.aiphotostudio.native.QuickActionsChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SHORTCUT_CHANNEL = "com.productchat/shortcut_intent"
        private const val TAG = "ProductChatMain"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Native AI bridges are optional. A constructor/linker/runtime error
        // in one bridge must not prevent Flutter from reaching its first UI.
        registerSafely("seika") {
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SeikaChannel.CHANNEL)
                .setMethodCallHandler(SeikaChannel(this))
        }
        registerSafely("migan") { register(flutterEngine, MIGanChannel.CHANNEL, MIGanChannel(this)) }
        registerSafely("birefnet") { register(flutterEngine, BiRefNetChannel.CHANNEL, BiRefNetChannel(this)) }
        registerSafely("modnet") { register(flutterEngine, MODNetChannel.CHANNEL, MODNetChannel(this)) }
        registerSafely("u2net") { register(flutterEngine, U2NetChannel.CHANNEL, U2NetChannel(this)) }
        registerSafely("nafnet") { register(flutterEngine, NafnetChannel.CHANNEL, NafnetChannel(this)) }
        // One bridge for every `.tflite` artifact. Registered once here rather
        // than per model, matching the design of the channel itself.
        registerSafely("magictouch") {
            register(flutterEngine, MagicTouchChannel.CHANNEL, MagicTouchChannel())
        }
        registerSafely("litert") { register(flutterEngine, LitertChannel.CHANNEL, LitertChannel()) }
        registerSafely("comparison") { register(flutterEngine, ModelComparisonChannel.CHANNEL, ModelComparisonChannel(this)) }
        // MobileSAM was registered but had zero Dart callers; the point-prompted
        // cut-out it was meant to serve is owned by the interactive segmenter
        // instead. Registering a dead bridge adds APK weight and attack surface.
        registerSafely("quick-actions") { register(flutterEngine, QuickActionsChannel.CHANNEL, QuickActionsChannel(applicationContext)) }
        registerSafely("shortcut-intent") { handleShortcutIntent(intent, flutterEngine) }
    }

    private fun register(
        engine: FlutterEngine,
        channel: String,
        handler: MethodChannel.MethodCallHandler,
    ) {
        MethodChannel(engine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler(handler)
    }

    private inline fun registerSafely(name: String, action: () -> Unit) {
        try {
            action()
        } catch (t: Throwable) {
            Log.e(TAG, "Optional native bridge failed: $name", t)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        flutterEngine?.let { handleShortcutIntent(intent, it) }
    }

    private fun handleShortcutIntent(intent: Intent?, engine: FlutterEngine) {
        val type = intent?.getStringExtra("shortcut_type") ?: return
        try {
            MethodChannel(engine.dartExecutor.binaryMessenger, SHORTCUT_CHANNEL)
                .invokeMethod("onShortcut", type)
        } catch (t: Throwable) {
            Log.e(TAG, "Shortcut intent delivery failed", t)
        }
    }
}
