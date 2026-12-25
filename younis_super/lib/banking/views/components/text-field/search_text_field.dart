import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/core/utils/style.dart';

class SearchTextField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final Function? onChanged;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final FormFieldValidator? validator;
  final TextInputType? textInputType;
  final bool isEnable;
  final bool isPassword;
  final bool isShowSuffixIcon;
  final bool isIcon;
  final VoidCallback? onSuffixTap;
  final bool isSearch;
  final bool isCountryPicker;
  final TextInputAction inputAction;
  final bool needOutlineBorder;
  final bool readOnly;

  const SearchTextField({
    Key? key,
    this.labelText,
    this.readOnly = false,
    required this.onChanged,
    this.hintText,
    this.controller,
    this.focusNode,
    this.nextFocus,
    this.validator,
    this.textInputType,
    this.isEnable = true,
    this.isPassword = false,
    this.isShowSuffixIcon = false,
    this.isIcon = false,
    this.onSuffixTap,
    this.isSearch = false,
    this.isCountryPicker = false,
    this.inputAction = TextInputAction.next,
    this.needOutlineBorder = false,
  }) : super(key: key);

  @override
  State<SearchTextField> createState() => _SearchTextFieldState();
}

class _SearchTextFieldState extends State<SearchTextField> {
  bool obscureText = true;

  @override
  Widget build(BuildContext context) {
    return widget.needOutlineBorder
        ? CustomPaint( 
      painter: CustomSuperForm(),
          child: TextFormField(
              readOnly: widget.readOnly,
              style: interRegularDefault.copyWith(color: MyColor.colorBlack),
              textAlign: TextAlign.left,
              cursorColor: Theme.of(context).textTheme.bodyMedium!.color,
              controller: widget.controller,
              autofocus: false,
              textInputAction: widget.inputAction,
              enabled: widget.isEnable,
              focusNode: widget.focusNode,
              validator: widget.validator,
              keyboardType: widget.textInputType,
              obscureText: widget.isPassword ? obscureText : false,
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.only(top: 5, left: 15, right: 15, bottom: 5),
                hintText: widget.hintText != null ? widget.hintText?.tr : '',
                hintStyle:TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
,                
                filled: true,
                border: InputBorder.none,
                suffixIcon: widget.isShowSuffixIcon
                    ? widget.isPassword
                        ? IconButton(
                            icon: Icon(
                                obscureText
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Theme.of(context).textTheme.bodyMedium!.color,
                                size: 20),
                            onPressed: _toggle)
                        : widget.isIcon
                            ? IconButton(
                                onPressed: widget.onSuffixTap,
                                icon: Icon(
                                  widget.isSearch
                                      ? Icons.search_outlined
                                      : widget.isCountryPicker
                                          ? Icons.arrow_drop_down_outlined
                                          : Icons.camera_alt_outlined,
                                  size: 25,
                                  color: AppColor.primaryColor,
                                ),
                              )
                            : null
                    : null,
              ),
              onFieldSubmitted: (text) => widget.nextFocus != null
                  ? FocusScope.of(context).requestFocus(widget.nextFocus)
                  : null,
              onChanged: (text) => widget.onChanged!(text),
            ),
        )
        : TextFormField(
            readOnly: widget.readOnly,
            style: interRegularDefault.copyWith(color: MyColor.colorBlack),
            textAlign: TextAlign.left,
            cursorColor: MyColor.hintTextColor,
            controller: widget.controller,
            autofocus: false,
            textInputAction: widget.inputAction,
            enabled: widget.isEnable,
            focusNode: widget.focusNode,
            validator: widget.validator,
            keyboardType: widget.textInputType,
            obscureText: widget.isPassword ? obscureText : false,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.only(top: 5, left: 0, right: 0, bottom: 5),
              labelText: widget.labelText,
              labelStyle:
                  interRegularDefault.copyWith(color: MyColor.labelTextColor),
              fillColor: MyColor.transparentColor,
              filled: true,
              border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: MyColor.borderColor)),
              focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: MyColor.primaryColor)),
              enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: MyColor.borderColor)),
              suffixIcon: widget.isShowSuffixIcon
                  ? widget.isPassword
                      ? IconButton(
                          icon: Icon(
                              obscureText
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: MyColor.hintTextColor,
                              size: 20),
                          onPressed: _toggle)
                      : widget.isIcon
                          ? IconButton(
                              onPressed: widget.onSuffixTap,
                              icon: Icon(
                                widget.isSearch
                                    ? Icons.search_outlined
                                    : widget.isCountryPicker
                                        ? Icons.arrow_drop_down_outlined
                                        : Icons.camera_alt_outlined,
                                size: 25,
                                color: MyColor.primaryColor,
                              ),
                            )
                          : null
                  : null,
            ),
            onFieldSubmitted: (text) => widget.nextFocus != null
                ? FocusScope.of(context).requestFocus(widget.nextFocus)
                : null,
            onChanged: (text) => widget.onChanged!(text),
          );
  }

  void _toggle() {
    setState(() {
      obscureText = !obscureText;
    });
  }
}
