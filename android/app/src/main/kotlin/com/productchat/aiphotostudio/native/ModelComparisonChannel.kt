package com.productchat.aiphotostudio.native

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * ModelComparisonChannel â€” legacy comparison endpoint.
 *
 * Background-removal comparison was removed because MI-GAN and LaMa are not
 * background-removal engines. BiRefNet is the only balanced/best remover.
 */
class ModelComparisonChannel(@Suppress("UNUSED_PARAMETER") context: Context) :
    MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/comparison"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "compareModels" -> {
                result.error(
                    "COMPARISON_UNSUPPORTED",
                    "Legacy MI-GAN/LaMa background-removal comparison was removed. " +
                        "Use BiRefNet for balanced and best background removal.",
                    null,
                )
            }
            else -> result.notImplemented()
        }
    }
}
