import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';

class Occupation {
  final String name;
  final String description;
  final String svgAsset;
  final Color backgroundColor;

  Occupation({
    required this.name,
    required this.description,
    required this.svgAsset,
    required this.backgroundColor,
  });
}
