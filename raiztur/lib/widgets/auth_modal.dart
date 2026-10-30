import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';

class AuthModal extends StatefulWidget {
  final VoidCallback? onAuthSuccess;

  const AuthModal({super.key, this.onAuthSuccess});

  static void show(BuildContext context, {VoidCallback? onAuthSuccess}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AuthModal(onAuthSuccess: onAuthSuccess),
    );
  }

  @override
  State<AuthModal> createState() => _AuthModalState();
}

class _AuthModalState extends State<AuthModal> {
  bool _isLogin = true;
  bool _isLoading = false;
  String? _errorMessage;

  // Controllers
  final _emailPhoneCtrl = TextEditingController(text: 'contato@pousadarecantoverde.com.br');
  final _passwordCtrl = TextEditingController(text: 'raiztur123');
  final _nameCtrl = TextEditingController();
  final _propertyCtrl = TextEditingController();

  @override
  void dispose() {
    _emailPhoneCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _propertyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    Map<String, dynamic> res;

    if (_isLogin) {
      res = await ApiService.login(
        emailOrPhone: _emailPhoneCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );
    } else {
      res = await ApiService.register(
        name: _nameCtrl.text.trim(),
        email: _emailPhoneCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
        propertyName: _propertyCtrl.text.trim().isNotEmpty ? _propertyCtrl.text.trim() : null,
      );
    }

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (res['success'] == true) {
      Navigator.pop(context);
      widget.onAuthSuccess?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isLogin ? 'Bem-vindo(a) ao RaizTur!' : 'Conta criada com sucesso!'),
          backgroundColor: RaizTurTheme.forestGreen,
        ),
      );
    } else {
      setState(() => _errorMessage = res['error']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Logo & Header
            Row(
              children: [
                RaizTurTheme.buildLogo(size: 24),
                const SizedBox(width: 8),
                Text(
                  _isLogin ? 'Acessar Conta' : 'Cadastro de Produtor',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: RaizTurTheme.darkForest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _isLogin
                  ? 'Entre com seu e-mail ou telefone cadastrado'
                  : 'Crie sua conta para solicitar crédito e projetos de IA',
              style: const TextStyle(fontSize: 12, color: RaizTurTheme.textMuted),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Color(0xFF991B1B), fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),

            if (!_isLogin) ...[
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Nome do Produtor / Proprietário',
                  prefixIcon: const Icon(Icons.person_outline, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _propertyCtrl,
                decoration: InputDecoration(
                  labelText: 'Nome da Propriedade (ex: Sítio / Pousada)',
                  prefixIcon: const Icon(Icons.cottage_outlined, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 12),
            ],

            TextField(
              controller: _emailPhoneCtrl,
              decoration: InputDecoration(
                labelText: _isLogin ? 'E-mail ou Telefone' : 'E-mail',
                prefixIcon: const Icon(Icons.email_outlined, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Senha de Acesso',
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RaizTurTheme.forestGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(
                        _isLogin ? 'Entrar no RaizTur' : 'Concluir Cadastro',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _isLogin = !_isLogin;
                    _errorMessage = null;
                  });
                },
                child: Text(
                  _isLogin ? 'Não tem conta? Cadastre-se aqui' : 'Já possui conta? Faça login',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: RaizTurTheme.forestGreen),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

