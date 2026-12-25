import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/extensions/dynamic.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:fuodz/vendor/view_models/profile.vm.dart';
import 'package:fuodz/vendor/widgets/base.page.dart';
import 'package:fuodz/vendor/widgets/cards/profile.card.dart';
import 'package:fuodz/vendor/widgets/menu_item.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

class VendorProfilePage extends StatefulWidget {
  @override
  _VendorProfilePageState createState() => _VendorProfilePageState();
}

class _VendorProfilePageState extends State<VendorProfilePage>
    with AutomaticKeepAliveClientMixin<VendorProfilePage> {
  bool theme = true;

  @override
  void initState() {
    setState(() {
      theme = !AdaptiveThemeMode.dark.isDark;
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      child: ViewModelBuilder<ProfileViewModel>.reactive(
        viewModelBuilder: () => ProfileViewModel(context),
        onViewModelReady: (model) => model.initialise(),
        builder: (context, model, child) {
          return BasePage(
            body: VStack(
              [
                //
                "Settings".tr().text.xl2.semiBold.make(),
                "Profile & App Settings".tr().text.lg.light.make(),

                //profile card
                ProfileCard(model).py12(),
                UiSpacer.vSpace(20),

                //menu
                VxBox(
                  child: VStack(
                    [
                      MenuItem(
                        title: "Theme".tr(),
                        onPressed: () {},
                        suffix: Container(
                          height: 20,
                          child: Switch(
                              inactiveThumbColor: Colors.black,
                              value: theme,
                              onChanged: (v) {
                                updateAppTheme();
                              }),
                        ),
                        // ic: AppIcons.themeChanger,
                      ),
                      //
                      MenuItem(
                        title: "Notifications".tr(),
                        onPressed: model.openNotification,
                      ),

                      //
                      MenuItem(
                        title: "Rate & Review".tr(),
                        onPressed: model.openReviewApp,
                      ),
                      MenuItem(
                        title: "Faqs".tr(),
                        onPressed: model.openFaqs,
                      ),
                      //
                      // MenuItem(
                      //   title: "Verison".tr(),
                      //   suffix: model.appVersionInfo.text.make(),
                      // ),

                      //
                      MenuItem(
                        title: "Privacy Policy".tr(),
                        onPressed: model.openPrivacyPolicy,
                      ),
                      //
                      MenuItem(
                        title: "Contact Us".tr(),
                        onPressed: model.openContactUs,
                      ),
                      MenuItem(
                        title: "Live support".tr(),
                        onPressed: model.openLivesupport,
                      ),
                      //
                      MenuItem(
                        title: "Language".tr(),
                        divider: false,
                        suffix: Icon(
                          Icons.language,
                        ),
                        onPressed: model.changeLanguage,
                      ),
                    ],
                  ),
                ).make(),

                //
                "Copyright ©%s %s all right reserved"
                    .tr()
                    .fill([
                      "${DateTime.now().year}",
                      AppStrings.companyName,
                    ])
                    .text
                    .center
                    .sm
                    .makeCentered()
                    .py20(),
              ],
            ).p20().scrollVertical(),
          );
        },
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  void updateAppTheme() async {
    final currentThemeMode = AdaptiveTheme.of(context).mode;
    AdaptiveThemeMode nextThemeMode;
    setState(() {
      theme = !theme;
    });
    if (currentThemeMode == AdaptiveThemeMode.dark) {
      nextThemeMode = AdaptiveThemeMode.light;
    } else {
      nextThemeMode = AdaptiveThemeMode.dark;
    }

    AdaptiveTheme.of(context).setThemeMode(nextThemeMode);
    await AdaptiveTheme.of(context).persist();
  }
}
