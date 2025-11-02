import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'config/app_theme.dart';
import 'services/vcard_service.dart';
import 'services/user_profile_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize UserProfileService
  final userProfileService = UserProfileService();
  await userProfileService.initialize();

  runApp(VCardGeneratorApp(userProfileService: userProfileService));
}

class VCardGeneratorApp extends StatelessWidget {
  final UserProfileService userProfileService;

  const VCardGeneratorApp({super.key, required this.userProfileService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VCardService()),
        ChangeNotifierProvider.value(value: userProfileService),
      ],
      child: MaterialApp(
        title: 'SnapCard',
        debugShowCheckedModeBanner: false,

        // Apply premium themes
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,

        home: const HomeScreen(),
      ),
    );
  }
}
