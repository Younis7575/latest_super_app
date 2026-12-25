import 'package:flutter/material.dart';
import '../../constants/app_text_styles.dart';


class BetCommentWidget extends StatelessWidget {
  const BetCommentWidget({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      margin: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(

      ),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).cardColor,
              // radius: 25.0,
              // backgroundImage: AssetImage(ImageLocations.personImage),
            ),
            title: Text(
              'Kristin Watson',
              style: AppTextStyle.head2TextStyle(context),
            ),
            subtitle: Text(
              '29 mins ago',
              style: AppTextStyle.head6TextStyle(context),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite_border),
                const SizedBox(width: 4.0,),
                Text(
                  '7',
                  style: AppTextStyle.head6TextStyle(context),
                ),
              ],
            ),
          ),
          Text(
            'Tortor ultrices vel vulputate sollicitudin vitae. Nunc enim sapien integer facilisis.',
            style: AppTextStyle.head6TextStyle(context),
          ),
        ],
      ),
    );
  }
}