import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_super_btn.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';

import '../config/app_colors.dart';

class SearchFilterWidget extends StatelessWidget {
  final VoidCallback onSearchTap;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  const SearchFilterWidget({
    super.key,
    required this.onSearchTap,
    required this.controller,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: CustomPaint(
        painter: CustomSuperForm(),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
              hintText: "Search your expert",
              hintStyle: AppTextStyle.head7TextStyle(context),
              labelStyle:  AppTextStyle.head7TextStyle(context),
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 0.h, horizontal: 0.0),
              border: InputBorder.none,
             
             
              prefixIcon: Icon(Icons.search),
              suffixIcon: Padding(
                padding: const EdgeInsets.fromLTRB(0, 5, 5, 5),
              )),
        ),
      ),
    );
  }
}
