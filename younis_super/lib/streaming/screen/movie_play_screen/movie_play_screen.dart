import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/common/movie_series_card.dart';
import 'package:fuodz/streaming/screen/movie_play_screen/movie_play_screen_controller.dart';
import 'package:fuodz/streaming/screen/movie_play_screen/widget/movie_play_card.dart';
import 'package:fuodz/streaming/screen/series_view_screen/widget/name_and_description.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class MoviePlayScreen extends StatelessWidget {
  final bool isMovieScreen;
  final Content data; 

  const MoviePlayScreen(
      {super.key, required this.isMovieScreen, required this.data});

  @override
  Widget build(BuildContext context) {
    final controller = MoviePlayScreenController(data);
    controller.init();
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.portrait) {
            controller.setPortraitMode();
          }
          if (orientation == Orientation.landscape) {
            controller.setLandscapeMode();
          }
          return  
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MoviePlayCard(
                      data: data,
                      episodeIndex: 0,
                      seasonIndex: 0,
                      playerBaseController: controller.playerBaseController,
                    ),
                    const SizedBox(height: 10),
                    GetBuilder<MoviePlayScreenController>(
                      init: controller,
                      builder: (c) {
                        return Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Visibility(
                                  visible: isMovieScreen,
                                  child: Container(
                                    margin:
                                        const EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      CommonFun.getCategoryList(
                                          data.categories ?? []),
                                      style: const TextStyle(
                                        color: ColorRes.bamboo,
                                        fontFamily: FontRes.semiBold,
                                      ),
                                    ),
                                  ),
                                ),
                                NameAndDescription(
                                  title: data.title,
                                  description: data.description,
                                ),
                                const DividerCommon(),
                                Visibility(
                                  visible: c.moreLikeContents.isNotEmpty,
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 5),
                                    child: Text(
                                      'More like this',
                                      style: AppTextStyle.head5TextStyle(context),
                                    ),
                                  ),
                                ),
                                ListView.builder(
                                  primary: false,
                                  shrinkWrap: true,
                                  padding: EdgeInsets.only(
                                      bottom: AppBar().preferredSize.height),
                                  itemCount: c.moreLikeContents.length,
                                  itemBuilder: (context, index) {
                                    Content data = c.moreLikeContents[index];
                                    return MovieSeriesCard(
                                      data: data,
                                      onTap: controller.onMovieCardClick,
                                    );
                                  },
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  ],
                ),
              );
            
        },
      ),
    );
  }
}
