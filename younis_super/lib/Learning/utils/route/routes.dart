import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Learning/landing_page.dart';
import 'package:fuodz/Learning/new/PartLearn.dart';
import 'package:fuodz/Learning/new/learn_fav.dart';
import 'package:fuodz/Learning/new/main_home_learn.dart';
import 'package:fuodz/Learning/pages/about.dart';
import 'package:fuodz/Learning/pages/explore.dart';
import 'package:fuodz/Learning/pages/explore/quiz.dart';
import 'package:fuodz/Learning/pages/favorite.dart';
import 'package:fuodz/Learning/pages/fruits.dart';
import 'package:fuodz/Learning/pages/home.dart';
import 'package:fuodz/Learning/pages/main_home.dart';
import 'package:fuodz/Learning/pages/modules/animals.dart';
import 'package:fuodz/Learning/pages/modules/numbers.dart';
import 'package:fuodz/Learning/pages/modules/atoz.dart';
import 'package:fuodz/Learning/pages/modules/birds.dart';
import 'package:fuodz/Learning/pages/modules/colours.dart';
import 'package:fuodz/Learning/pages/modules/flowers.dart';
import 'package:fuodz/Learning/pages/modules/occupation.dart';
import 'package:fuodz/Learning/pages/modules/parts.dart';
import 'package:fuodz/Learning/pages/modules/planets.dart';
import 'package:fuodz/Learning/pages/modules/seasons.dart';
import 'package:fuodz/Learning/pages/modules/shapes.dart';
import 'package:fuodz/Learning/utils/route/page_transtion.dart';
import 'package:fuodz/Learning/utils/route/route_constant.dart';

class Routers {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AllRoutesConstant.homeRoute:
        return slidePageRoute(  MyHomePage());
      case AllRoutesConstant.exploreRoute:
        return slidePageRoute(const ExplorePage());
      case AllRoutesConstant.atozRoute:
        return slidePageRoute(const AtoZ());
      case AllRoutesConstant.birdsRoute: 
        return slidePageRoute(BirdsPage());
      case AllRoutesConstant.shapesRoute:
        return slidePageRoute(const ShapesPage());
      case AllRoutesConstant.partsRoute:
        return slidePageRoute(const PartpageNew());
      case AllRoutesConstant.solarRoute:
        return slidePageRoute(PlanetsPage());
      case AllRoutesConstant.animalRoute:
        return slidePageRoute(AnimalsPage());
      case AllRoutesConstant.numberRoute:
        return slidePageRoute(const NumbersPage());
      case AllRoutesConstant.colourRoute:
        return slidePageRoute(const ColoursPage());
      case AllRoutesConstant.aboutRoute:
        return slidePageRoute(const AboutPage());
      case AllRoutesConstant.flowerRoute:
        return slidePageRoute(const FlowerPage());
      case AllRoutesConstant.favoriteRoute:
        return slidePageRoute(const LearnFav());
      case AllRoutesConstant.quizRoute:
        return slidePageRoute(const Quiz());
      case AllRoutesConstant.seasonRoute:
        return slidePageRoute(const SeasonsPage());
      case AllRoutesConstant.occupationRoute:
        return slidePageRoute(OccupationPage());
      case AllRoutesConstant.fruitRoute:
        return slidePageRoute(FruitsPage());
      // case AllRoutesConstant.landingRoute:
      //   return slidePageRoute(const LandingPage());
      case AllRoutesConstant.mainhomeRoute:
        return slidePageRoute(const LearnHomePage());

      default:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(
              child: Text('No route found'),
            ),
          ),
        );
    }
  }
}
