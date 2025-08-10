import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'view/splashscreen.dart';
import 'controller/loginstate.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginState()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSizeLimiter(
      child: MaterialApp(
        title: 'HelpLink',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color.fromRGBO(26, 35, 126, 1)),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class AppSizeLimiter extends StatelessWidget {
  final Widget child;

  const AppSizeLimiter({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = 450.0;
        final maxHeight = 1000.0;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: maxHeight,
            ),
            child: child,
          ),
        );
      },
    );
  }
}
