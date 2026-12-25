// import 'package:flutter/material.dart';
// import 'package:fuodz/constants/app_strings.dart';
// import 'package:fuodz/client/models/category.dart';
// import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';  
// import 'package:fuodz/widgets/custom_image.view.dart';
// import 'package:velocity_x/velocity_x.dart';

// class CategoryListItem extends StatelessWidget {
//   const CategoryListItem({
//     required this.category,
//     required this.onPressed,
//     this.maxLine = true,
//     this.h,
//     Key? key,
//   }) : super(key: key);

//   final Function(Category) onPressed;
//   final Category category;
//   final bool maxLine;
//   final double? h;

//   @override
//   Widget build(BuildContext context) {
//     return Padding(

      
//       padding: const EdgeInsets.all(8.0),
//       child: CustomPaint(
//         painter: CustomSuperForm(),
//         child: InkWell(
//           onTap: () => onPressed(category),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               SizedBox(width: 60,),
//               CustomImage(
//                 imageUrl: category.imageUrl ?? "",
//                 boxFit: BoxFit.fill,
//                 width: AppStrings.categoryImageWidth,
//                 height: AppStrings.categoryImageHeight,
//               ).centered(),
//                   // .box
//                   // .make()
//                   // .py2(),

//               SizedBox(width: 45), 
//               Expanded(
//                 child: Text(
//                   category.name,
//                   style: TextStyle(
//                     fontSize: AppStrings.categoryTextSize,
//                   ),
//                   maxLines: maxLine ? 1 : null,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/category.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/widgets/custom_image.view.dart';
import 'package:velocity_x/velocity_x.dart';

class CategoryListItem extends StatelessWidget {
  const CategoryListItem({
    required this.category,
    required this.onPressed,
    this.maxLine = true,
    this.h,
    Key? key,
  }) : super(key: key);

  final Function(Category) onPressed;
  final Category category;
  final bool maxLine;
  final double? h;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomPaint(
        painter: CustomSuperForm(),
        child: InkWell(
          onTap: () => onPressed(category),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Add padding to the image for spacing from the left side
              Padding(
                padding: const EdgeInsets.only(left: 16.0), // Adjust left spacing
                child: CustomImage(
                  imageUrl: category.imageUrl ?? "",
                  boxFit: BoxFit.fill,
                  width: AppStrings.categoryImageWidth*0.8,
                  height: AppStrings.categoryImageHeight*0.8,
                ).centered(),
              ),

             
              const SizedBox(width: 16),

              Expanded(
                child: Text(
                  category.name,
                  style: TextStyle(
                    fontSize: AppStrings.categoryTextSize,
                  ),
                  maxLines: maxLine ? 1 : null,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
