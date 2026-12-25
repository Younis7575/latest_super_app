import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/screen/search_screen/search_screen_controller.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class SearchTopBar extends StatefulWidget {
  final String title;
  final bool isBackBtnVisible;
  final bool isSearchBtnVisible;
  final TextEditingController? controller;
  final SearchScreenController searchScreenController;
  final Function(
    String,
  )? onChange;

  const SearchTopBar({
    super.key,
    required this.title,
    this.isBackBtnVisible = false,
    this.isSearchBtnVisible = false,
    this.controller,
    this.onChange,
    required this.searchScreenController,
  });

  @override
  State<SearchTopBar> createState() => _SearchTopBarState();
}

class _SearchTopBarState extends State<SearchTopBar>
    with TickerProviderStateMixin {
  int toggle = 0;
  late AnimationController _con;
  late TextEditingController _textEditingController;

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _textEditingController = TextEditingController();
    _con = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 375),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = Tween<double>(begin: 1.0, end: 0.0).animate(_controller)
      ..addListener(() {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _con.dispose();
    _controller.dispose();
    super.dispose();
  }

  FocusNode focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Container(
            height: 60,
            // margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            color: PaintColor.appBarColor,
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Visibility(
                    visible: widget.isBackBtnVisible,
                    child: InkWell(
                      onTap: () => Get.back(),
                      child: Icon(
                        Icons.arrow_back,
                        size: 22,
                        color:AppColor.shimmerBaseColor,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    widget.title,
                    style: TextStyle(fontFamily: FontRes.medium, fontSize: 22,color:AppColor.shimmerBaseColor,),
                  ),
                ),
                Visibility(
                  visible: widget.isSearchBtnVisible,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 375),
                    width: (toggle == 0)
                        ? 48.0
                        : (widget.isBackBtnVisible
                            ? (Get.width / 1.23)
                            : (Get.width / 1.1)),
                    curve: Curves.easeOut,
                    child: Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 375),
                          curve: Curves.easeOut,
                          child: AnimatedOpacity(
                            opacity: (toggle == 0) ? 0.0 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: TextField(
                              
                              controller: widget.controller,
                              onChanged: widget.onChange,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                
                                // border: OutlineInputBorder(
                                //     borderSide: const BorderSide(
                                //         color: Colors.white,
                                //         width: 0.0)),
                                // focusedBorder: OutlineInputBorder(
                                //     borderSide: const BorderSide(
                                //         color: Colors.white,
                                //         width: 0.0)),
                                // enabledBorder: OutlineInputBorder(
                                //   borderSide: const BorderSide(
                                //       color: Colors.white, width: 0.0),
                                // ),
                                filled: true,
                                fillColor: PaintColor.bgColor,
                                contentPadding: const EdgeInsets.only(
                                    right: 50, left: 15, bottom: 2),
                                hintText: 'Search',
                                hintStyle: TextStyle(color: PaintColor.textColor),
                              ),
                              focusNode: focusNode,
                              style:  TextStyle(color: PaintColor.textColor),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: InkWell(
                            onTap: () {
                              setState(
                                () {
                                  if (toggle == 0) {
                                    focusNode.requestFocus();
                                    toggle = 1;
                                    _con.forward();
                                    _controller.forward();
                                  } else {
                                    FocusScope.of(context).unfocus();
                                    toggle = 0;
                                    _textEditingController.clear();
                                    widget
                                        .searchScreenController.searchController
                                        .clear();
                                    widget.searchScreenController.onChange('');
                                    _controller.reverse();
                                    _con.reverse();
                                  }
                                },
                              );
                            },
                            child: Stack(
                              children: [
                                Transform.scale(
                                  scale: _animation.value,
                                  child:Icon(Icons.search)
                                ),
                                Transform.scale(
                                  scale: 1 - _animation.value,
                                  child: Icon(
                                    Icons.close,
                                    size: 25.0,
                                    color: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const DividerCommon(dividerHeight: 6),
      ],
    );
  }
}
