import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';

class Module {
  final String name;
  final String description;
  final String thumbnailPath;
  final MaterialPageRoute route;
  Color backgroundColor;

  Module({
    required this.name,
    required this.description,
    required this.thumbnailPath,
    required this.route,
    required this.backgroundColor,
  });
}
