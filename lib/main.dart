import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'Data/providers/auth_provider.dart';
import 'Data/providers/user_provider.dart';
import 'config/routes/app_routes.dart';
import 'config/theme/app_theme.dart';




void main() {

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MultiProvider(

      providers: [

        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),


        ChangeNotifierProvider(
          create: (_) => UserProvider(),
        ),

      ],

      child: MaterialApp(

        debugShowCheckedModeBanner: false,

        title: 'App Remoto',

        theme: AppTheme.lightTheme,

        initialRoute: AppRoutes.welcome,

        routes: AppRoutes.routes,
      ),
    );
  }
}