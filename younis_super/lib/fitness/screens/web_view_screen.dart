import 'package:fuodz/constants/ui_data/super_look.dart';
import 'dart:io';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';

import 'dart:io';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';

import 'dart:io';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';

class WebViewScreen extends StatelessWidget {
  static String tag = '/WebViewScreen';
  final String? mInitialUrl;
  final bool isAdsLoad;

  WebViewScreen({this.mInitialUrl, this.isAdsLoad = false});

  @override
  Widget build(BuildContext context) {
    final WebViewController controller = Get.put(WebViewController(mInitialUrl));
    return Scaffold(
      appBar: AppBar(
        title: Text('WebView'),
        backgroundColor: SuperLook.raised,
        leading: IconButton(
          icon: Icon(Feather.chevron_left, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() => controller.isLoading.value
          ? _loadingIndicator(context)
          : _webView(controller)),
    );
  }

  Widget _loadingIndicator(BuildContext context) {
    return Container( color: Colors.white, child: Loader().center());
  }

  Widget _webView(WebViewController controller) {
    return Stack(
      children: [
        InAppWebView(
          key: controller.webViewKey,
          initialUrlRequest: URLRequest(url: WebUri(controller.mInitialUrl ?? 'https://www.google.com')),
          // initialUrlRequest: URLRequest(url: WebUri(controller.mInitialUrl ?? 'https://www.google.com')),
          initialOptions: controller.options,
          onWebViewCreated: (InAppWebViewController webViewController) {
            controller.webViewController = webViewController; // Assigning webViewController directly
          },
          onLoadStart: (controller, url) {
            // controller.isLoading.value = true;
          },
          shouldOverrideUrlLoading: (controller, navigationAction) async {
            var uri = navigationAction.request.url;
            var url = navigationAction.request.url.toString();

            if (Platform.isAndroid && url.contains("intent")) {
              if (url.contains("maps")) {
                var mNewURL = url.replaceAll("intent://", "https://");
                if (await canLaunchUrlString(mNewURL)) {
                  await launchUrlString(mNewURL);
                  return NavigationActionPolicy.CANCEL;
                }
              } else {
                return NavigationActionPolicy.CANCEL;
              }
            } else if (_shouldLaunchUrl(url)) {
              try {
                await launchUrlString(url);
                return NavigationActionPolicy.CANCEL;
              } catch (e) {
                await launchUrlString(url);
                return NavigationActionPolicy.CANCEL;
              }
            }
            return NavigationActionPolicy.ALLOW;
          },
          onLoadStop: (controller, url) async {
            // controller.isLoading.value = false;
          },
          onLoadError: (controller, url, code, message) {
            // controller.isLoading.value = false;
          },
        ),
      ],
    );
  }

  bool _shouldLaunchUrl(String url) {
    return url.contains("linkedin.com") ||
        url.contains("market://") ||
        url.contains("whatsapp://") ||
        url.contains("truecaller://") ||
        url.contains("pinterest.com") ||
        url.contains("snapchat.com") ||
        url.contains("instagram.com") ||
        url.contains("play.google.com") ||
        url.contains("mailto:") ||
        url.contains("tel:") ||
        url.contains("share=telegram") ||
        url.contains("messenger.com");
  }
}

class WebViewController extends GetxController {
  final String? mInitialUrl;
  final GlobalKey webViewKey = GlobalKey();
  InAppWebViewController? webViewController; // Changed to a variable instead of a setter
  var isLoading = true.obs;

  InAppWebViewGroupOptions options = InAppWebViewGroupOptions(
    crossPlatform: InAppWebViewOptions(
      useShouldOverrideUrlLoading: true,
      mediaPlaybackRequiresUserGesture: false,
      allowFileAccessFromFileURLs: true,
      useOnDownloadStart: true,
      javaScriptEnabled: true,
      allowUniversalAccessFromFileURLs: true,
      userAgent: "Mozilla/5.0 (Linux; Android 4.2.2; GT-I9505 Build/JDQ39) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/31.0.1650.59 Mobile Safari/537.36",
      javaScriptCanOpenWindowsAutomatically: true,
    ),
    android: AndroidInAppWebViewOptions(
      useHybridComposition: true,
    ),
    ios: IOSInAppWebViewOptions(
      allowsInlineMediaPlayback: true,
    ),
  );

  WebViewController(this.mInitialUrl);
}



