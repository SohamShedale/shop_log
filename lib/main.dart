import 'package:material_ui/material_ui.dart';

import 'package:shop_log/app/app_dependencies.dart';
import 'package:shop_log/app/routing/app_route_names.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/theme/shop_log_theme.dart';

void main() {
  runApp(const AppDependencies(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShopLog',
      theme: ShopLogTheme.light,
      darkTheme: ShopLogTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: AppRouteNames.today,
      routes: AppRouter.routes,
    );
  }
}
