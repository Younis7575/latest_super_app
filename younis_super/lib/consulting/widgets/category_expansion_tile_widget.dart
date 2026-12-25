import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart'; 
import 'package:fuodz/constants/ui_data/custom_outline.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import '../api_services/urls.dart'; 

class CategoryExpansionTileWidget extends StatelessWidget {
  final String categoryTitle, categoryIcon;
  final Widget subCategoryTile;
  const CategoryExpansionTileWidget({
    super.key,
    required this.categoryTitle,
    required this.categoryIcon,
    required this.subCategoryTile,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard( 
        painter: CustomLawyerCard(),
        child: Container(
          margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.zero,
             
              ),
          child: Theme(
            data: Theme.of(context).copyWith(
              unselectedWidgetColor: PaintColor.textColor,
            ),
            child: ExpansionTile(
              leading: ImageIcon(
                NetworkImage(mediaUrl +'/assets/uploads/lawyers/main_categories/image/'+ categoryIcon),
                size: 30.0,
                color: PaintColor.textColor,
              ),
              iconColor: PaintColor.textColor,
              title: Text(
                categoryTitle,
                style:TextStyle(color:PaintColor.textColor,),
              ),
              children: <Widget>[subCategoryTile],
            ),
          ),
        ),
      ),
    );
  }
}
