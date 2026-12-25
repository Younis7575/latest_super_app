// import 'package:fuodz/E-School/app/routes.dart';
// import 'package:fuodz/E-School/Controller/appConfigurationCubit.dart';
// import 'package:fuodz/E-School/Controller/authCubit.dart';
// import 'package:fuodz/E-School/Controller/userProfileCubit.dart';
// import 'package:fuodz/E-School/data/repositories/authRepository.dart';
// import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
// import 'package:fuodz/E-School/utils/animationConfiguration.dart';
// import 'package:fuodz/E-School/utils/uiUtils.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({Key? key}) : super(key: key);

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();

// static Route route(RouteSettings routeSettings) {
//   return GetPageRoute(
//     page: () => const SplashScreen(),
//     binding: BindingsBuilder(() {
//       Get.lazyPut<UserProfileController>(
//         () => UserProfileController(AuthRepository()),
//       );
//     }),
//   );
// }

// }

//   class _SplashScreenState extends State<SplashScreen> {
//     @override
//    void initState() {
//     super.initState();
//     Future.delayed(Duration.zero, () {
//       Get.find<AppConfigurationController>().fetchAppConfiguration();
//     });
//   }

//   void navigateToNextScreen() {
//   final authController = Get.find<AuthController>();

//   if (authController.state is Unauthenticated) {
//     Get.offAllNamed(Routes.auth);
//   } else {
//     final isStudent = (authController.state as Authenticated).isStudent;
//     Get.offAllNamed(isStudent ? Routes.home : Routes.parentHome);
//   }
// }


// void fetchAndSetUserProfile() {
//   Future.delayed(Duration.zero, () {
//     Get.find<UserProfileController>().fetchAndSetUserProfile();
//   });
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: BlocConsumer<UserProfileController, UserProfileState>(
//         listener: (context, profileState) {
//           if (profileState is UserProfileFetchSuccess) {
//             navigateToNextScreen();
//           }
//         },
//         builder: (context, profileState) {
//           return BlocConsumer<AppConfigurationController, AppConfigurationController>(
//             listener: (context, appConfigState) {
//               if (appConfigState is AppConfigurationFetchSuccess) {
//                 fetchAndSetUserProfile();
//               }
//             },
//             builder: (context, appConfigState) {
//               if (appConfigState is AppConfigurationFetchFailure) {
//                 return Center(
//                   child: ErrorContainer(
//                     onTapRetry: () {
//                       context
//                           .read<AppConfigurationController>()
//                           .fetchAppConfiguration();
//                     },
//                     errorMessageCode: appConfigState.errorMessage, errorMessage: "error",
//                   ),
//                 );
//               } else if (profileState is UserProfileFetchFailure) {
//                 return Center(
//                   child: ErrorContainer(
//                     onTapRetry: () {
//                       fetchAndSetUserProfile();
//                     },
//                     errorMessageCode: profileState.errorMessage, errorMessage: "error",
//                   ),
//                 );
//               }
//               return Center(
//                 child: Animate(
//                   effects: customItemZoomAppearanceEffects(
//                     delay: const Duration(
//                       milliseconds: 10,
//                     ),
//                     duration: const Duration(
//                       seconds: 1,
//                     ),
//                   ),
//                   child: SvgPicture.asset(
//                     UiUtils.getImagePath("appLogo.svg"),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
