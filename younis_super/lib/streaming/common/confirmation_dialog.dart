import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/simple_gradient.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog(
      {super.key,
      required this.onButtonTap,
      required this.aspectRatio,
      required this.image,
      required this.title,
      required this.description,
      required this.buttonTitle});

  final VoidCallback onButtonTap;
  final double aspectRatio;
  final String image;
  final String title;
  final String description;
  final String buttonTitle;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: ColorRes.transparent,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: (aspectRatio + 0.05),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [ColorRes.bamboo, ColorRes.pastelOrange],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight),
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    padding: const EdgeInsets.symmetric(
                        vertical: 20, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .bottomNavigationBarTheme
                          .backgroundColor,
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          image,
                          width: 50,
                          height: 50,
                        ),
                        const Spacer(
                          flex: 1,
                        ),
                        GradientText(
                          title,
                          colors: const [
                            ColorRes.bamboo,
                            ColorRes.pastelOrange
                          ],
                          style: const TextStyle(
                            fontSize: 18.0,
                            fontFamily: FontRes.semiBold,
                          ),
                          gradientDirection: GradientDirection.ltr,
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        Text(
                          description,
                          style: const TextStyle(
                            color: ColorRes.mountainMist,
                            fontFamily: FontRes.medium,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const Spacer(
                          flex: 2,
                        ),
                        InkWell(
                          onTap: onButtonTap,
                          child: Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [
                                    ColorRes.bamboo,
                                    ColorRes.pastelOrange
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight),
                            ),
                            child: Text(
                              buttonTitle,
                              style: const TextStyle(
                                  color: ColorRes.whiteSmoke,
                                  fontFamily: FontRes.medium,
                                  fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [ColorRes.bamboo, ColorRes.pastelOrange],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: ColorRes.darkJungleGreen2,
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: ColorRes.bamboo),
                    ),

                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
