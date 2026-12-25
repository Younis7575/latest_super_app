import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';

class BikeCustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final bool isObscure;
  final TextInputType keyboardType;
  final String? hintText;

  BikeCustomTextFormField({
    required this.controller,
    required this.labelText,
    this.isObscure = false,
    this.keyboardType = TextInputType.text,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: CustomSuperForm(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labelText,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: isObscure,
            keyboardType: keyboardType,
            // decoration: InputDecoration(
            //   border: OutlineInputBorder(),
            //   hintText: hintText,
            // ),
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}
