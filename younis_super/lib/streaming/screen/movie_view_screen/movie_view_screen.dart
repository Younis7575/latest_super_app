import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/common/movie_series_card.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/movie_view_screen_controller.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/widget/movie_detail_card.dart';
import 'package:fuodz/streaming/screen/movie_view_screen/widget/movie_detail_view.dart';


import '../../../constants/app_text_styles.dart';

class MovieViewScreen extends StatelessWidget {
  final Content data;

  const MovieViewScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final controller = MovieViewScreenController(data);
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: GetBuilder<MovieViewScreenController>(
        init: controller,
        builder: (controller) => SafeArea(
          bottom: false,
          child:  
              Column(
                children: [
                  MovieDetailCard(data: data),
                  const SizedBox(height: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: controller.scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MovieDetailView(
                            data: data,
                            onBookmarkClick: controller.onSavedBtnClick,
                            onShareBtnClick: controller.onShareBtnClick,
                          ),
                          Visibility(
                              visible: controller.moreLikeContents.isNotEmpty,
                              child: const DividerCommon()),
                          Visibility(
                            visible: controller.moreLikeContents.isNotEmpty,
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 5),
                              child: Text(
                                'More Like this',
                                style: AppTextStyle.head5TextStyle(context),
                              ),
                            ),
                          ),
                          ListView.builder(
                            primary: false,
                            shrinkWrap: true,
                            itemCount: controller.moreLikeContents.length,
                            itemBuilder: (context, index) {
                              Content topPickUp =
                                  controller.moreLikeContents[index];
                              return MovieSeriesCard(
                                data: topPickUp,
                                onTap: controller.onMovieCardTap,
                              );
                            },
                          ),
                          SizedBox(
                            height: AppBar().preferredSize.height / 2.5,
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
           
        ),
      ),
    );
  }
}
