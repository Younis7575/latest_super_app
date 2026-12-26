import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:velocity_x/velocity_x.dart';

/// One row of the "More" page: icon, title and arrow in a box as wide as the page.
class MenuItem extends StatelessWidget {
  MenuItem({
    this.title,
    this.child,
    this.divider = true,
    this.topDivider = false,
    this.suffix,
    this.onPressed,
    this.icon,
    Key? key,
  }) : super(key: key);

  final String? title;
  final Widget? child;
  final bool divider;
  final bool topDivider;
  final Widget? suffix;
  final Function? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return CustomOutline(
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: MaterialButton(
          onPressed: onPressed != null ? () => onPressed!() : null,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: icon == null
                    ? null
                    : Icon(icon, size: 24, color: Colors.grey.shade400),
              ),
              const SizedBox(width: 16),
              Expanded(child: child ?? "$title".text.lg.white.make()),
              suffix ??
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: Colors.grey.shade400,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
