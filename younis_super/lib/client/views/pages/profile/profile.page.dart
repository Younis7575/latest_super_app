import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/client/view_models/profile.vm.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/widgets/base.page.dart';
import 'package:fuodz/widgets/cards/profile.card.dart';
import 'package:fuodz/widgets/menu_item.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:stacked/stacked.dart';
import 'package:velocity_x/velocity_x.dart';

class ProfilePage extends StatefulWidget {
  final BuildContext viewContext;

  const ProfilePage({Key? key, required this.viewContext}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with AutomaticKeepAliveClientMixin<ProfilePage> {
  late BuildContext viewContext;
  bool theme = true;

  @override
  void initState() {
    setState(() {
      theme = AdaptiveThemeMode.dark.isDark;
    });
    super.initState();
    viewContext = widget.viewContext;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      child: ViewModelBuilder<ProfileViewModel>.reactive(
        viewModelBuilder: () => ProfileViewModel(context),
        onViewModelReady: (model) => model.initialise(),
        disposeViewModel: false,
        builder: (context, model, child) {
          return BasePage(
            body:  
                VStack(
                [
                  "Settings"
                      .tr()
                      .text
                      .color(Theme.of(context).textTheme.bodyLarge!.color)
                      .xl2
                      .semiBold
                      .make(),
                  "Profile & App Settings"
                      .tr()
                      .text
                      .color(Theme.of(context).textTheme.bodyLarge!.color)
                      .lg
                      .light
                      .make(),
                  ProfileCard(model).py12(),
                  Center(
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
                          icon: Icons.brightness_6_outlined,
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Notifications".tr(),
                          onPressed: model.openNotification,
                          icon: Icons.notifications_none,
                    
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Rate & Review".tr(),
                          onPressed: model.openReviewApp,
                          icon: Icons.star_outline,
                    
                    
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Faqs".tr(),
                          onPressed: model.openFaqs,
                          icon: Icons.quiz_outlined,
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Privacy Policy".tr(),
                          onPressed: model.openPrivacyPolicy,
                          icon: Icons.privacy_tip_outlined,
                    
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Terms & Conditions".tr(),
                          onPressed: model.openTerms,
                          icon: Icons.description_outlined,
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Contact Us".tr(),
                          onPressed: model.openContactUs,
                          icon: Icons.phone_outlined,
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Live Support".tr(),
                          onPressed: model.openLivesupport,
                          icon: Icons.support_agent,
                        ),
                        SizedBox(height: 16),
                        MenuItem(
                          title: "Language".tr(),
                          divider: false,
                          icon: Icons.translate,
                          onPressed: model.changeLanguage,
                        ),
                        SizedBox(height: 16),
                        // MenuItem(
                        //   title: "Version".tr(),
                        //   suffix: model.appVersionInfo.text.make(),
                        // ),
                        SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ).p20().scrollVertical().color(PaintColor.bgColor,),
            
          );
        },
      ),
    );
  }

  void updateAppTheme() async {
    final currentThemeMode = AdaptiveTheme.of(viewContext).mode;
    AdaptiveThemeMode nextThemeMode;
    setState(() {
      theme = !theme;
    });
    if (currentThemeMode == AdaptiveThemeMode.dark) {
      nextThemeMode = AdaptiveThemeMode.light;
    } else {
      nextThemeMode = AdaptiveThemeMode.dark;
    }

    AdaptiveTheme.of(viewContext).setThemeMode(nextThemeMode);
    await AdaptiveTheme.of(viewContext).persist();
  }

  @override
  bool get wantKeepAlive => true;
}
