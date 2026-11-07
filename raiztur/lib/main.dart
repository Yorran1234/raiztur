import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_nav.dart';
import 'models/journey.dart';
import 'screens/journey_screen.dart';
import 'screens/tourism_product_builder_screen.dart';
import 'screens/credit_marketplace_screen.dart';
import 'screens/property_management_screen.dart';
import 'screens/tutorials_screen.dart';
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
  const HackaturApp({super.key});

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
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int get _currentIndex => AppNav.tab.value;

  void switchTab(int index) => _select(index);

  void _select(int index) {
    // marca a etapa da jornada como visitada quando o produtor abre a aba
    const visits = {AppNav.credito: 'credito', AppNav.produto: 'produto', AppNav.edutur: 'aprender'};
    final v = visits[index];
    if (v != null) JourneyStore.visit(v);
    AppNav.go(index);
  }

  @override
  void initState() {
    super.initState();
    AppNav.tab.addListener(_onTab);
  }

  @override
  void dispose() {
    AppNav.tab.removeListener(_onTab);
    super.dispose();
  }

  void _onTab() => setState(() {});

  final List<Widget> _screens = const [
    JourneyScreen(),
    CreditMarketplaceScreen(),
    TourismProductBuilderScreen(),
    TutorialsScreen(),
    PropertyManagementScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: RaizTurTheme.borderLight,
              width: 1.0,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 78,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                children: [
                  _buildNavItem(AppNav.inicio, Icons.route_rounded, 'Início'),
                  _buildNavItem(AppNav.credito, Icons.account_balance_wallet_outlined, 'Crédito'),
                  _buildNavItem(AppNav.produto, Icons.auto_awesome_rounded, 'Produto IA'),
                  _buildNavItem(AppNav.edutur, Icons.play_circle_outline_rounded, 'EduTur'),
                  _buildNavItem(AppNav.pousada, Icons.home_outlined, 'Pousada'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? RaizTurTheme.forestGreen : const Color(0xFF55665C);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          selected: isSelected,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _select(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: isSelected ? RaizTurTheme.mintLight : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 28, color: color),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
