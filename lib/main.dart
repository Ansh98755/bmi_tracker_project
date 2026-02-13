import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'routes/app_router.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/user/user_bloc.dart';
import 'services/auth_repository.dart';
import 'services/user_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  runApp(const BMITrackerApp());
}

class BMITrackerApp extends StatelessWidget {
  const BMITrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(
            authRepo: AuthRepository(),
            storage: UserStorageService(),
          )..add(const AuthCheckRequested()),
        ),
        BlocProvider(
          create: (_) => UserBloc(storage: UserStorageService()),
        ),
      ],
      child: MaterialApp.router(
        title: 'BMI Tracker',
        theme: appTheme,
        debugShowCheckedModeBanner: false,
        routerConfig: createAppRouter(),
      ),
    );
  }
}
