import 'package:fuodz/social/helper/imports/common_import.dart';

import '../../utils/custom_style.dart';
import '../../utils/dimensions.dart';
import '../../utils/size.dart';

class TickMarkTextWidget extends StatelessWidget {
  TickMarkTextWidget({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        vertical: Dimensions.defaultPaddingSize / 3,
      ),
      child: Row(
        mainAxisAlignment: mainSpaceBet,
        crossAxisAlignment: crossStart,
        children: [
          Expanded(
            flex: 0,
            child:Icon(Icons.checklist_outlined)
          ),
          addHorizontalSpace(Dimensions.widthSize * 0.5),
          Expanded(
            flex: 1,
            child: Text(
              text,
              style: CustomStyle.defaultSubTitleStyle,
            ),
          ),
        ],
      ),
    );
  }
}
