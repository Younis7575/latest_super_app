import 'package:fuodz/Learning/utils/route/route_constant.dart';
import 'package:fuodz/Learning/utils/route/routes.dart';
import 'package:fuodz/banking/core/route/route.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:fuodz/widgets/chat/order_chat.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_routes.dart';
import 'package:fuodz/driver/views/pages/notification/notification_details.page.dart';
import 'package:fuodz/driver/views/pages/notification/notifications.page.dart';
import 'package:fuodz/driver/views/pages/profile/change_password.page.dart';
import 'package:fuodz/driver/views/pages/profile/edit_profile.page.dart';
import 'package:fuodz/driver/views/pages/shared/home.page.dart';
import 'package:fuodz/driver/views/pages/wallet/wallet.page.dart';
import 'package:fuodz/client/models/checkout.dart';
import 'package:fuodz/client/models/delivery_address.dart';
import 'package:fuodz/client/models/notification.dart';
import 'package:fuodz/client/models/order.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/client/models/search.dart';
import 'package:fuodz/client/models/vendor.dart';
import 'package:fuodz/vendor/pages/home.page.dart';
import 'package:fuodz/client/views/pages/auth/forgot_password.page.dart';
import 'package:fuodz/client/views/pages/auth/login.page.dart';
import 'package:fuodz/client/views/pages/auth/register.page.dart';
import 'package:fuodz/client/views/pages/checkout/checkout.page.dart';
import 'package:fuodz/client/views/pages/delivery_address/delivery_addresses.page.dart';
import 'package:fuodz/client/views/pages/delivery_address/edit_delivery_addresses.page.dart';
import 'package:fuodz/client/views/pages/delivery_address/new_delivery_addresses.page.dart';
import 'package:fuodz/client/views/pages/favourite/favourites.page.dart';
import 'package:fuodz/client/views/pages/home.page.dart';
import 'package:fuodz/client/views/pages/order/orders_tracking.page.dart';
import 'package:fuodz/client/views/pages/profile/change_password.page.dart';
import 'package:fuodz/client/views/pages/vendor_details/vendor_details.page.dart';
import 'package:fuodz/client/views/pages/notification/notification_details.page.dart';
import 'package:fuodz/client/views/pages/notification/notifications.page.dart';
import 'package:fuodz/client/views/pages/onboarding.page.dart';
import 'package:fuodz/client/views/pages/product/product_details.page.dart';
import 'package:fuodz/client/views/pages/profile/edit_profile.page.dart';
import 'package:fuodz/client/views/pages/search/search.page.dart';
import 'package:fuodz/client/views/pages/wallet/wallet.page.dart';
import 'package:fuodz/client/views/shared/location_fetch.page.dart';

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.welcomeRoute:
      return MaterialPageRoute(builder: (context) => OnboardingPage());

    case AppRoutes.loginRoute:
      return MaterialPageRoute(builder: (context) => LoginPage());
    case AppRoutes.registerRoute:
      return MaterialPageRoute(builder: (context) => RegisterPage());

    case AppRoutes.forgotPasswordRoute:
      return MaterialPageRoute(builder: (context) => ForgotPasswordPage());

    case AppRoutes.homeRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.homeRoute, arguments: Map()),
        builder: (context) => LocationFetchPage(
          child: HomePage(),
        ),
      );

    //SEARCH
    case AppRoutes.search:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.search),
        builder: (context) => SearchPage(search: settings.arguments as Search),
      );

    //Product details
    case AppRoutes.product:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.product),
        builder: (context) =>
            ProductDetailsPage(product: settings.arguments as Product),
      );

    //Vendor details
    case AppRoutes.vendorDetails:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.vendorDetails),
        builder: (context) =>
            VendorDetailsPage(vendor: settings.arguments as Vendor),
      );

    //Checkout page
    case AppRoutes.checkoutRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.checkoutRoute),
        builder: (context) => CheckoutPage(
          checkout: settings.arguments as CheckOut,
        ),
      );

    // //order details page
    // case AppRoutes.orderDetailsRoute:
    //   return MaterialPageRoute(
    //     settings: RouteSettings(name: AppRoutes.orderDetailsRoute),
    //     builder: (context) => OrderDetailsPage(
    //       order: settings.arguments as Order,
    //     ),
    //   );
    // //order tracking page
    case AppRoutes.orderTrackingRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.orderTrackingRoute),
        builder: (context) => OrderTrackingPage(
          order: settings.arguments as Order,
        ),
      );
    //chat page
    case AppRoutes.chatRoute:
      return MaterialPageRoute(
        builder: (context) => OrderChatPage(settings.arguments as ChatEntity),
      );

    //
    case AppRoutes.editProfileRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.editProfileRoute),
        builder: (context) => EditProfilePage(),
      );

    //change password
    case AppRoutes.changePasswordRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.changePasswordRoute),
        builder: (context) => ChangePasswordPage(),
      );

    //Delivery addresses
    case AppRoutes.deliveryAddressesRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.deliveryAddressesRoute),
        builder: (context) => DeliveryAddressesPage(),
      );
    case AppRoutes.newDeliveryAddressesRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.newDeliveryAddressesRoute),
        builder: (context) => NewDeliveryAddressesPage(),
      );
    case AppRoutes.editDeliveryAddressesRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.editDeliveryAddressesRoute),
        builder: (context) => EditDeliveryAddressesPage(
          deliveryAddress: settings.arguments as DeliveryAddress,
        ),
      );

    //wallets
    case AppRoutes.walletRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.walletRoute),
        builder: (context) => WalletPage(),
      );

    //favourites
    case AppRoutes.favouritesRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: AppRoutes.favouritesRoute),
        builder: (context) => FavouritesPage(),
      );

    //profile settings/actions
    case AppRoutes.notificationsRoute:
      return MaterialPageRoute(
        settings:
            RouteSettings(name: AppRoutes.notificationsRoute, arguments: Map()),
        builder: (context) => NotificationsPage(),
      );

    //
    case AppRoutes.notificationDetailsRoute:
      return MaterialPageRoute(
        settings: RouteSettings(
            name: AppRoutes.notificationDetailsRoute, arguments: Map()),
        builder: (context) => NotificationDetailsPage(
          notification: settings.arguments as NotificationModel,
        ),
      );
    case VendorAppRoutes.welcomeRoute:
      return MaterialPageRoute(builder: (context) => OnboardingPage());

    case VendorAppRoutes.loginRoute:
      return MaterialPageRoute(builder: (context) => LoginPage());

    case VendorAppRoutes.forgotPasswordRoute:
      return MaterialPageRoute(builder: (context) => ForgotPasswordPage());

    case VendorAppRoutes.homeRoute:
      return MaterialPageRoute(
        settings:
            RouteSettings(name: VendorAppRoutes.homeRoute, arguments: Map()),
        builder: (context) => VendorHomePage(),
      );

    //order details page
    // case VendorAppRoutes.orderDetailsRoute:
    //   return MaterialPageRoute(
    //     settings: RouteSettings(name: VendorAppRoutes.orderDetailsRoute),
    //     builder: (context) => OrderDetailsPage(
    //       order: settings.arguments as Order,
    //     ),
    // );
    // case VendorAppRoutes.productDetailsRoute:
    //   return MaterialPageRoute(
    //     settings: RouteSettings(name: VendorAppRoutes.productDetailsRoute),
    //     builder: (context) => ProductDetailsPage(
    //       product: settings.arguments as Product,
    //     ),
    //   );
    //chat page
    case VendorAppRoutes.chatRoute:
      return MaterialPageRoute(
        builder: (context) => OrderChatPage(settings.arguments as ChatEntity),
      );

    //
    case VendorAppRoutes.editProfileRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: VendorAppRoutes.editProfileRoute),
        builder: (context) => EditProfilePage(),
      );

    //change password
    case VendorAppRoutes.changePasswordRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: VendorAppRoutes.changePasswordRoute),
        builder: (context) => ChangePasswordPage(),
      );

    //profile settings/actions
    case VendorAppRoutes.notificationsRoute:
      return MaterialPageRoute(
        settings: RouteSettings(
            name: VendorAppRoutes.notificationsRoute, arguments: Map()),
        builder: (context) => NotificationsPage(),
      );

    //
    case VendorAppRoutes.notificationDetailsRoute:
      return MaterialPageRoute(
        settings: RouteSettings(
            name: VendorAppRoutes.notificationDetailsRoute, arguments: Map()),
        builder: (context) => NotificationDetailsPage(
          notification: settings.arguments as NotificationModel,
        ),
      );

    case DriverAppRoutes.homeRoute:
      return MaterialPageRoute(
        settings:
            RouteSettings(name: DriverAppRoutes.homeRoute, arguments: Map()),
        builder: (context) => DriverHomePage(),
        // Directionality(
        //   textDirection: TextDirection.rtl,
        //   child: HomePage(),
        // ),
      );

    //order details page
    // case DriverAppRoutes.orderDetailsRoute:
    //   return MaterialPageRoute(
    //     settings: RouteSettings(name: DriverAppRoutes.orderDetailsRoute),
    //     builder: (context) => DriverOrderDetailsPage(
    //       order: settings.arguments as Order,
    //     ),
    //   );
    //chat page
    case DriverAppRoutes.chatRoute:
      return MaterialPageRoute(
        builder: (context) => OrderChatPage(settings.arguments as ChatEntity),
      );

    //
    case DriverAppRoutes.editProfileRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: DriverAppRoutes.editProfileRoute),
        builder: (context) => DriverEditProfilePage(),
      );
    //change password
    case DriverAppRoutes.changePasswordRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: DriverAppRoutes.changePasswordRoute),
        builder: (context) => DriverChangePasswordPage(),
      );

    //profile settings/actions
    case DriverAppRoutes.notificationsRoute:
      return MaterialPageRoute(
        settings: RouteSettings(
            name: DriverAppRoutes.notificationsRoute, arguments: Map()),
        builder: (context) => DriverNotificationsPage(),
      );

    //wallets
    case DriverAppRoutes.walletRoute:
      return MaterialPageRoute(
        settings: RouteSettings(name: DriverAppRoutes.walletRoute),
        builder: (context) => DriverWalletPage(),
      );

    //
    case DriverAppRoutes.notificationDetailsRoute:
      return MaterialPageRoute(
        settings: RouteSettings(
            name: DriverAppRoutes.notificationDetailsRoute, arguments: Map()),
        builder: (context) => DriverNotificationDetailsPage(
          notification: settings.arguments as NotificationModel,
        ),
      );

    default:
      return _miniAppRoute(settings) ??
          MaterialPageRoute(builder: (context) => OnboardingPage());
  }
}

/// Pages that a mini app opens by name. Their names start with "/", so they
/// never clash with the names above.
Route<dynamic>? _miniAppRoute(RouteSettings settings) {
  for (final page in RouteHelper.routes) {
    if (page.name == settings.name) {
      return GetPageRoute(
        settings: settings,
        page: page.page,
        binding: page.binding,
      );
    }
  }
  if (settings.name == AllRoutesConstant.mainhomeRoute) {
    return Routers.generateRoute(settings);
  }
  return null;
}
