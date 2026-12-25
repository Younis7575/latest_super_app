import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_textfield.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/core/utils/style.dart';
import 'package:fuodz/banking/views/components/text/label_text.dart';

class CustomTextField extends StatefulWidget {
  final String? labelText;
  final String? hintText;
  final Function? onChanged;
  final Function? onSubmitted;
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
  final bool needLabel;
  final bool readOnly;
  final bool isRequired;
  final String prefixText;
  final Color disableColor;

  const CustomTextField(
      {Key? key,
      this.labelText,
      this.readOnly = false,
      required this.onChanged,
      this.onSubmitted,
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
      this.needLabel = true,
      this.prefixText = '',
      this.disableColor = MyColor.borderColor,
      this.isRequired = false})
      : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool obscureText = true;

  @override
  Widget build(BuildContext context) {
    return widget.needOutlineBorder
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              widget.needLabel
                  ? LabelText(
                      text: widget.labelText.toString(),
                      required: widget.isRequired,
                    )
                  : const SizedBox(),
              widget.needLabel
                  ? const SizedBox(height: Dimensions.textToTextSpace)
                  : const SizedBox(),
              CustomPaint(
                painter: CustomSuperForm(),
                child: TextFormField(
                  readOnly: widget.readOnly, 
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
                    border: InputBorder.none,
                    errorMaxLines: 2,
                    isDense: false,
                    prefixIcon: widget.prefixText.isEmpty
                        ? null
                        : Text(
                            widget.prefixText,
                            style: interRegularDefault.copyWith(
                                color: AppColor.primaryColor),
                          ),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 0, minHeight: 0),
                    contentPadding: const EdgeInsets.only(
                        top: 5, left: 15, right: 15, bottom: 5),
                    hintText:
                        widget.hintText != null ? widget.hintText!.tr : '',
                    hintStyle: interRegularSmall.copyWith(
                        color: AppColor.shimmerBaseColor),
                    fillColor: MyColor.transparentColor, 
                    suffixIcon: widget.isShowSuffixIcon
                        ? widget.isPassword
                            ? IconButton(
                                icon: Icon(
                                    obscureText
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: MyColor.getGreyText(),
                                    size: 16),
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
                                : Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                        color: MyColor.getPrimaryColor(),
                                        borderRadius: BorderRadius.circular(
                                            Dimensions.defaultRadius)),
                                    child: Text(
                                      widget.prefixText,
                                      style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)
                                    )
                                    )
                        : null,
                  ),
                  onFieldSubmitted: (text) => widget.nextFocus != null
                      ? FocusScope.of(context).requestFocus(widget.nextFocus)
                      : null,
                  onChanged: (text) => widget.onChanged!(text),
                ),
              )
            ],
          )
        :  CustomPaint(
                painter: CustomSuperForm(),
          child: TextFormField(
               
              readOnly: widget.readOnly, 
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
                errorMaxLines: 2,
                prefixIcon: widget.prefixText.isEmpty
                    ? null
                    : Align(
                        alignment: Alignment.center,
                        child: Text(
                          widget.prefixText,
                          style:TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)
                        )),
                contentPadding:
                    const EdgeInsets.only(top: 5, left: 0, right: 0, bottom: 5),
                labelText: widget.labelText?.tr,
                labelStyle:
                    interRegularDefault.copyWith(color: Theme.of(context).textTheme.bodyMedium!.color),
                hintStyle:
                    interRegularSmall.copyWith(color: Theme.of(context).textTheme.bodyMedium!.color),
                fillColor: MyColor.transparentColor,
                filled: true, 
                suffixIcon: widget.isShowSuffixIcon
                    ? widget.isPassword
                        ? IconButton(
                            icon: Icon(
                                obscureText
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color:Theme.of(context).textTheme.bodyMedium!.color,
                                size: 16),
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
                  : widget.onSubmitted != null
                      ? widget.onSubmitted!(text)
                      : null,
              onChanged: (text) => widget.onChanged!(text),
            ),
        );
  }

  void _toggle() {
    setState(() {
      obscureText = !obscureText;
    });
  }
}
