part of 'part_of_import.dart';

// Global key to access HomeScreen state
final GlobalKey<HomeScreenState> homeScreenKey = GlobalKey<HomeScreenState>();

class RouteConfig {
  GoRouter goRouter = GoRouter(
    initialLocation: RouteName.onboardingFirstPage,
    routes: [
      GoRoute(
        name: RouteName.onboardingFirstPage,
        path: RouteName.onboardingFirstPage,
        pageBuilder: (context, state) {
          return const MaterialPage(child: PageOneScreen());
        },
      ),
      GoRoute(
        name: RouteName.onboardingPageTwoScreen,
        path: RouteName.onboardingPageTwoScreen,
        pageBuilder: (context, state) {
          return const MaterialPage(child: PageTwoScreen());
        },
      ),
      GoRoute(
        name: RouteName.homePageScreen,
        path: RouteName.homePageScreen,
        pageBuilder: (context, state) {
          return MaterialPage(
            child: HomeScreen(key: homeScreenKey),
          );
        },
      ),
      GoRoute(
        name: RouteName.photoUploadScreen,
        path: RouteName.photoUploadScreen,
        pageBuilder: (context, state) {
          return MaterialPage(child: UploadPhotoScreen());
        },
      ),
      GoRoute(
        name: RouteName.photoConfirmScreen,
        path: RouteName.photoConfirmScreen,
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          final imagePath = data?["imagePath"] as String? ?? "";
          return MaterialPage(child: ConfirmScreen(imagePath: imagePath));
        },
      ),
      GoRoute(
        name: RouteName.photoProcessingScreen,
        path: RouteName.photoProcessingScreen,
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          final imagePath = data?['imagePath'] as String? ?? "";
          return MaterialPage(
            child: PhotoProccesingScreen(imagePath: imagePath),
          );
        },
      ),
      GoRoute(
        name: RouteName.photoResultScreen,
        path: RouteName.photoResultScreen,
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          final imagePath = data?['imagePath'] as String? ?? "";
          final originalId = data?['originalId'] as String?;
          final originalUrl = data?['originalUrl'] as String?;
          final cartoonId = data?['cartoonId'] as String?;
          final cartoonUrl = data?['cartoonUrl'] as String?;
          return MaterialPage(
            child: PhotoResultScreen(
              imagePath: imagePath,
              originalId: originalId,
              originalUrl: originalUrl,
              cartoonId: cartoonId,
              cartoonUrl: cartoonUrl,
            ),
          );
        },
      ),
      GoRoute(
        name: RouteName.reGenarateImageScreen,
        path: RouteName.reGenarateImageScreen,
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          final imagePath = data?['imagePath'] as String?;
          final originalId = data?['originalId'] as String?;
          final originalUrl = data?['originalUrl'] as String?;
          final cartoons = data?['cartoons'] as List<Map<String, dynamic>>?;
          return MaterialPage(
            child: RegenarateImageResult(
              imagePath: imagePath,
              originalId: originalId,
              originalUrl: originalUrl,
              cartoons: cartoons,
            ),
          );
        },
      ),
    ],
  );
}
