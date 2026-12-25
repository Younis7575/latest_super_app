import 'package:flutter/material.dart';
import 'package:flutter/src/services/text_formatter.dart'; 
import 'package:fuodz/constants/ui_data/custom_super_card.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';

class SuperTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText; 
  final TextInputType keyboardType;
  final bool obscureText;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final Icon? prefixIcon;

  SuperTextFormField({
    required this.controller,
    required this.labelText,
    this.hintText = '',
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.validator,
    this.onSaved,
    this.prefixIcon,   
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint( 
      painter: CustomSuperForm(),
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: labelText,
            labelStyle: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium!.color,
            ),
            hintText: hintText,
            hintStyle: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium!.color,
            ),
            border: InputBorder.none,
            prefixIcon: prefixIcon,
            floatingLabelBehavior: FloatingLabelBehavior.auto,  
          ),
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          onSaved: onSaved,
        ),
      ),
    );
  }
}
