import 'package:flutter/material.dart';
import 'package:fuodz/client/extensions/string.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/widgets/custom_image.view.dart';

/// A product or service in a grid of two: the picture takes whatever height is left, the words are never squeezed.
class ItemGridCard extends StatelessWidget {
  const ItemGridCard({
    super.key,
    required this.photo,
    required this.name,
    required this.shop,
    required this.price,
    required this.onTap,
    this.unit = "",
    this.discount = 0,
  });

  final String photo;
  final String name;
  final String shop;
  final double price;
  final String unit;
  final num discount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = PaintColor.textColor;
    return GestureDetector(
      onTap: onTap,
      child: CutCard(
        painter: SquareCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomImage(imageUrl: photo, boxFit: BoxFit.cover),
                  if (discount > 0)
                    PositionedDirectional(
                      start: 0,
                      bottom: 0,
                      child: Container(
                        color: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Text("-${discount.round()}%", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
                  Text(shop, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 2),
                  Text(
                    "${AppStrings.currencySymbol}${price.currencyValueFormat()}$unit",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
