import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/constants/enums.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';
import 'presentation/viewmodels/notification_viewmodel.dart';
import 'presentation/views/auth/landing_screen.dart';
import 'presentation/views/worshiper/main_navigation_screen.dart'; // ✅ CHANGED: Import new navigation wrapper
import 'presentation/views/leader/leader_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const FaithConnectApp());
}

class FaithConnectApp extends StatelessWidget {
  const FaithConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => NotificationViewModel()),
      ],
      child: MaterialApp(
        title: 'FaithConnect',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    // ✅ Show splash for minimum 2 seconds + check auth in background
    final authViewModel = context.read<AuthViewModel>();

    // Run auth check and 2-second timer in parallel
    await Future.wait([
      authViewModel.initialize(), // Check Firebase Auth
      Future.delayed(const Duration(seconds: 2)), // Minimum splash time
    ]);

    // ✅ If user is logged in, start listening to notifications
    if (authViewModel.isAuthenticated && authViewModel.currentUser != null) {
      final notificationViewModel = context.read<NotificationViewModel>();
      notificationViewModel.listenToNotifications(authViewModel.currentUser!.id);
    }

    // ✅ Hide splash and show appropriate screen
    if (mounted) {
      setState(() {
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ SPLASH: Show while checking auth
    if (_isChecking) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group, size: 120, color: Colors.white),
              SizedBox(height: 32),
              Text(
                'FaithConnect',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Connecting Faith Communities',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
              SizedBox(height: 40),
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ✅ AFTER AUTH CHECK: Route based on auth state
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, _) {
        // User is authenticated → route by role
        if (authViewModel.isAuthenticated && authViewModel.currentUser != null) {
          final user = authViewModel.currentUser!;

          if (user.role == UserRole.worshiper) {
            return const MainNavigationScreen(); // ✅ CHANGED: Use navigation wrapper instead of HomeScreen
          } else {
            return const LeaderDashboardScreen();
          }
        }

        // User not authenticated → show landing
        return const LandingScreen();
      },
    );
  }
}
