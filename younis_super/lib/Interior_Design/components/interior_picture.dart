import 'package:flutter/material.dart';

/// A picture from the internet, or one of the app's own when the address starts with "assets/".
/// When a website has taken its picture away, a small sofa is shown and not an error.
class InteriorPicture extends StatelessWidget {
  const InteriorPicture(this.url, {this.width, this.height, this.fit, Key? key}) : super(key: key);

  final String url;
  final double? width, height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    Widget missing(BuildContext context, Object error, StackTrace? stack) => Container(
          width: width,
          height: height ?? 100,
          color: const Color(0xFF33333A),
          alignment: Alignment.center,
          child: const Icon(Icons.weekend, color: Colors.white54, size: 32),
        );
    return url.startsWith('assets/')
        ? Image.asset(url, width: width, height: height, fit: fit, errorBuilder: missing)
        : Image.network(url, width: width, height: height, fit: fit, errorBuilder: missing);
  }
}
