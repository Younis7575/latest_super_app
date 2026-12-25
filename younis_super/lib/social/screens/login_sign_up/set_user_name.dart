import 'package:fuodz/social/helper/imports/common_import.dart';
import '../../controllers/profile/profile_controller.dart';

class Setname extends StatefulWidget {
  const Setname({Key? key}) : super(key: key);

  @override
  State<Setname> createState() => _SetnameState();
}

class _SetnameState extends State<Setname> {
  TextEditingController name = TextEditingController();
  final ProfileController profileController = Get.find();

  @override
  void initState() {
    super.initState();
    name.text = AuthServices.currentUser!.name;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.backgroundColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Heading3Text(
            setnameString.tr,
            weight: TextWeight.medium,
          ),
          const SizedBox(
            height: 20,
          ),
          BodyLargeText(setnameSubHeadingString.tr,
              textAlign: TextAlign.center, weight: TextWeight.medium),
          const SizedBox(
            height: 50,
          ),
          Stack(
            children: [
              AppTextField(
                controller: name,
                onChanged: (value) {
                  if (value.length > 3) {
                    profileController.verifyname(name: value);
                  }
                },
              ),
              Positioned(
                right: 0,
                bottom: 0,
                top: 0,
                child: Center(
                  child: Obx(() => profileController.nameCheckStatus.value == 1
                      ? ThemeIconWidget(
                          ThemeIcon.checkMark,
                          color: AppColorConstants.themeColor,
                        )
                      : profileController.nameCheckStatus.value == 0
                          ? ThemeIconWidget(
                              ThemeIcon.close,
                              color: AppColorConstants.red,
                            )
                          : Container()),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 50,
          ),
          AppThemeButton(
              text: submitString.tr,
              onPress: () {
                profileController.updatename(
                  name: name.text,
                  isSigningUp: true,
                );
              })
        ],
      ).hp(DesignConstants.horizontalPadding),
    );
  }
}
