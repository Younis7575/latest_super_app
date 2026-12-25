import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/language_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/news/model/rssModel.dart';
import 'package:fuodz/news/textToSpeech.dart';

class NewsLayoutDrawer extends StatelessWidget {
  final News data;
  NewsLayoutDrawer(this.data);
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(4.0),
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TextToSpeech(data),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CutCard(
                      painter: CustomLawyerCard(),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Card(
                  color: PaintColor.tranColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(4.0),
                    child: Row(
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: CutCard(
                            painter: LanguageCard(),
                            child: Container(
                                height: 100,
                                width: 120,
                                child: CachedNetworkImage(
                                  imageUrl: data.image.toString(),
                                  width: double.infinity,
                                  height: double.infinity,
                                  placeholder: (context, url) => Container(
                                      width: 10,
                                      height: 10,
                                      child: LinearProgressIndicator(
                                          backgroundColor: PaintColor.PaintNeon)),
                                )),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16.0),
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        data.title.toString(),
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyLarge!
                                                .color,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14.0),
                                        softWrap: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5.0),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                          text: data.publishDate,
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyMedium!
                                                .color,
                                          )),
                                    ],
                                  ),
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .color,
                                  ),
                                ),
                                const SizedBox(height: 5.0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}
