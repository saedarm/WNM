import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_edit_screen.dart';
import 'screens/experience_list_screen.dart';
import 'screens/public_feed_screen.dart';
import 'screens/view_experience_screen.dart';
import 'screens/map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const WingsNearMeApp());
}

class WingsNearMeApp extends StatelessWidget {
  const WingsNearMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wings Near Me',
      debugShowCheckedModeBanner: false,
      theme: wingTheme,
      home: const HomeScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const HomeScreen(),
        '/add': (_) => const AddEditScreen(),
        '/my-wings': (_) => const ExperienceListScreen(),
        '/feed': (_) => const PublicFeedScreen(),
        '/map': (_) => const MapScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/edit') {
          return MaterialPageRoute(
            builder: (_) => const AddEditScreen(),
            settings: settings,
          );
        }
        if (settings.name == '/view') {
          return MaterialPageRoute(
            builder: (_) => const ViewExperienceScreen(),
            settings: settings,
          );
        }
        return null;
      },
    );
  }
}
