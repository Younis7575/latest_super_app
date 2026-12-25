import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Learning/utils/constants.dart';
import 'package:fuodz/Learning/widgets/drawer.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

import '../../utils/const_dimensions.dart';

class ShapesPage extends StatelessWidget {
  const ShapesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: PaintColor.appBarColor,
        title: const Text(
          AppConstants.shape,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ), 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/shape.gif',
            ),
            const SizedBox(height: ConstantDimensions.heightMedium),
            const Text(
              AppConstants.underConstruction,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      // drawer: const MyDrawer(),
    );
  }
}
