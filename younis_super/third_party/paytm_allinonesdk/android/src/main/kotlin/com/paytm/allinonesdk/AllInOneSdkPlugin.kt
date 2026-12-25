package com.paytm.allinonesdk

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodChannel

/**
 * Android stand-in. Paytm's library server (artifactory.paytm.in) answers 403, so the real plugin cannot be built,
 * and the super app's Paytm code is switched off. To use Paytm again, remove the override in pubspec.yaml.
 */
class AllInOneSdkPlugin : FlutterPlugin {
    private lateinit var channel: MethodChannel

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "allinonesdk")
        channel.setMethodCallHandler { _, result -> result.error("0", "Paytm is not available in this build", null) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
