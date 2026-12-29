// UYGULAMANIN BAŞLANGIÇ NOKTASI
// Firebase başlatılır. Kullanıcı giriş yapmışsa ana ekran, yapmamışsa giriş ekranı açılır.
// عربي: من هون بيبلّش التطبيق.
// App entry point: connects to Firebase, then shows the sign-in screen or the
// main tabs, depending on whether a user is signed in.
import 'package:blendin/firebase_options.dart';
import 'package:blendin/screens/auth/auth_screen.dart';
import 'package:blendin/screens/main_navigation.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// main(): ilk çalışan fonksiyon. Önce Firebase'e bağlanır, sonra uygulamayı açar.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const BlendInApp());
}

class BlendInApp extends StatelessWidget {
  const BlendInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BlendIn',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundBlue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundBlue,
          foregroundColor: navy,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        fontFamily: 'Roboto',
      ),
      // GİRİŞ KONTROLÜ: authStateChanges giriş durumunu canlı dinler.
      // Kullanıcı varsa MainNavigation, yoksa AuthScreen gösterilir.
      // عربي: بيقرر أي شاشة تفتح.
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: primaryBlue),
              ),
            );
          }

          if (snapshot.hasData) {
            return const MainNavigation();
          }

          return const AuthScreen();
        },
      ),
    );
  }
}
