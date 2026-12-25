import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/client/view_models/vendor/categories.vm.dart';
import 'package:fuodz/client/views/pages/category/categories.page.dart';
import 'package:fuodz/widgets/custom_grid_view.dart';
import 'package:fuodz/widgets/list_items/category_grid_item.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';

class VendorTypeCategories extends StatefulWidget {
  const VendorTypeCategories(
    this.vendorType, {
    this.title,
    this.description,
    this.showTitle = true,
    this.crossAxisCount=6,
    this.childAspectRatio,
    Key? key,
  }) : super(key: key);

  //
  final VendorType vendorType;
  final String? title;
  final String? description;
  final bool showTitle;
  final int? crossAxisCount;
  final double? childAspectRatio;
  @override
  _VendorTypeCategoriesState createState() => _VendorTypeCategoriesState();
}

class _VendorTypeCategoriesState extends State<VendorTypeCategories> {
  bool isOpen = false;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CategoriesViewModel>.reactive(
      viewModelBuilder: () =>
          CategoriesViewModel(context, vendorType: widget.vendorType),
      onViewModelReady: (model) => model.initialise(),
      builder: (context, model, child) {
        return VStack(
          [
            //
            HStack(
              [
                VStack(
                  [
                    widget.showTitle
                        ? ((widget.title != null
                                ? widget.title
                                : "We are here for you")!
                            .tr()
                            .text
                            .lg
                            .medium
                            .make())
                        : UiSpacer.emptySpace(),
                    (widget.description != null
                            ? widget.description
                            : "How can we help?")!
                        .tr()
                        .text
                        .xl
                        .semiBold
                        .make(),
                  ],
                ).expand(),
                //
                (!isOpen ? "See all" : "Show less")
                    .tr()
                    .text
                    .color(PaintColor.textColor)
                    .make()
                    .onInkTap(
                  () {
                    context.nextPage(
                      CategoriesPage(vendorType: widget.vendorType),
                    );
                  },
                ),
              ],
            ).p12(),

           
            CustomGridView(
              // scrollDirection: Axis.horizontal,
              
              noScrollPhysics: true,
              // padding: EdgeInsets.symmetric(horizontal: 10),
              dataSet:
                  (!isOpen && model.categories.length > widget.crossAxisCount!)
                      ? model.categories.sublist(0, widget.crossAxisCount!)
                      : model.categories,
              isLoading: model.isBusy,
              crossAxisCount: widget.crossAxisCount ?? 6,

              itemBuilder: (context, index) {
                //
                return CategoryGridItem(
                  category: model.categories[index],
                  h: 80,
                  onPressed: model.categorySelected,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
