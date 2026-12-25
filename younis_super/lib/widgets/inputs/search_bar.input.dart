import 'package:flutter/material.dart';
import 'package:fuodz/client/models/search.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_textfield.dart';
import 'package:fuodz/services/navigation.service.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class SearchBarInput extends StatelessWidget {
  const SearchBarInput({
    this.hintText,
    this.onTap,
    this.onFilterPressed,
    this.onSubmitted,
    this.readOnly = true,
    this.showFilter = false,
    this.search,
    this.searchTEC,
    Key? key,
  }) : super(key: key);

  final String? hintText;
  final Function? onTap;
  final Function? onFilterPressed;
  final Function(String)? onSubmitted;
  final bool readOnly;
  final Search? search;
  final bool? showFilter;
  final TextEditingController? searchTEC;
  @override
  Widget build(BuildContext context) {
    return HStack(
      [
        // //
        // TextFormField(
        //   readOnly: readOnly,
        //   onTap: () {
        //     if (search != null) {
        //       //pages
        //       final page = NavigationService().searchPageWidget(search!);
        //       context.nextPage(page);
        //     } else if (onTap != null) {
        //       onTap!();
        //     }
        //   },
        //   controller: searchTEC,
        //   onFieldSubmitted: onSubmitted,
        //   decoration: InputDecoration(
        //     hintText: hintText ?? "Search".tr(),
        //     hintStyle: TextStyle(
        //       fontSize: 15,
        //       fontWeight: FontWeight.w100,
        //       color: Theme.of(context).textTheme.bodyMedium!.color
        //     ),
        //     border: InputBorder.none,
        //     prefixIcon: Icon(
        //       Icons.search,
        //       size: 20,
        //       color: AppColor.primaryColor,
        //     ),
        //     contentPadding: EdgeInsets.symmetric(vertical: 15),
        //     // filled: true,
        //   ),
        // ),
        // Visibility(
        //   visible: showFilter ?? true,
        //   child: HStack(
        //     [
        //       UiSpacer.horizontalSpace(),
        //       //filter icon
        //       IconButton(
        //         onPressed: null,
        //         icon: Icon(
        //           Icons.swap_horiz_outlined,
        //           size: 20,
        //           color: AppColor.primaryColor,
        //         ),
        //       )
        //           .onInkTap(
        //             onFilterPressed != null ? () => onFilterPressed!() : () {},
        //           )
        //           .box
        //           .make(),
        //     ],
        //   ),
        // ),
      ],
    );
  }
}
