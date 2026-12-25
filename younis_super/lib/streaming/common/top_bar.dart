import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';

class TopBar extends StatefulWidget {
  final String title;
  final bool isBackBtnVisible;

  const TopBar({
    super.key,
    required this.title,
    this.isBackBtnVisible = false,
  });

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Container(
            height: 60,
            color: PaintColor.appBarColor,
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Visibility(
                    visible: widget.isBackBtnVisible,
                    child: InkWell(
                      onTap: () => Get.back(),
                      child: Icon(
                        Icons.arrow_back,
                        size: 22,
                        color: AppColor.shimmerBaseColor
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    widget.title,
                    style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,fontSize: 22),
                  ),
                ),
              ],
            ),
          ),
        ),
        const DividerCommon(dividerHeight: 6),
      ],
    );
  }
}
