import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/custom_color.dart';
import '../../utils/custom_style.dart';
import '../../utils/dimensions.dart';
import '../../utils/strings.dart';

class PasswordInputWidget extends StatefulWidget {
  final String hint, icon;
  final int maxLines;
  final bool isValidator;
  final EdgeInsetsGeometry? paddings;
  final TextEditingController controller;
  const PasswordInputWidget({
    Key? key,
    required this.controller,
    required this.hint,
    this.icon = "",
    this.isValidator = true,
    this.maxLines = 1,
    this.paddings,
  }) : super(key: key);

  @override
  State<PasswordInputWidget> createState() => _PrimaryInputWidgetState();
}

class _PrimaryInputWidgetState extends State<PasswordInputWidget> {
  FocusNode? focusNode;
  bool obscureText = true;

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
        CustomPaint( 
      painter: CustomSuperForm(),
          child: TextFormField(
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
            obscureText: obscureText,
            focusNode: focusNode,
            textAlign: TextAlign.left,
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
            maxLines: widget.maxLines,
            decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
               border: InputBorder.none,
             
                contentPadding: EdgeInsets.symmetric(
                  horizontal: Dimensions.heightSize * 1.7,
                  vertical: Dimensions.widthSize,
                ),
                suffixIcon: GestureDetector(
                  onTap: () {
                    setState(() {
                      obscureText = !obscureText;
                    });
                  },
                  child: Icon(
                    obscureText ? Icons.visibility_off : Icons.visibility,
                    color: focusNode!.hasFocus
                        ? AppColor.primaryColor
                        : CustomColor.borderColor,
                  ),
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
      ],
    );
  }
}
