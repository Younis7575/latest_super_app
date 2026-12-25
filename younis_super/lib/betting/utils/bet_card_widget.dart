import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/betting/utils/bet_words.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/modules/bet_details_screen/bindings/bet_details_binding.dart';
import 'package:fuodz/betting/app/modules/bet_details_screen/views/bet_details_screen_view.dart';
import 'package:fuodz/betting/app/modules/category_bet_details_screen/bindings/bet_details_binding.dart';
import 'package:fuodz/betting/app/modules/category_bet_details_screen/views/bet_details_screen_view.dart';
import 'package:fuodz/constants/bet_now_button.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/data/models/response/category_match_model.dart'
    as cat;
import 'package:fuodz/betting/app/data/models/response/home_screen_model.dart';
import '../../constants/app_colors.dart';
import '../app/modules/upcoming_bet_details_screen/bindings/bet_details_binding.dart';
import '../app/modules/upcoming_bet_details_screen/views/bet_details_view.dart';

class BetCardWidget extends StatelessWidget {
  const BetCardWidget({Key? key, required this.matches}) : super(key: key);
  final Matches matches;
  @override
  Widget build(BuildContext context) {
    return  Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline( 
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                children: [
                  Image.network(
                    '${matches.imageUrlTeam1 ?? ' '}',
                    height: 60.0,
                    width: 60.0,
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(
                    matches.team1 ?? '',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    matches.cat?.name ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(
                    matches.event?.name ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.circle,
                        color: Colors.redAccent,
                        size: 18.0,
                      ),
                      const SizedBox(
                        width: 4.0,
                      ),
                      Text(
                        timeLeft(matches.startDate, matches.endDate),
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  BetNowButton(
                    text: 'Bet Now',
                    onPressed: () {
                      Get.to(() => const BetDetailsScreenView(),
                          binding: BetDetailsScreenBinding(),
                          arguments: [matches]);
                    },
                  )
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Image.network(
                    matches.imageUrlTeam2 ?? '',
                    height: 60.0,
                    width: 60.0,
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(
                    matches.team2 ?? '',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UpComingBetCardWidget extends StatelessWidget {
  const UpComingBetCardWidget({Key? key, required this.matches})
      : super(key: key);
  final UpComMatche matches;
  @override
  Widget build(BuildContext context) {
    return  Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline( 
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                children: [
                  Image.network(
                    matches.imageUrlTeam1 ?? '',
                    height: 60.0,
                    width: 60.0,
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(
                    matches.team1 ?? '',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    matches.cat?.name ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(
                    matches.event?.name ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.circle,
                        color: Colors.redAccent,
                        size: 18.0,
                      ),
                      const SizedBox(
                        width: 4.0,
                      ),
                      Text(
                        timeLeft(matches.startDate, matches.endDate),
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      height: 30,
                      width: 80,
                      child: SuperButton(
                          title: 'Bet Now', 
                          onPressed: () {
                          Get.to(() => const UpComingBetDetailsScreenView(),
                              binding: UpComingBetDetailsScreenBinding(),
                              arguments: [matches]);
                        },
                          ),
                    ),
                  ), 
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Image.network(
                    matches.imageUrlTeam2 ?? '',
                    height: 60.0,
                    width: 60.0,
                  ),
                  const SizedBox(
                    height: 6.0,
                  ),
                  Text(
                    matches.team2 ?? '',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryBetCardWidget extends StatelessWidget {
  const CategoryBetCardWidget(
      {Key? key, required this.matches, required this.isVisible})
      : super(key: key);
  final cat.Matches matches;
  final bool isVisible;
  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isVisible,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CutCard(
          painter: CustomLawyerCard(), 
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Image.network(
                        matches.imageUrlTeam1 ?? '',
                        height: 60.0,
                        width: 60.0,
                      ),
                      const SizedBox(
                        height: 6.0,
                      ),
                      Text(
                        matches.team1 ?? '',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        matches.cat?.name ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                      const SizedBox(
                        height: 6.0,
                      ),
                      Text(
                        matches.event?.name ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                      const SizedBox(
                        height: 6.0,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.circle,
                            color: Colors.redAccent,
                            size: 18.0,
                          ),
                          const SizedBox(
                            width: 4.0,
                          ),
                          Text(
                            timeLeft(matches.startDate, matches.endDate),
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium!.color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 6.0,
                      ),
                      BetNowButton(
                        text: 'Bet Now',
                        onPressed: () {
                          Get.to(() => const CategoryBetDetailsScreenView(),
                              binding: CategoryBetDetailsScreenBinding(),
                              arguments: [matches]);
                        },
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Image.network(
                        matches.imageUrlTeam2 ?? '',
                        height: 60.0,
                        width: 60.0,
                      ),
                      const SizedBox(
                        height: 6.0,
                      ),
                      Text(
                        matches.team2 ?? '',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
