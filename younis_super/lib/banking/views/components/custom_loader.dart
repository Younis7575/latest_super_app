
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class CustomLoader extends StatelessWidget {
  final bool isFullScreen;
  final bool isPagination;
  final double strokeWidth;

  const CustomLoader({
    Key? key,
    this.isFullScreen = false,
    this.isPagination = false,
    this.strokeWidth = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return isFullScreen
        ?  
  SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child:   Center(
              child: CircularProgressIndicator(
                color: AppColor.primaryColor,
                strokeWidth: 2.0,
              ),
            ),
          )
      
        : isPagination
            ? 
               Center(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor,
                    strokeWidth: strokeWidth,
                  ),
                ),
              )
        
            : Stack(
              fit: StackFit.expand,
              children: [
                
                 Center(
                  child: CircularProgressIndicator(
                    color: AppColor.primaryColor ,
                    strokeWidth: 2.0,
                  ),
                ),
           ] );
  }
}
