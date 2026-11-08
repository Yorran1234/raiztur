import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
import '../widgets/flow_ui.dart';
import 'register_screen.dart';

/// Estado da sessão do app (login/logout).
class AppSession {
  static final ValueNotifier<bool> loggedIn = ValueNotifier(false);

  static void enter() => loggedIn.value = true;

  static void logout() {
    ApiService.logout();
    loggedIn.value = false;
  }
}

/// Tela de entrada. Para a demonstração, tocar em "Entrar" já entra no app,
/// mesmo com os campos vazios. Se e-mail e senha forem preenchidos, tenta
/// também entrar na conta do servidor (sem travar se ele estiver fora do ar).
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

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _enter() async {
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    if (user.isNotEmpty && pass.isNotEmpty) {
      setState(() => _loading = true);
      try {
        await ApiService.login(emailOrPhone: user, password: pass).timeout(const Duration(seconds: 4));
      } catch (_) {
        // servidor fora do ar: entra assim mesmo (modo demonstração)
      }
      if (!mounted) return;
      setState(() => _loading = false);
    }
    AppSession.enter();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HubColors.greenEnd,
      body: Stack(
        children: [
          // Fundo: degradê da mata com sol e folhas desenhados
          const Positioned.fill(child: _LoginBackground()),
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
          const SizedBox(height: 4),
          _EnterButton(loading: _loading, onPressed: _loading ? null : _enter),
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

/// Botão "Entrar" em degradê verde com sombra.
class _EnterButton extends StatelessWidget {
  final bool loading;
  final VoidCallback? onPressed;
  const _EnterButton({required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Entrar',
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
                    ? const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white))
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Entrar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, color: Colors.white),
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
class _LoginBackground extends StatelessWidget {
  const _LoginBackground();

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
