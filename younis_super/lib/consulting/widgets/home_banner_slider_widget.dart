import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart'; 
import 'package:fuodz/consulting/config/app_colors.dart';

class HomeBannerSliderWidget extends StatefulWidget {
  HomeBannerSliderWidget({Key? key}) : super(key: key);

  @override
  State<HomeBannerSliderWidget> createState() => _HomeBannerSliderWidgetState();
}

class _HomeBannerSliderWidgetState extends State<HomeBannerSliderWidget> {
  // final CarouselController _controller = CarouselController();
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Stack(
        children: [
          CarouselSlider(
            items: imageSliders,
            // carouselController: _controller,
            options: CarouselOptions(
              clipBehavior: Clip.none,
                autoPlay: true,
                aspectRatio: 2 / 0.718,
                enlargeCenterPage: true, 
                onPageChanged: (index, reason) {
                  setState(() {
                    _current = index;
                  });
                }),
          ),
          Positioned(
            bottom: 5,
            right: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: imageSliders.asMap().entries.map((entry) {
                return Container(
                  color: Colors.transparent,
                  child: GestureDetector(
                    // onTap: () => _controller.animateToPage(entry.key),
                    child: Container( 
                        width: _current == entry.key ? 30.0 : 8.0,
                        height: 8.0,
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        decoration: BoxDecoration(
                        
                          borderRadius: _current == entry.key
                              ? BorderRadius.zero
                              : null,
                          shape: _current == entry.key
                              ? BoxShape.rectangle
                              : BoxShape.rectangle,
                          color: _current == entry.key
                              ? Theme.of(context).cardColor
                              : AppColors.white,
                        )),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

final List<Widget> imageSliders = [
  const SliderImageStyle(
    img: 'assets/images/home-banner.jpg',
  ),
  
  const SliderImageStyle(
    img: 'assets/images/home-banner2.jpg',
  ),
  const SliderImageStyle(
    img: 'assets/images/home-banner3.jpg',
  ),
];

class SliderImageStyle extends StatelessWidget {
  final String img;

  const SliderImageStyle({
    Key? key,
    required this.img,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:   BoxDecoration( 
        borderRadius: BorderRadius.all(
          Radius.zero,
        ),
      ),
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Image.asset(img, fit: BoxFit.cover),
          ],
        ),
      ),
    );
  }
}
