import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/classroom_controller.dart';
import 'services/notification_service.dart';
import 'pages/auth/login_page.dart';
import 'pages/scheduling_page.dart';
import 'theme/app_colors.dart';
import 'theme/app_text_styles.dart';
import 'theme/app_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (!kIsWeb) {
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: true);
  }
  await Future.delayed(const Duration(milliseconds: 500));
  await NotificationService.instance.init();
  AuthService().authStateChanges.listen((user) {
    if (user != null) {
      ClassroomController.instance.start();
      NotificationService.instance.startForUser(user.uid);
    } else {
      NotificationService.instance.stop();
    }
  });
  runApp(const TasmieeApp());
}

class TasmieeApp extends StatelessWidget {
  const TasmieeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tasmiee',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.cairoTextTheme().copyWith(
          displayLarge: AppTextStyles.pageTitle,
          headlineMedium: AppTextStyles.heading1,
          titleLarge: AppTextStyles.sectionTitle,
          titleMedium: AppTextStyles.cardTitle,
          bodyLarge: AppTextStyles.body,
          bodyMedium: AppTextStyles.subtitle,
          bodySmall: AppTextStyles.bodySmall,
          labelLarge: AppTextStyles.button.copyWith(color: AppColors.onPrimary),
          labelMedium: AppTextStyles.label,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.primaryDark,
          surface: AppColors.surface,
          error: AppColors.error,
        ),
        dividerColor: AppColors.borderLight,
        splashFactory: InkRipple.splashFactory,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: _NeoBrutalPageTransitionsBuilder(),
            TargetPlatform.iOS: _NeoBrutalPageTransitionsBuilder(),
            TargetPlatform.windows: _NeoBrutalPageTransitionsBuilder(),
            TargetPlatform.macOS: _NeoBrutalPageTransitionsBuilder(),
            TargetPlatform.linux: _NeoBrutalPageTransitionsBuilder(),
            TargetPlatform.fuchsia: _NeoBrutalPageTransitionsBuilder(),
          },
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppUI.cardRadius),
            side: const BorderSide(color: AppColors.border, width: AppUI.borderWidth),
          ),
          surfaceTintColor: Colors.transparent,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          showDragHandle: false,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.textPrimary,
          contentTextStyle: const TextStyle(
            color: AppColors.surface,
            fontWeight: FontWeight.w600,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.primary,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: AuthService().authStateChanges,
        builder: (context, snapshot) {
          final user = snapshot.data ?? FirebaseAuth.instance.currentUser;
          if (snapshot.connectionState == ConnectionState.waiting && user == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (user != null) {
            return const SchedulingPage();
          }
          return const LoginPage();
        },
      ),
    );
  }
}

class _NeoBrutalPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NeoBrutalPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    );
  }
}
