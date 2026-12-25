import 'package:flutter/material.dart'; 
import 'package:fuodz/client/view_models/product_details.vm.dart';
import 'package:fuodz/client/view_models/service_details.vm.dart';
import 'package:fuodz/client/view_models/vendor_details.vm.dart';
import 'package:fuodz/widgets/buttons/custom_outline_button.dart';
import 'package:velocity_x/velocity_x.dart';

class ShareButton extends StatelessWidget {
  const ShareButton({
    this.model,
    Key? key,
  }) : super(key: key);

  final dynamic model;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // loading: model.busy((model is ProductDetailsViewModel)
      //     ? model.shareProduct
      //     : (model is VendorDetailsViewModel)
      //         ? model.shareVendor
      //         : model.shareService), 
      child: Icon(
        Icons.share,
        color: Colors.amber,
      ),
      onTap: () {
        if (model is ProductDetailsViewModel) {
          model.shareProduct(model.product);
        } else if (model is VendorDetailsViewModel) {
          model.shareVendor(model.vendor);
        } else if (model is ServiceDetailsViewModel) {
          model.shareService(model.service);
        }
      },
    ).p2().box.color(Colors.transparent).make();
  }
}
