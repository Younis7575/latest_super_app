import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_textfield.dart';

class TextFormFieldWidget extends StatelessWidget {
  final String? hintText, initialText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String> validator;

  // final TextEditingController controller;
  const TextFormFieldWidget({
    super.key,
    required this.hintText,
    this.initialText,
    this.controller,
    this.onChanged,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint( 
      painter: CustomSuperForm(),
      child: TextFormField(
        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        initialValue: initialText,
        controller: controller,
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle:
              TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
          labelStyle:
              TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
          contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          isDense: true,
          border: InputBorder.none,
       
        ),
      ),
    );
  }
}
