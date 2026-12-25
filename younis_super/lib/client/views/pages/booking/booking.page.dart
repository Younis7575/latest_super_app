import 'package:fuodz/client/views/pages/service/widgets/popular_services.view.dart';
import 'package:fuodz/client/views/pages/service/widgets/top_service_vendors.view.dart';
import 'package:fuodz/widgets/vendor_type_categories.view.dart';
import 'package:fuodz/client/views/pages/vendor/widgets/complex_header.view.dart';
import 'package:fuodz/client/views/pages/vendor/widgets/simple_styled_banners.view.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/client/view_models/service.vm.dart';
import 'package:fuodz/widgets/base.page.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';

class BookingPage extends StatefulWidget {
  const BookingPage(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  _BookingPageState createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage>
    with AutomaticKeepAliveClientMixin<BookingPage> {
  GlobalKey pageKey = GlobalKey<State>();
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ViewModelBuilder<ServiceViewModel>.reactive(
      viewModelBuilder: () => ServiceViewModel(context, widget.vendorType),
      onViewModelReady: (model) => model.initialise(),
      builder: (context, model, child) {
        return BasePage(
          showAppBar: true,
          showLeadingAction: !AppStrings.isSingleVendorMode,
          elevation: 0,
          title: "${widget.vendorType.name}",
          appBarColor: context.theme.colorScheme.background,
          appBarItemColor: AppColor.primaryColor,
          showCart: true,
          key: pageKey,
          body: VStack(
            [
              SimpleStyledBanners(
                widget.vendorType,
                height: AppStrings.bannerHeight,
              ).py12(),
              ComplexVendorHeader(
                model: model,
                searchShowType: 5,
                onrefresh: model.reloadPage,
              ).px20(),
              VendorTypeCategories(
                widget.vendorType,
                showTitle: false,
                description: "Categories",
                childAspectRatio: 1.4,
                crossAxisCount: 4,
              ),
              PopularServicesView(widget.vendorType),
              UiSpacer.verticalSpace(),
              TopServiceVendors(widget.vendorType),
              UiSpacer.verticalSpace(space: context.percentHeight * 10),
            ],
            key: model.pageKey,
          ).scrollVertical(),
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
