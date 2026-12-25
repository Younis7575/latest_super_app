import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The svg pictures are not bundled with the super app, so a Material icon
/// stands in for each of them.
class SchoolIcon extends StatelessWidget {
  final String path;
  final Color? color;
  final double? size;

  const SchoolIcon(this.path, {Key? key, this.color, this.size})
      : super(key: key);

  static const Map<String, IconData> _icons = {
    "hide_password.svg": Icons.visibility_off_outlined,
    "show_password.svg": Icons.visibility_outlined,
    "back_icon.svg": Icons.arrow_back,
    "rtl_back_icon.svg": Icons.arrow_forward,
    "filter_icon.svg": Icons.tune,
    "file_upload_icon.svg": Icons.upload_file,
    "download_icon.svg": Icons.download,
    "somethingWentWrong.svg": Icons.error_outline,
    "noInternet.svg": Icons.wifi_off,
    "fileNotFound.svg": Icons.inbox_outlined,
    "maintenance.svg": Icons.build_circle_outlined,
    "user_pro_class_icon.svg": Icons.school,
    "medium_icon.svg": Icons.translate,
    "user_pro_shift_icon.svg": Icons.wb_sunny_outlined,
    "user_pro_roll_no_icon.svg": Icons.tag,
    "user_pro_dob_icon.svg": Icons.cake_outlined,
    "user_pro_address_icon.svg": Icons.home_outlined,
    "blood_icon.svg": Icons.bloodtype_outlined,
    "weight_icon.svg": Icons.monitor_weight_outlined,
    "height_icon.svg": Icons.height,
  };

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      path,
      colorFilter:
          color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
      errorBuilder: (_, __, ___) => Icon(
        _icons[path.split("/").last] ?? Icons.image_outlined,
        color: color,
        size: size,
      ),
    );
  }
}
