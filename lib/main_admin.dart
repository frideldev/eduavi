import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/theme/admin_theme.dart';
import 'core/providers/admin_auth_provider.dart';
import 'core/providers/admin_user_provider.dart';
import 'core/router/admin_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const EduaviAdminApp());
}

class EduaviAdminApp extends StatelessWidget {
  const EduaviAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminAuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminUserProvider()),
      ],
      child: MaterialApp.router(
        title: 'Eduavi Admin Panel',
        theme: AdminTheme.lightTheme,
        routerConfig: AdminRouter.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
