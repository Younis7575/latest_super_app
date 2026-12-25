import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';

class Planet {
  final String name;
  final String svgAsset;
  final String description;
  final Color backgroundColor;

  Planet({
    required this.name,
    required this.svgAsset,
    required this.description,
    required this.backgroundColor,
  });
}
