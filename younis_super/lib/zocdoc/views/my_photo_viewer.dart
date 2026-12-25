import 'dart:io';

import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

class MyPhotoView extends StatelessWidget {
  final bool isFromFile;
  final String imagePath;

  const MyPhotoView(
      {Key? key, this.isFromFile = false, required this.imagePath})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        child: PhotoView(
      imageProvider: NetworkImage(imagePath),
    ));
  }
}

class MyPhotoView2 extends StatelessWidget {
  final bool isFromFile;
  final String imagePath;

  const MyPhotoView2(
      {Key? key, this.isFromFile = false, required this.imagePath})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        child: Image.file(
      File(imagePath),
    ));
  }
}
