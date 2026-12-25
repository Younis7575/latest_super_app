import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/constants/app_text_styles.dart';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
 
import 'package:fuodz/streaming/common/duration_box.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class HomeTopPick extends StatelessWidget {
  final List<Content> topPickup;
  final Function(Content) onCardClick;

  const HomeTopPick(
      {super.key, required this.topPickup, required this.onCardClick});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'Top Pickup for you',
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(topPickup.length, (index) {
              Content data = topPickup[index];
              return InkWell(
                onTap: () {
                  onCardClick(topPickup[index]);
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CutCard(
                    painter: RectangleCard(),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Image.network(
                            (data.poster ?? '').baseUrl,
                            width: 300,
                            height: 200,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return CustomUI.errorBuilder(
                                  context, error, stackTrace, 300, 200);
                            },
                          ),
                          Align(
                            alignment: Alignment.topLeft,
                            child: DurationBox(
                              time: (topPickup[index].contentType ?? -1).getContent,
                              marginVertical: 10,
                              marginHorizontal: 10,
                              color: ColorRes.bamboo,
                              textColor: ColorRes.whiteSmoke,
                            ),
                          ),
                          Visibility(
                            visible: topPickup[index].contentType == 1,
                            child: Align(
                              alignment: Alignment.topRight,
                              child: DurationBox(
                                time: topPickup[index].duration ?? '',
                                marginVertical: 10,
                                marginHorizontal: 10,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 120,
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: [
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: 300,
                                    height: 150,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [Colors.transparent, Colors.black87],
                                      ),
                                    ),
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Spacer(
                                          flex: 2,
                                        ),
                                        Text(
                                          CommonFun.getCategoryList(
                                              topPickup[index].categories ?? []),
                                          style:   TextStyle(
                                           color: Theme.of(context).textTheme.bodyMedium!.color,
                                            fontFamily: FontRes.semiBold,
                                            fontSize: 12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                        const Spacer(),
                                        Text(
                                          topPickup[index].title ?? '',
                                          style: TextStyle(
                                              fontFamily: FontRes.medium,
                                              fontSize: 16,
                                               color: Theme.of(context).textTheme.bodyMedium!.color),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                        const Spacer(),
                                        Text(
                                          topPickup[index].description ?? '',
                                          style: TextStyle(
                                             color: Theme.of(context).textTheme.bodyMedium!.color,
                                              fontFamily: FontRes.regular,
                                              fontSize: 12),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                        const Spacer(
                                          flex: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
