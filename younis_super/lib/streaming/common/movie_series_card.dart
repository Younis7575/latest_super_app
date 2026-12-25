import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
 
import 'package:fuodz/streaming/common/duration_box.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';

class MovieSeriesCard extends StatelessWidget {
  final Content data;
  final bool isCategoryTagVisible;
  final Function(Content) onTap;

  const MovieSeriesCard(
      {super.key,
      required this.data,
      this.isCategoryTagVisible = true,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(data),
      child: AspectRatio(
        aspectRatio: 3.3,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CustomOutline( 
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 150,
                  height: double.infinity,
                  padding: const EdgeInsets.all(0),
                  child: Stack(
                    children: [
                      Image.network(
                        (data.poster ?? '').baseUrl,
                        height: double.infinity,
                        width: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return CustomUI.errorBuilder(
                              context, error, stackTrace, 150, double.infinity);
                        },
                      ),
                      Visibility(
                        visible: data.contentType == 1,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: DurationBox(
                            time: data.duration ?? '',
                            marginHorizontal: 5,
                            marginVertical: 5,
                          ),
                        ),
                      ),
                      Visibility(
                        visible: data.contentType == 2,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: DurationBox(
                            time: 'Series',
                            marginHorizontal: 5,
                            marginVertical: 5,
                            color: ColorRes.bamboo,
                            textColor: ColorRes.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Visibility(
                        visible: isCategoryTagVisible,
                        child: Text(
                          CommonFun.getCategoryList(data.categories ?? []),
                          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      Text(
                        data.title ?? '',
                       style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.description ?? '',
                        style: TextStyle(color:  PaintColor.textColor,fontSize: 8),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
