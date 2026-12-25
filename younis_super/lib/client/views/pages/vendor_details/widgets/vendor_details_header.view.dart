import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/constants/app_ui_settings.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/client/view_models/vendor_details.vm.dart';
import 'package:fuodz/client/views/pages/vendor/vendor_reviews.page.dart';
import 'package:fuodz/widgets/buttons/call.button.dart';
import 'package:fuodz/widgets/buttons/route.button.dart';
import 'package:fuodz/widgets/cards/custom.visibility.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:fuodz/widgets/inputs/search_bar.input.dart';
import 'package:fuodz/widgets/tags/close.tag.dart';
import 'package:fuodz/widgets/tags/delivery.tag.dart';
import 'package:fuodz/widgets/tags/open.tag.dart';
import 'package:fuodz/widgets/tags/pickup.tag.dart';
import 'package:fuodz/widgets/tags/time.tag.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

class VendorDetailsHeader extends StatelessWidget {
  const VendorDetailsHeader(this.model,
      {this.showFeatureImage = true, Key? key})
      : super(key: key);

  final VendorDetailsViewModel model;
  final bool showFeatureImage;
  @override
  Widget build(BuildContext context) {
    return
      // Stack(
      // fit: StackFit.expand,
      // children: [
    
       VStack(
        [
          VStack(
            [
              //vendor image
              CustomVisibilty(
                visible: showFeatureImage,
                child: CustomImage(
                  imageUrl: model.vendor!.featureImage,
                  height: 220,
                  canZoom: true,
                ).wFull(context),
              ),
      
              //vendor header
              VStack(
                [
                  //vendor important details
                  HStack(
                    [
                      //logo
                      CustomImage(
                        imageUrl: model.vendor!.logo,
                        width: Vx.dp56,
                        height: Vx.dp56,
                        canZoom: true,
                      ).box.clip(Clip.antiAlias).make(),
                      //
                      VStack(
                        [
                          model.vendor!.name.text.semiBold.lg.make(),
                          CustomVisibilty(
                            visible: model.vendor!.address.isNotEmptyAndNotNull,
                            child: "${model.vendor!.address}"
                                .text
                                .light
                                .sm
                                .maxLines(1)
                                .make(),
                          ),
                          Visibility(
                            visible: AppUISettings.showVendorPhone,
                            child: model.vendor!.phone.text.light.sm.make(),
                          ),
      
                          //rating
                          HStack(
                            [
                              RatingBar(
                                itemSize: 12,
                                initialRating: model.vendor!.rating.toDouble(),
                                ignoreGestures: true,
                                ratingWidget: RatingWidget(
                                  full: Icon(
                                    Icons.star,
                                    size: 12,
                                    color: Colors.yellow[800],
                                  ),
                                  half: Icon(
                                    Icons.star_half,
                                    size: 12,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  empty: Icon(
                                    Icons.star,
                                    size: 12,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                                onRatingUpdate: (value) {},
                              ).pOnly(right: 2),
                              "(${model.vendor!.reviews_count} ${'Reviews'.tr()})"
                                  .text
                                  .sm
                                  .thin
                                  .make(),
                            ],
                          ).py2().onTap(
                            () {
                              context.nextPage(
                                VendorReviewsPage(model.vendor!),
                              );
                            },
                          ),
                        ],
                      ).pOnly(left: Vx.dp12).expand(),
                      //icons
                      VStack(
                        [
                          CustomVisibilty(
                            visible:
                                (model.vendor!.longitude.isNotEmptyAndNotNull),
                            //location routing
                            child: RouteButton(model.vendor!, size: 10),
                          ),
                          UiSpacer.verticalSpace(space: 5),
                          //call button
                          if (model.vendor!.phone.isNotEmptyAndNotNull)
                            Visibility(
                              visible: AppUISettings.showVendorPhone,
                              child: CallButton(model.vendor, size: 10),
                            )
                          else
                            UiSpacer.emptySpace(),
                        ],
                      ).pOnly(left: Vx.dp12),
                    ],
                  ),
                ],
              ).p8().p12(),
            ],
          ),
      
          //
          //
          VStack(
            [
              //tags
              Wrap(
                children: [
                  //is open
                  model.vendor!.isOpen ? OpenTag() : CloseTag(),
      
                  //can deliveree
                  model.vendor!.delivery == 1
                      ? DeliveryTag()
                      : UiSpacer.emptySpace(),
      
                  //can pickup
                  model.vendor!.pickup == 1 ? PickupTag() : UiSpacer.emptySpace(),
      
                  //prepare time
                  TimeTag(
                    model.vendor!.prepareTime,
                    iconData: Icons.punch_clock,
                  ),
                  //delivery time
                  TimeTag(
                    model.vendor!.deliveryTime,
                    iconData: Icons.bike_scooter_sharp,
                  ),
                ],
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
              ),
              UiSpacer.verticalSpace(space: 10),
      
              //description
              "Description"
                  .tr()
                  .text
                  // .color(AppColor.primaryColor)
                  .sm
                  .bold
                  .uppercase
                  .make(),
              model.vendor!.description.text.sm.make(),
              UiSpacer.verticalSpace(space: 10),
            ],
          ).px20().py12(),
          UiSpacer.divider(),
          UiSpacer.verticalSpace(space: 10),
          //search bar
          SearchBarInput(
            onTap: model.openVendorSearch,
            showFilter: false,
          ).px20(),
          UiSpacer.verticalSpace(space: 10),
          UiSpacer.divider(),
        ],
      ).color(PaintColor.bgColor); 
   // ] );
  }
}
