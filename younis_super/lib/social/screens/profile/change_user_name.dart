import 'package:fuodz/social/helper/imports/common_import.dart';
import '../../controllers/profile/profile_controller.dart';

class Changename extends StatefulWidget {
  const Changename({Key? key}) : super(key: key);

  @override
  State<Changename> createState() => _ChangenameState();
}

class _ChangenameState extends State<Changename> {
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
        children: [
          const SizedBox(
            height: 50,
          ),
          profileScreensNavigationBar(
              title: changenameString.tr,
              rightBtnTitle: doneString.tr,
              completion: () {
                profileController.updatename(
                  name: name.text,
                  isSigningUp: false,
                );
              }),
          const SizedBox(
            height: 20,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading6Text(nameString.tr, weight: TextWeight.medium),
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
                      child:
                          Obx(() => profileController.nameCheckStatus.value == 1
                              ? ThemeIconWidget(
                                  ThemeIcon.checkMark,
                                  color: AppColorConstants.themeColor,
                                )
                              : ThemeIconWidget(
                                  ThemeIcon.close,
                                  color: AppColorConstants.red,
                                )),
                    ),
                  ),
                ],
              ).vP8,
              const SizedBox(
                height: 20,
              ),
            ],
          ).hp(DesignConstants.horizontalPadding),
        ],
      ),
    );
  }
}
