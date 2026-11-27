import 'package:flutter/material.dart';

import '../screens/explore_page.dart';
import '../screens/explore_detail_page.dart';

class AppRouting {
  static const String exploreDetail = '/explore-detail';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case exploreDetail:
        final nomor = settings.arguments as int;

        return MaterialPageRoute(
          builder: (context) => ExploreDetailPage(
            nomor: nomor,
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (context) => const ExplorePage(),
        );
    }
  }
}
