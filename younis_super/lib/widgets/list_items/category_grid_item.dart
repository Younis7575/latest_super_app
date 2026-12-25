import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/category.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/widgets/custom_image.view.dart';

class CategoryGridItem extends StatelessWidget {
  const CategoryGridItem({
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
    // The picture takes the room that the name leaves, so the card always fits its place in the grid.
    return Padding(
      padding: const EdgeInsets.all(4),
      child: CutCard(
        painter: SquareCard(),
        child: InkWell(
          onTap: () => onPressed(category),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CustomImage(
                      imageUrl: category.imageUrl ?? "",
                      boxFit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  category.name,
                  maxLines: maxLine ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: AppStrings.categoryTextSize),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
