import 'package:flutter/material.dart';
import 'package:fuodz/streaming/screen/shimmer_screen/shimmer_screen.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1.7,
          child: Container(
            margin: const EdgeInsets.all(10),
            child: Stack(
              children: [
                ShimmerScreen.rectangular(
                  height: double.infinity,
                  width: double.infinity,
                  shapeBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero),
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1),
              child: ShimmerScreen.circular(
                height: 10,
                width: index == 0 ? 20 : 10,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }),
        ),
        Container(
          margin: const EdgeInsets.all(10),
          child: Row(
            children: [
              ShimmerScreen.rectangular(
                shapeBorder: const RoundedRectangleBorder(),
                child: Text(
                  'Category',
                  style:   TextStyle(
                      fontFamily: FontRes.regular, fontSize: 18,color:Theme.of(context).textTheme.bodyMedium!.color,),
                ),
              ),
              const Spacer(),
              ShimmerScreen.rectangular(
                shapeBorder: const RoundedRectangleBorder(),
                child: Text(
                  'See All',
                  style:   TextStyle(
                      fontFamily: FontRes.regular, fontSize: 16,color:Theme.of(context).textTheme.bodyMedium!.color,),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 62,
          child: ListView.builder(
            itemCount: 3,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              return Row(
                children: [
                  const SizedBox(width: 10),
                  ShimmerScreen.rectangular(
                    height: 62,
                    width: 150,
                    shapeBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Container(
          margin: const EdgeInsets.all(10),
          child: ShimmerScreen.rectangular(
            shapeBorder: const RoundedRectangleBorder(),
            child: Text(
              'Top Pickup for you',
              style:   TextStyle(fontFamily: FontRes.regular, fontSize: 18,color:Theme.of(context).textTheme.bodyMedium!.color,),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShimmerScreen.rectangular(
                height: 180,
                width: MediaQuery.of(context).size.width / 1.2,
                shapeBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
