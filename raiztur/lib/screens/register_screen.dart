import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores dos campos
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cpfCnpjCtrl = TextEditingController();
  final _propertyNameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Rio Verde - GO');
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _acceptedTerms = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _cpfCnpjCtrl.dispose();
    _propertyNameCtrl.dispose();
    _cityCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    // Esconde teclado
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_acceptedTerms) {
      setState(() {
        _errorMessage = 'Você precisa aceitar os termos de uso para continuar.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final res = await ApiService.register(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text.trim(),
      phone: _phoneCtrl.text.trim().isNotEmpty ? _phoneCtrl.text.trim() : null,
      cpfCnpj: _cpfCnpjCtrl.text.trim().isNotEmpty ? _cpfCnpjCtrl.text.trim() : null,
      propertyName: _propertyNameCtrl.text.trim().isNotEmpty ? _propertyNameCtrl.text.trim() : null,
      city: _cityCtrl.text.trim().isNotEmpty ? _cityCtrl.text.trim() : null,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (res['success'] == true) {
      final storageName = res['storage'] ?? 'Banco de dados';
      // Diálogo de confirmação com status de gravação no banco
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF5EE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: RaizTurTheme.forestGreen, size: 28),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Conta Criada!',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: RaizTurTheme.darkForest,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Olá, ${_nameCtrl.text.trim().split(" ").first}! Sua conta de produtor foi cadastrada com sucesso.',
                style: const TextStyle(fontSize: 14.5, color: Color(0xFF133625), height: 1.35),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAF8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDFE8E0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.storage_rounded, size: 16, color: RaizTurTheme.forestGreen),
                        const SizedBox(width: 6),
                        Text(
                          'Armazenado em: $storageName',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '• E-mail: ${_emailCtrl.text.trim()}\n'
                      '• Pousada: ${_propertyNameCtrl.text.trim().isNotEmpty ? _propertyNameCtrl.text.trim() : "Propriedade RaizTur"}\n'
                      '• Município: ${_cityCtrl.text.trim()}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF55665C), height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // Fecha diálogo
                  Navigator.pop(context); // Fecha RegisterScreen
                  AppSession.enter(); // Entra no aplicativo
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: RaizTurTheme.forestGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: const Text('Acessar meu App', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _errorMessage = res['error'] ?? 'Ocorreu um erro ao salvar o cadastro.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: RaizTurTheme.darkForest),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Voltar ao Login',
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RaizTurTheme.buildLogo(size: 28, radius: 8),
            const SizedBox(width: 8),
            const Text(
              'raiztur',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: RaizTurTheme.forestGreen,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge de Categoria
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF5EE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'NOVO PRODUTOR RURAL',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.forestGreen,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Título Principal
                    const Text(
                      'Criar sua conta',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: RaizTurTheme.darkForest,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Cadastre sua propriedade e tenha acesso a crédito facilitado, projetos com IA e capacitação turística.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7E74), height: 1.35),
                    ),
                    const SizedBox(height: 22),

                    // Mensagem de Erro
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDE8E8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF8B4B4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded, color: Color(0xFF9B1C1C), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF9B1C1C), fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // SEÇÃO 1: Dados do Produtor
                    _buildSectionHeader('Seus Dados Pessoais', Icons.person_rounded),
                    const SizedBox(height: 12),

                    _buildTextField(
                      controller: _nameCtrl,
                      label: 'Nome completo *',
                      hint: 'Ex: Carlos Andrade',
                      icon: Icons.person_outline_rounded,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Informe seu nome completo';
                        if (!v.trim().contains(' ')) return 'Informe nome e sobrenome';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _emailCtrl,
                      label: 'E-mail *',
                      hint: 'Ex: carlos@pousada.com.br',
                      icon: Icons.email_outlined,
                      keyboard: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Informe seu e-mail';
                        if (!v.contains('@') || !v.contains('.')) return 'Informe um e-mail válido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _phoneCtrl,
                            label: 'WhatsApp / Celular',
                            hint: '(64) 99876-5432',
                            icon: Icons.phone_outlined,
                            keyboard: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _cpfCnpjCtrl,
                            label: 'CPF ou CNPJ',
                            hint: '000.000.000-00',
                            icon: Icons.badge_outlined,
                            keyboard: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // SEÇÃO 2: Dados da Pousada / Propriedade
                    _buildSectionHeader('Sua Propriedade Rural', Icons.cottage_rounded),
                    const SizedBox(height: 12),

                    _buildTextField(
                      controller: _propertyNameCtrl,
                      label: 'Nome da Pousada ou Sítio *',
                      hint: 'Ex: Pousada Recanto Verde',
                      icon: Icons.cottage_outlined,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Informe o nome da propriedade';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _cityCtrl,
                      label: 'Município e Estado *',
                      hint: 'Ex: Rio Verde - GO',
                      icon: Icons.location_on_outlined,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Informe o município e estado';
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // SEÇÃO 3: Senha de Acesso
                    _buildSectionHeader('Segurança de Acesso', Icons.lock_rounded),
                    const SizedBox(height: 12),

                    _buildTextField(
                      controller: _passwordCtrl,
                      label: 'Senha de acesso *',
                      hint: 'Mínimo de 6 dígitos',
                      icon: Icons.lock_outline_rounded,
                      obscure: _hidePassword,
                      suffix: IconButton(
                        icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: RaizTurTheme.textMuted),
                        onPressed: () => setState(() => _hidePassword = !_hidePassword),
                      ),
                      validator: (v) {
                        if (v == null || v.length < 6) return 'A senha deve ter no mínimo 6 caracteres';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    _buildTextField(
                      controller: _confirmPasswordCtrl,
                      label: 'Confirmar senha *',
                      hint: 'Repita sua senha',
                      icon: Icons.lock_reset_rounded,
                      obscure: _hideConfirmPassword,
                      suffix: IconButton(
                        icon: Icon(_hideConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: RaizTurTheme.textMuted),
                        onPressed: () => setState(() => _hideConfirmPassword = !_hideConfirmPassword),
                      ),
                      validator: (v) {
                        if (v != _passwordCtrl.text) return 'As senhas não conferem';
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // Checkbox LGPD / Termos
                    InkWell(
                      onTap: () => setState(() => _acceptedTerms = !_acceptedTerms),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: _acceptedTerms,
                              onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                              activeColor: RaizTurTheme.forestGreen,
                            ),
                            const Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  'Declaro que os dados fornecidos são verídicos e concordo com os Termos de Uso e Política de Privacidade (LGPD) do RaizTur.',
                                  style: TextStyle(fontSize: 12.5, color: Color(0xFF55665C), height: 1.3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Botão Cadastrar
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: RaizTurTheme.forestGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                          disabledBackgroundColor: RaizTurTheme.forestGreen.withValues(alpha: 0.6),
                        ),
                        child: _isLoading
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Salvando no banco de dados...',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Criar Conta & Começar',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Link Já possui conta?
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Já possui uma conta?',
                            style: TextStyle(fontSize: 14, color: Color(0xFF55665C)),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(foregroundColor: RaizTurTheme.forestGreen),
                            child: const Text(
                              'Fazer login',
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: RaizTurTheme.forestGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: RaizTurTheme.darkForest,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      style: const TextStyle(fontSize: 15, color: Color(0xFF133625), fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFA1B0A6), fontWeight: FontWeight.normal),
        labelStyle: const TextStyle(fontSize: 14, color: Color(0xFF6B7E74), fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: RaizTurTheme.forestGreen, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF7FAF8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDFE8E0), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDFE8E0), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: RaizTurTheme.forestGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE02424), width: 1.2),
        ),
      ),
    );
  }
}

