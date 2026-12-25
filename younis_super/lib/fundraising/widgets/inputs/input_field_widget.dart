import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/custom_color.dart';
import '../../utils/custom_style.dart';
import '../../utils/dimensions.dart';
import '../../utils/strings.dart';

class InputFieldWidget extends StatefulWidget {
  final String hint, icon;
  final String? labelText;
  final int maxLines;
  final bool isValidator;
  final TextInputType? keyboardTypeC;
  final bool readOnly;

  final EdgeInsetsGeometry? paddings;
  final TextEditingController controller;

  const InputFieldWidget({
    Key? key,
    required this.controller,
    required this.hint,
    this.icon = "",
    this.isValidator = true,
    this.maxLines = 1,
    this.paddings,
    this.labelText,
    this.keyboardTypeC,
    this.readOnly = false,
  }) : super(key: key);

  @override
  State<InputFieldWidget> createState() => _PrimaryInputWidgetState();
}

class _PrimaryInputWidgetState extends State<InputFieldWidget> {
  FocusNode? focusNode;

  @override
  void initState() {
    super.initState();
    focusNode = FocusNode();
  }

  @override
  void dispose() {
    focusNode!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CustomPaint( 
      painter: CustomSuperForm(),
            child: TextFormField(
              
              readOnly: widget.readOnly,
              validator: widget.isValidator == false
                  ? null
                  : (String? value) {
                      if (value!.isEmpty) {
                        return Strings.pleaseFillOutTheField;
                      } else {
                        return null;
                      }
                    },
              textInputAction: TextInputAction.next,
              controller: widget.controller,
              onTap: () {
                setState(() {
                  focusNode!.requestFocus();
                });
              },
              onFieldSubmitted: (value) {
                setState(() {
                  focusNode!.unfocus();
                });
              },
              focusNode: focusNode,
              textAlign: TextAlign.left,
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
             
              keyboardType: widget.keyboardTypeC,
              decoration: InputDecoration(
                 border: InputBorder.none,
                  labelText: widget.labelText,
                  labelStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                  hintText: widget.hint,
                  hintStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                  
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: Dimensions.heightSize * 1.7,
                    vertical: Dimensions.widthSize,
                  ),
                  prefixIcon: widget.icon == ''
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: widget.paddings ?? EdgeInsets.zero,
                              child: SvgPicture.asset(
                                widget.icon,
                                color: focusNode!.hasFocus
                                    ? AppColor.primaryColor
                                    : Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.8),
                              ),
                            ),
                          ],
                        )),
            ),
          ),
        ),
      ],
    );
  }
}
