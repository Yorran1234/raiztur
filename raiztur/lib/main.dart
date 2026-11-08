import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/demo_persona.dart';
import 'navigation/flow_host.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'navigation/app_flows.dart';
import 'theme/raiztur_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  // Persona de demonstração: app já preenchido com o caso do Valdecir
  DemoPersona.load();
  runApp(const HackaturApp());
}

class HackaturApp extends StatelessWidget {
  /// true = pula a tela de login (usado nos testes)
  final bool startLoggedIn;
  const HackaturApp({super.key, this.startLoggedIn = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RaizTur - Crédito & Turismo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: RaizTurTheme.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: RaizTurTheme.forestGreen,
          primary: RaizTurTheme.forestGreen,
          secondary: RaizTurTheme.amberGold,
          surface: Colors.white,
        ),
        fontFamily: 'Segoe UI',
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(fontSize: 15.5, color: Colors.white),
        ),
        sliderTheme: const SliderThemeData(trackHeight: 8, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 14)),
        checkboxTheme: CheckboxThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      home: AppGate(startLoggedIn: startLoggedIn),
    );
  }
}

/// Mostra a tela de login até a pessoa entrar; depois, o app.
class AppGate extends StatefulWidget {
  final bool startLoggedIn;
  const AppGate({super.key, this.startLoggedIn = false});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  @override
  void initState() {
    super.initState();
    if (widget.startLoggedIn) AppSession.loggedIn.value = true;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppSession.loggedIn,
      builder: (context, loggedIn, _) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: Tween(begin: 0.97, end: 1.0).animate(anim), child: child),
        ),
        child: loggedIn ? const AppShell(key: ValueKey('app')) : const LoginScreen(key: ValueKey('login')),
      ),
    );
  }
}

/// Casca do app: fluxo de cards com barra inferior de Início e Perfil.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const FlowHost(home: HomeScreen(), onProfile: AppFlows.openPerfil);
  }
}
