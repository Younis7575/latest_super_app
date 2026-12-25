import 'package:fuodz/social/helper/imports/chat_imports.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';

class UserProfileChatTile extends StatelessWidget {
  final ChatMessageModel message;

  const UserProfileChatTile({Key? key, required this.message})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: 65,
        width: double.infinity,
        child: Container(
                color: message.isMineMessage
                    ? AppColorConstants.disabledColor
                    : AppColorConstants.themeColor.withOpacity(0.2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AvatarView(
                      url: message.profileContent.userPicture,
                      name: message.profileContent.name,
                      size: 40,
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Heading6Text(
                          message.profileContent.name,
                          weight: TextWeight.medium,
                        ),
                        BodyMediumText(
                          message.profileContent.location,
                        ),
                      ],
                    ),
                    const Spacer(),
                    const ThemeIconWidget(ThemeIcon.nextArrow),
                  ],
                ).hP8)
            .round(15));
  }
}
