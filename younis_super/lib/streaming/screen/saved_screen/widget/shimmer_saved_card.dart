import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/screen/shimmer_screen/shimmer_screen.dart';

class ShimmerSavedCard extends StatelessWidget {
  const ShimmerSavedCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 3,
      padding: EdgeInsets.zero,
      itemBuilder: (context, index) {
        return AspectRatio(
          aspectRatio: 3,
          child: Container(
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Color(0xffE7E7E7),
            ),
            child: Container(
              padding: const EdgeInsets.all(3),
              margin: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                color: Color(0xffE7E7E7),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ShimmerScreen.rectangular(
                        height: double.infinity,
                        width: Get.width / 2.6,
                        shapeBorder: const RoundedRectangleBorder()),
                  ),
                  const SizedBox(
                    width: 6,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerScreen.rectangular(
                          height: 12,
                          width: 150,
                          shapeBorder: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        ShimmerScreen.rectangular(
                          height: 16,
                          width: double.infinity,
                          shapeBorder: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        ShimmerScreen.rectangular(
                          height: 55,
                          width: double.infinity,
                          shapeBorder: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
