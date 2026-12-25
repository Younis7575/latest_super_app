import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class AppBarWidget extends StatelessWidget {
  final TextSpan richTextSpan;
  final IconData leadingIcon; 
  final Widget? profileImage;
  final VoidCallback leadingOnTap;

  const AppBarWidget({
    Key? key,
    required this.richTextSpan,
    required this.leadingIcon,
    this.profileImage,
    required this.leadingOnTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      leading: InkWell(
        onTap: leadingOnTap,
        child: Icon(
          leadingIcon,  
          size: 30,
          color: Colors.white,  
        ),
      ),
      actions: <Widget>[
        Row(
          children: [ 
          ],
        )
      ],
      title: RichText(
        textAlign: TextAlign.center,
        softWrap: true,
        text: TextSpan(
          text: richTextSpan.text,
          children: richTextSpan.children,
          style: (richTextSpan.style ?? const TextStyle())
              .copyWith(color: Colors.white),
        ),
      ),
      backgroundColor: PaintColor.appBarColor,
      elevation: 0,
    );
  }
}
