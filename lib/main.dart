import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf_app/Theme/theme_controller.dart';
import 'package:pdf_app/splash.dart';
import 'package:provider/provider.dart';
import 'package:device_preview/device_preview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 🔒 LOCK PORTRAIT ONLY
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    DevicePreview(
      enabled: true, // keep preview enabled
      builder: (context) => ChangeNotifierProvider(
        create: (_) => ThemeController(),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,

      themeMode: themeController.themeMode,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.grey.shade100,
        primaryColor: themeController.primaryColor,
        colorScheme: ColorScheme.light(
          primary: themeController.primaryColor,
          secondary: themeController.primaryColor,
          surface: Colors.white,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: themeController.primaryColor,
        colorScheme: ColorScheme.dark(
          primary: themeController.primaryColor,
          secondary: themeController.primaryColor,
          surface: Colors.black12,
        ),
        useMaterial3: true,
      ),
      home: const Splash(),
    );
  }
}
