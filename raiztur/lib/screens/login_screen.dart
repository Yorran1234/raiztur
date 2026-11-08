import 'dart:async';

import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../models/journey.dart';
import '../models/regulation.dart';
import '../navigation/flow_controller.dart';
import '../models/property_profile.dart';
import '../services/api_service.dart';
import '../services/progress_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
import '../widgets/flow_ui.dart';
import 'register_screen.dart';

/// Estado da sessão do app (login/logout).
class AppSession {
  static final ValueNotifier<bool> loggedIn = ValueNotifier(false);

  /// Entra no app: guarda a sessão no aparelho e restaura o progresso
  /// salvo do usuário (trilha, regulamentação, pedidos e quartos).
  static void enter() {
    ApiService.saveSession();
    final id = ApiService.currentUser?['id']?.toString();
    if (id != null) ProgressService.start(id);
    loggedIn.value = true;
  }

  /// Sai da conta e apaga os dados da sessão (diagnóstico, pedidos e
  /// propriedade), para a próxima pessoa começar do zero.
  static void logout() {
    // para de salvar ANTES de limpar a tela (o progresso salvo continua guardado)
    ProgressService.stop();
    ApiService.logout();
    JourneyStore.has.value = {};
    JourneyStore.wants.value = {};
    JourneyStore.diagnosis.value = null;
    JourneyStore.visited.value = {};
    JourneyStore.completed.value = {};
    mockCreditApplications.clear();
    ProposalNotifier.proposals.value = [];
    RegulationStore.activities.value = {};
    RegulationStore.operating.value = null;
    RegulationStore.statuses.value = {};
    RoomStore.byProperty.value = {};
    // fecha os fluxos abertos (produto, crédito, quartos...) e esquece as fotos
    FlowController.instance.clearAll();
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    loggedIn.value = false;
  }
}

/// Tela de entrada: só entra com uma conta criada (e-mail ou celular e
/// senha). Quem não tem conta usa "Criar conta".
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _hidePass = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  /// Só entra com uma conta criada: e-mail (ou celular) e senha certos.
  Future<void> _enter() async {
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (user.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Preencha o e-mail (ou celular) e a senha.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    Map<String, dynamic> res;
    try {
      res = await ApiService.login(emailOrPhone: user, password: pass).timeout(const Duration(seconds: 8));
    } catch (_) {
      res = {'success': false, 'error': 'Não foi possível entrar agora. Confira a internet e tente de novo.'};
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (res['success'] == true) {
      AppSession.enter();
    } else {
      setState(() => _error = (res['error'] as String?) ?? 'E-mail ou senha incorretos.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HubColors.greenEnd,
      body: Stack(
        children: [
          // Fundo: degradê da mata com sol e folhas desenhados
          const Positioned.fill(child: LoginBackground()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.30), blurRadius: 30, offset: const Offset(0, 14))],
                        ),
                        child: RaizTurTheme.buildLogo(size: 104, radius: 28),
                      ),
                      const SizedBox(height: 18),
                      Text('Crédito e turismo rural para o produtor do Cerrado',
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 15.5, height: 1.35, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.88))),
                      const SizedBox(height: 26),
                      _buildCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 40, offset: const Offset(0, 20), spreadRadius: -6),
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Entrar', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest)),
          const SizedBox(height: 4),
          const Text('Que bom ter você de volta!', style: FlowText.subtitle),
          const SizedBox(height: 20),
          _field(controller: _userCtrl, label: 'E-mail ou celular', icon: Icons.person_outline_rounded, keyboard: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _field(
            controller: _passCtrl,
            label: 'Senha',
            icon: Icons.lock_outline_rounded,
            obscure: _hidePass,
            suffix: IconButton(
              tooltip: _hidePass ? 'Mostrar senha' : 'Esconder senha',
              icon: Icon(_hidePass ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: RaizTurTheme.textMuted),
              onPressed: () => setState(() => _hidePass = !_hidePass),
            ),
            onSubmitted: (_) => _enter(),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fale com o suporte do RaizTur para recuperar a senha.'), backgroundColor: RaizTurTheme.forestGreen),
              ),
              style: TextButton.styleFrom(foregroundColor: RaizTurTheme.forestGreen, minimumSize: const Size(48, 44)),
              child: const Text('Esqueci a senha', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
            ),
          ),
          if (_error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: const Color(0xFFFDECEA), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.error_outline_rounded, color: Color(0xFFB3261E), size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(_error!, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFFB3261E)))),
              ]),
            ),
          const SizedBox(height: 4),
          AuthButton(loading: _loading, onPressed: _loading ? null : _enter),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(child: Text('Ainda não tem conta?', style: FlowText.cardText)),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                style: TextButton.styleFrom(foregroundColor: RaizTurTheme.forestGreen, minimumSize: const Size(48, 44)),
                child: const Text('Criar conta', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboard,
    ValueChanged<String>? onSubmitted,
  }) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: w));
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      onSubmitted: onSubmitted,
      textInputAction: onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      style: const TextStyle(fontSize: 16.5, color: RaizTurTheme.textDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 15.5, color: RaizTurTheme.textMuted),
        prefixIcon: Icon(icon, color: RaizTurTheme.forestGreen),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF5F8F6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: border(RaizTurTheme.borderLight, 1.2),
        focusedBorder: border(RaizTurTheme.forestGreen, 2),
      ),
    );
  }
}

/// Botão principal das telas de entrada e cadastro: degradê verde com sombra.
class AuthButton extends StatelessWidget {
  final String label;
  final bool loading;
  final String? loadingLabel;
  final VoidCallback? onPressed;
  const AuthButton({super.key, this.label = 'Entrar', required this.loading, this.loadingLabel, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(colors: [HubColors.green, HubColors.greenEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: HubColors.greenEnd.withValues(alpha: 0.45), blurRadius: 18, offset: const Offset(0, 8), spreadRadius: -4)],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            child: SizedBox(
              height: 58,
              child: Center(
                child: loading
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)),
                        if (loadingLabel != null) ...[
                          const SizedBox(width: 12),
                          Text(loadingLabel!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        ],
                      ])
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white))),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fundo da tela de login: degradê verde da mata, sol dourado e folhas.
class LoginBackground extends StatelessWidget {
  const LoginBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2A9A5A), HubColors.green, HubColors.greenEnd, Color(0xFF062E18)],
          stops: [0, 0.35, 0.75, 1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // sol nascendo
          Positioned(
            top: -90,
            right: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [HubColors.gold.withValues(alpha: 0.55), HubColors.gold.withValues(alpha: 0.0)]),
              ),
            ),
          ),
          // folhas grandes e suaves
          Positioned(left: -40, bottom: 60, child: Transform.rotate(angle: -0.5, child: Icon(Icons.eco_rounded, size: 220, color: Colors.white.withValues(alpha: 0.06)))),
          Positioned(right: -30, bottom: -40, child: Transform.rotate(angle: 0.4, child: Icon(Icons.spa_rounded, size: 200, color: Colors.white.withValues(alpha: 0.05)))),
          Positioned(left: 30, top: 80, child: Icon(Icons.eco_rounded, size: 60, color: Colors.white.withValues(alpha: 0.07))),
        ],
      ),
    );
  }
}
