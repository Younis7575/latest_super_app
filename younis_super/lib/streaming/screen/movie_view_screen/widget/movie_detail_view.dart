import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/series_view_screen/widget/name_and_description.dart';
import 'package:fuodz/streaming/screen/series_view_screen/widget/save_and_share_btn.dart';


class MovieDetailView extends StatelessWidget {
  final Content data;
  final Function(int) onBookmarkClick;
  final Function(Content) onShareBtnClick;

  const MovieDetailView(
      {super.key,
      required this.data,
      required this.onBookmarkClick,
      required this.onShareBtnClick});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                CommonFun.getCategoryList(data.categories ?? []),
                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
              ),
              SaveAndShareBtn(
                data: data,
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        NameAndDescription(title: data.title, description: data.description),
        const SizedBox(height: 2),
        const SizedBox(height: 8),
      ],
    );
  }
}
