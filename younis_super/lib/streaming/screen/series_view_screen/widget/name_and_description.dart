import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/streaming/utils/color_res.dart';


class NameAndDescription extends StatefulWidget {
  final String? title;
  final String? description;

  const NameAndDescription({super.key, this.title, this.description});

  @override
  State<NameAndDescription> createState() => _NameAndDescriptionState();
}

class _NameAndDescriptionState extends State<NameAndDescription> {
  bool isShowMore = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title ?? '',
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
              ),
              const SizedBox(height: 5),
              ExpandableText(
                widget.description ?? '',
                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                expandText: 'Show More',
                collapseText: 'Show Less',
                maxLines: 3,
                linkColor: AppColor.primaryColor,
              )
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  void onShowMoreClick() {
    isShowMore = !isShowMore;
    setState(() {});
  }
}
