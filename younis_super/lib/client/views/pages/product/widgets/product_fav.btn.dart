import 'package:flutter/material.dart';
import 'package:fuodz/client/view_models/product_details.vm.dart';
import 'package:fuodz/widgets/buttons/custom_outline_button.dart';

class ProductFavButton extends StatelessWidget {
  const ProductFavButton({
    required this.model,
    Key? key,
  }) : super(key: key);

  final ProductDetailsViewModel model;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // : model.isBusy, 
      child: Icon(
        (!model.isAuthenticated() || !model.product.isFavourite)
            ? Icons.favorite_border
            : Icons.favorite,
        color: Colors.red,
      ),
      onTap: !model.isAuthenticated()
          ? model.openLogin
          : !model.product.isFavourite
              ? model.addToFavourite
              : model.removeFromFavourite,
    );
  }
}
