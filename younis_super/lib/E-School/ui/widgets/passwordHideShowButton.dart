import 'package:fuodz/E-School/ui/widgets/schoolIcon.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';

class PasswordHideShowButton extends StatelessWidget {
  final bool hidePassword;
  final Function onTap;
  final double? allSidePadding;
  const PasswordHideShowButton({
    Key? key,
    required this.hidePassword,
    required this.onTap,
    this.allSidePadding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(allSidePadding ?? 12.0),
      child: GestureDetector(
        onTap: () {
          onTap();
        },
        child: SchoolIcon(
          UiUtils.getImagePath(
            hidePassword ? "hide_password.svg" : "show_password.svg",
          ),
          color: UiUtils.getColorScheme(context).secondary,
        ),
      ),
    );
  }
}
