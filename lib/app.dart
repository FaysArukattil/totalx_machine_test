import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/add_user_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/user_list_controller.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'views/auth/login_view.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => UserListController()),
        ChangeNotifierProvider(create: (_) => AddUserController()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const LoginView(),
      ),
    );
  }
}
