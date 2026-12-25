import 'package:flutter/material.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/common/duration_box.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class EpisodeCard extends StatelessWidget {
  final Episode? episodes;

  const EpisodeCard({super.key, this.episodes});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3.3,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                    (episodes?.episodeThumbnail ?? '').baseUrl,
                    height: double.infinity,
                    width: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return CustomUI.errorBuilder(
                          context, error, stackTrace, 150, double.infinity);
                    },
                  ),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: DurationBox(
                      time: episodes?.duration ?? '',
                      marginHorizontal: 5,
                      marginVertical: 5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Episode - ${episodes?.episodeNumber ?? 0}',
                    style: const TextStyle(
                      color: ColorRes.bamboo,
                      fontFamily: FontRes.medium,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    episodes?.title ?? '',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: FontRes.semiBold,
                          fontSize: 16,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(
                    height: 2,
                  ),
                  Text(
                    episodes?.description ?? '',
                    style: const TextStyle(
                        fontFamily: FontRes.medium,
                        fontSize: 12,
                        color: ColorRes.mountainMist),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
