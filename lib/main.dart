import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/theme/theme.dart';
import 'core/providers/auth_provider.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/auth_wrapper.dart';
import 'features/home/home_screen.dart';
import 'features/learn/learn_screen.dart';
import 'features/resources/resources_screen.dart';
import 'features/experts/experts_screen.dart';
import 'professional_features/professional_home_screen.dart';
import 'professional_features/professional_learn_screen.dart';
import 'professional_features/professional_resources_screen.dart';
import 'professional_features/professional_network_screen.dart';
import 'features/profile/profile_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase con opciones específicas
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configurar la orientación de la pantalla
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configurar la barra de estado
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const EduaviApp());
}

class EduaviApp extends StatelessWidget {
  const EduaviApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'Eduavi Mobile',
        debugShowCheckedModeBanner: false,
        theme: EduaviTheme.lightTheme,
        home: const SplashScreen(),
        routes: {
          '/auth': (context) => const AuthWrapper(),
          '/home': (context) => const HomeScreen(),
          '/learn': (context) => const LearnScreen(),
          '/resources': (context) => const ResourcesScreen(),
          '/experts': (context) => const ExpertsScreen(),
          '/professional': (context) => const ProfessionalHomeScreen(),
          '/professional-learn': (context) => const ProfessionalLearnScreen(),
          '/professional-resources': (context) =>
              const ProfessionalResourcesScreen(),
          '/professional-network': (context) =>
              const ProfessionalAppointmentsScreen(),
          '/profile': (context) => const ProfileScreen(),
        },
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler:
                  const TextScaler.linear(1.0), // Prevenir escalado de texto
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
