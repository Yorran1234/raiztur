import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'navigation/flow_host.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';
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
  /// Conferindo se já existe uma sessão guardada no aparelho
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    if (widget.startLoggedIn) {
      AppSession.loggedIn.value = true;
      _checking = false;
    } else {
      _restore();
    }
  }

  /// Recarregou a página ou reabriu o app: volta para a conta, com o progresso
  Future<void> _restore() async {
    if (!AppSession.loggedIn.value && await ApiService.restoreSession()) {
      AppSession.enter();
    }
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A4A27),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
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
