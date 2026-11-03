import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/ai_renovation_planner_screen.dart';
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
        fontFamily: 'Roboto',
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
  int _currentIndex = 0;

  void switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  final List<Widget> _screens = const [
    CreditMarketplaceScreen(),
    AiRenovationPlannerScreen(),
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
            height: 84,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Row(
                children: [
                  _buildNavItem(0, Icons.account_balance_wallet_outlined, 'Crédito'),
                  const SizedBox(width: 5),
                  _buildNavItem(1, Icons.auto_awesome_outlined, 'Reforma IA'),
                  const SizedBox(width: 5),
                  _buildNavItem(2, Icons.play_circle_outline_rounded, 'EduTur'),
                  const SizedBox(width: 5),
                  _buildNavItem(3, Icons.home_outlined, 'Pousada'),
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
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _currentIndex = index),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 62,
            decoration: BoxDecoration(
              color: isSelected ? RaizTurTheme.mintLight : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: isSelected
                  ? Border.all(
                      color: RaizTurTheme.forestGreen.withValues(alpha: 0.18),
                      width: 1,
                    )
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: RaizTurTheme.forestGreen.withValues(alpha: 0.10),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isSelected ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                    color: isSelected ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MyPropertyOverviewScreen extends StatelessWidget {
  const _MyPropertyOverviewScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RaizTurTheme.darkForest,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header Curvo com grafismos geométricos
            RaizTurTheme.buildCurvedHeader(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RaizTurTheme.buildLogo(size: 24, isLight: true),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Franqueado',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Minha Propriedade & Turismo',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Monitore o impacto dos investimentos e do fluxo turístico.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Folha de conteúdo branca arredondada (30px)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: RaizTurTheme.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      // Property Card em formato de cápsula arredondada
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: RaizTurTheme.borderLight),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: RaizTurTheme.mintLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.cottage, color: RaizTurTheme.forestGreen, size: 26),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pousada Recanto Verde',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: RaizTurTheme.textDark),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Circuito Ecoturismo • Rede RaizTur',
                                    style: TextStyle(fontSize: 12, color: RaizTurTheme.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Tourism Impact Metrics
                      const Text(
                        'Impacto Turístico Estimado',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: RaizTurTheme.darkForest),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: const [
                          Expanded(
                            child: _MetricCard(
                              title: 'Turistas / Mês',
                              value: '+65% ★',
                              subtitle: 'Após retrofit',
                              icon: Icons.people_alt,
                              color: RaizTurTheme.forestGreen,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: _MetricCard(
                              title: 'Diária Média',
                              value: 'R\$ 380 ★',
                              subtitle: 'Antes: R\$ 190',
                              icon: Icons.monetization_on,
                              color: RaizTurTheme.amberGold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Atalhos Rápidos Visuais (Estilo referência: ícones e cards modernos sem excesso de texto)
                      const Text(
                        'Acesso Rápido',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: RaizTurTheme.darkForest),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _PropertyQuickTile(
                              icon: Icons.account_balance_wallet_rounded,
                              title: 'Crédito',
                              tag: 'Até 100k',
                              onTap: () {
                                context.findAncestorStateOfType<_MainNavigationShellState>()?.switchTab(0);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _PropertyQuickTile(
                              icon: Icons.view_in_ar_rounded,
                              title: 'Reforma IA',
                              tag: '3D Scan',
                              onTap: () {
                                context.findAncestorStateOfType<_MainNavigationShellState>()?.switchTab(1);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _PropertyQuickTile(
                              icon: Icons.play_circle_fill_rounded,
                              title: 'EduTur',
                              tag: 'Aulas',
                              onTap: () {
                                context.findAncestorStateOfType<_MainNavigationShellState>()?.switchTab(2);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyQuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String tag;
  final VoidCallback onTap;

  const _PropertyQuickTile({
    required this.icon,
    required this.title,
    required this.tag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: RaizTurTheme.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: RaizTurTheme.mintLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: RaizTurTheme.forestGreen, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: RaizTurTheme.darkForest,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                tag,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RaizTurTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  title,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: RaizTurTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
