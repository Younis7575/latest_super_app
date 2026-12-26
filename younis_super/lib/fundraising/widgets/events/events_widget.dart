import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import '../../utils/custom_color.dart';
import '../../utils/dimensions.dart';
import '../../utils/size.dart';

class EventsWidget extends StatelessWidget {
  final String img, tag, title, details, date, year;
  final VoidCallback? onTap;

  const EventsWidget({
    Key? key,
    required this.img,
    required this.tag,
    required this.title,
    required this.details,
    required this.date,
    required this.year,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.23,
            width: MediaQuery.of(context).size.width * 0.92,
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              // color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.zero,
              image: DecorationImage(
                image: NetworkImage(img),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 90,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.25,
              width: MediaQuery.of(context).size.width * 0.83,
              margin: EdgeInsets.symmetric(
                  horizontal: Dimensions.defaultPaddingSize * 0.7),
              padding: EdgeInsets.all(Dimensions.defaultPaddingSize * 0.5),
              decoration: BoxDecoration( 
                // color: Colors.amber,
                borderRadius: BorderRadius.zero,
              ),
              child: CutCard( 
                painter: RectangleCard(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Text(
                        tag,
                        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                      ),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                      ),
                      addVerticalSpace(Dimensions.heightSize * 0.6),
                      Flexible(
                        child: Html(
                          data: details,
                          style: {
                            'body': Style(
                              margin: Margins.zero,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              textOverflow: TextOverflow.ellipsis,
                            ),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: 45,
            child: Container(
                height: 56,
                alignment: Alignment.center,
                width: Dimensions.widthSize * 9,
                padding: EdgeInsets.only(
                  top: Dimensions.defaultPaddingSize * 0.2,
                  left: Dimensions.defaultPaddingSize * 0.2,
                  right: Dimensions.defaultPaddingSize * 0.2,
                ),
                decoration: BoxDecoration(
                  color: SuperLook.raised,
                  borderRadius:
                      BorderRadius.zero,
                ),
                child: Column(
                  crossAxisAlignment: crossStart,
                  mainAxisAlignment: mainCenter,
                  children: [
                    Text(
                      date,
                     style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                    ),
                    Text(
                      year,
                     style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                    ),
                  ],
                )),
          )
        ],
      ),
    );
  }
}
