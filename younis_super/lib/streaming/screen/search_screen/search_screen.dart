import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/common/movie_series_card.dart';
import 'package:fuodz/streaming/screen/search_screen/search_screen_controller.dart';
import 'package:fuodz/streaming/screen/search_screen/widget/search_top_bar.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SearchScreenController();
    return GetBuilder<SearchScreenController>(
        init: controller,
        builder: (controller) {
          return Scaffold(
            backgroundColor: PaintColor.bgColor,
            body: Column(
              children: [
                SearchTopBar(
                  title: 'Search',
                  isSearchBtnVisible: true,
                  isBackBtnVisible: true,
                  controller: controller.searchController,
                  onChange: controller.onChange,
                  searchScreenController: controller,
                ),
                const SizedBox(height: 5),
                Expanded(
                  child: controller.isLoading
                      ? const SizedBox()
                      : controller.searchContents.isEmpty
                          ? const EmptyDataWidget()
                          : ListView.builder(
                              controller: controller.scrollController,
                              itemCount: controller.searchContents.length,
                              padding: EdgeInsets.only(
                                  bottom: AppBar().preferredSize.height / 2),
                              itemBuilder: (context, index) {
                                Content data = controller.searchContents[index];
                                return MovieSeriesCard(
                                  data: data,
                                  onTap: controller.onMovieCardClick,
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        });
  }
}
