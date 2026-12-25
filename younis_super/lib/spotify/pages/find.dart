import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:fuodz/spotify/pages/search.dart';
import 'package:fuodz/spotify/spotify_controller/find_controler.dart';
import 'package:get/get.dart';
//import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../shimmer/shimmerutils.dart';
import '../utils/color.dart';
import '../utils/strings.dart';
import '../utils/utils.dart';
import '../widget/myimage.dart';
import '../widget/mytext.dart';
import 'videosbyid.dart';

class Find extends StatefulWidget {
  const Find({super.key});

  @override
  State<Find> createState() => FindState();
}

class FindState extends State<Find> {
  final searchController = TextEditingController();
  late FindController findcontroler = FindController();
  final SpeechToText _speechToText = SpeechToText();
  bool speechEnabled = false, _isListening = false;
  String _lastWords = '';

  @override
  void initState() {
    _getData();
    findcontroler = Get.put(FindController());
    _initSpeech();
    super.initState();
  }

  /// This has to happen only once per app
  void _initSpeech() async {
    speechEnabled = await _speechToText.initialize();
    setState(() {});
  }

  void _stopListening() async {
    debugPrint("<============== _stopListening ==============>");
    await _speechToText.stop();
    if (!context.mounted) return;
    setState(() {
      _lastWords = '';
      _isListening = false;
    });
  }

  void _getData() async {
    findcontroler = Get.put(FindController());
    findcontroler.getSectionType();
    findcontroler.getGenres();
    findcontroler.getLanguage();
    Future.delayed(Duration.zero).then((value) {
      if (!context.mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _stopListening();
    searchController.dispose();
    findcontroler.clearController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: appBgColor,
        body: SafeArea(
          child: RefreshIndicator(
            backgroundColor: white,
            color: complimentryColor,
            displacement: 80,
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 1500))
                  .then((value) {
                _getData();
              });
            },
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 15),

                  /* Search Box */
                  searchBox(),
                  const SizedBox(height: 22),

                  /* Genres */
                  Obx(() {
                    debugPrint(
                        "setGenresSize  ===>  ${findcontroler.setGenresSize}");
                    debugPrint(
                        "genresModel Size  ===>  ${(findcontroler.genresModel.value.result?.length ?? 0)}");

                    if (findcontroler.loading.value) {
                      return ShimmerUtils.buildFindShimmer(context);
                    } else {
                      if (findcontroler.genresModel.value.status == 200) {
                        if (findcontroler.genresModel.value.result != null &&
                            (findcontroler.genresModel.value.result?.length ??
                                    0) >
                                0) {
                          return Column(
                            children: [
                              const SizedBox(height: 10),
                              Utils.showBannerAd(context),
                              const SizedBox(height: 12),

                              /* Genres START */
                              Container(
                                width: MediaQuery.of(context).size.width,
                                padding:
                                    const EdgeInsets.only(left: 20, right: 20),
                                alignment: Alignment.centerLeft,
                                child: MyText(
                                  color: white,
                                  text: "explore_category",
                                  textalign: TextAlign.center,
                                  fontsizeNormal: 15,
                                  fontsizeWeb: 16,
                                  fontweight: FontWeight.w600,
                                  multilanguage: true,
                                  maxline: 1,
                                  overflow: TextOverflow.ellipsis,
                                  fontstyle: FontStyle.normal,
                                ),
                              ),
                              const SizedBox(height: 15),
                              AlignedGridView.count(
                                shrinkWrap: true,
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                itemCount: (findcontroler
                                        .genresModel.value.result?.length ??
                                    0),
                                padding:
                                    const EdgeInsets.only(left: 20, right: 20),
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder:
                                    (BuildContext context, int position) {
                                  return Column(
                                    children: [
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        height: 0.9,
                                        color: lightBlack,
                                      ),
                                      InkWell(
                                        borderRadius: BorderRadius.circular(4),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) {
                                                return VideosByID(
                                                  findcontroler
                                                          .genresModel
                                                          .value
                                                          .result?[position]
                                                          .id ??
                                                      0,
                                                  1,
                                                  findcontroler
                                                          .genresModel
                                                          .value
                                                          .result?[position]
                                                          .name ??
                                                      "",
                                                  "ByCategory",
                                                );
                                              },
                                            ),
                                          );
                                        },
                                        child: SizedBox(
                                          height: 47,
                                          width:
                                              MediaQuery.of(context).size.width,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: MyText(
                                                  color: otherColor,
                                                  text: findcontroler
                                                          .genresModel
                                                          .value
                                                          .result?[position]
                                                          .name ??
                                                      "",
                                                  textalign: TextAlign.center,
                                                  fontsizeNormal: 13,
                                                  fontsizeWeb: 14,
                                                  multilanguage: false,
                                                  maxline: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  fontweight: FontWeight.w500,
                                                  fontstyle: FontStyle.normal,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),

                              /* AdMob Banner */
                              const SizedBox(height: 10),
                              Utils.showBannerAd(context),
                              const SizedBox(height: 20),
                            ],
                          );
                        } else {
                          return const SizedBox.shrink();
                        }
                      } else {
                        return const SizedBox.shrink();
                      }
                    }
                  }),
                  const SizedBox(height: 22),
                ],
              ),
            ),
          ),
        ),
      ),
      Utils.buildMusicPanel(context),
    ]);
  }

  Widget searchBox() {
    return Row(
      children: [
        InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: MyImage(
              height: 17,
              width: 17,
              imagePath: "backwith_bg.png",
              fit: BoxFit.contain,
            ),
          ),
        ),
        Expanded(
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: 55,
            margin: const EdgeInsets.fromLTRB(10, 5, 20, 5),
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
            decoration: const BoxDecoration(
              color: textFieldBG,
              // border: Border.all(
              //   color: primaryLight,
              //   width: 0.5,
              // ),
              borderRadius: BorderRadius.all(
                Radius.circular(25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                MyImage(
                  width: 20,
                  height: 20,
                  imagePath: "ic_find.png",
                  color: gray,
                ),
                Expanded(
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height,
                    alignment: Alignment.center,
                    child: TextField(
                      onSubmitted: (value) async {
                        debugPrint("value ====> $value");
                        if (value.isNotEmpty) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return Search(
                                  searchText: value.toString(),
                                );
                              },
                            ),
                          );
                          setState(() {
                            searchController.clear();
                          });
                        }
                      },
                      onChanged: (value) async {},
                      textInputAction: TextInputAction.done,
                      obscureText: false,
                      controller: searchController,
                      keyboardType: TextInputType.text,
                      maxLines: 1,
                      style: const TextStyle(
                        color: white,
                        fontSize: 15,
                        overflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        filled: true,
                        fillColor: textFieldBG,
                        hintStyle: TextStyle(
                          color: gray,
                          fontSize: 15,
                          overflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.w500,
                        ),
                        hintText: searchHint,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
