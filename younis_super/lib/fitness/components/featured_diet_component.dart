import 'dart:ui';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/models/diet_response.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/screens/diet_detail_screen.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/screens/subscribe_screen.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_images.dart';

class FeaturedDietComponent extends StatefulWidget {
  final isList;
  final DietModel? mDietModel;

  final bool? isFeatured;
  final bool? isCategory;

  final int? mCategoryId;

  final Function? onCall;

  FeaturedDietComponent({this.mDietModel, this.isList = false, this.isFeatured, this.isCategory, this.mCategoryId, this.onCall});

  @override
  _FeaturedDietComponentState createState() => _FeaturedDietComponentState();
}

class _FeaturedDietComponentState extends State<FeaturedDietComponent> {
  int? numPage;

  bool isLastPage = false;

  List<DietModel> mDietList = [];

  Future<void> setDiet(int? id) async {
    // // appStore.setLoading(true);
    Map req = {"diet_id": id};
    await setDietFavApi(req).then((value) {
      toast(value.message);
      if (widget.mDietModel!.isFavourite == 1) {
        widget.mDietModel!.isFavourite = 0;
      } else {
        widget.mDietModel!.isFavourite = 1;
      }
      // // appStore.setLoading(false);
      widget.onCall!.call();
      setState(() {});
    }).catchError((e) {
      // // appStore.setLoading(false);
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.isList
        ? Container(
            margin: EdgeInsets.only(bottom: 16),
            width: context.width(),
            // decoration: appStore.isDarkMode ? boxDecorationWithRoundedCorners(borderRadius: radius(16)) : boxDecorationRoundedWithShadow(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    cachedImage(widget.mDietModel!.dietImage.validate(), width: context.width(), height: 190, fit: BoxFit.cover).cornerRadiusWithClipRRectOnly(bottomLeft: 0, bottomRight: 0, topRight: 16, topLeft: 16),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withOpacity(0.35)),
                          child: Image.asset(
                            widget.mDietModel!.isFavourite == 1 ? ic_favorite_fill : ic_favorite,
                            height: 20,
                            width: 20,
                            color: widget.mDietModel!.isFavourite == 1 ? primaryColor : white,
                          )).onTap(
                        () {
                          setState(() {});
                          setDiet(widget.mDietModel!.id.validate());
                        },
                      ),
                    ),
                    widget.mDietModel!.isPremium == 1 ? Positioned(top: 12, left: 12, child: mPro()) : SizedBox(),
                  ],
                ),
                Text(widget.mDietModel!.title.validate(), style: primaryTextStyle(), maxLines: 2, overflow: TextOverflow.ellipsis).paddingSymmetric(horizontal: 16, vertical: 12),
              ],
            ),
          ).onTap(() async {
            await DietDetailScreen(dietModel: widget.mDietModel!).launch(context);
            if (mounted) setState(() {});
          })
        : Container(
            margin: EdgeInsets.only(bottom: 16, right: 8),
            width: context.width() * 0.65,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    cachedImage(widget.mDietModel!.dietImage.validate(), width: context.width() * 0.65, height: 240, fit: BoxFit.fill).cornerRadiusWithClipRRect(16),
                    Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withOpacity(0.35)),
                          child: Image.asset(widget.mDietModel!.isFavourite == 1 ? ic_favorite_fill : ic_favorite, height: 20, width: 20, color: widget.mDietModel!.isFavourite == 1 ? primaryColor : white),
                        ).onTap(() {
                          setState(() {});
                          setDiet(widget.mDietModel!.id.validate());
                        })),
                    widget.mDietModel!.isPremium == 1 ? Positioned(top: 12, left: 12, child: mPro()) : SizedBox(),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: ClipRRect(
                        borderRadius: radiusOnly(bottomRight: 16, bottomLeft: 16, topLeft: 8, topRight: 8),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Container(
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.6)),
                            child: Text(
                              widget.mDietModel!.title.validate(),
                              style: primaryTextStyle(color: Colors.white),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ).paddingSymmetric(horizontal: 16, vertical: 10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).onTap(() async {
            await DietDetailScreen(dietModel: widget.mDietModel!).launch(context);
            if (mounted) setState(() {});
          });
  }
}
