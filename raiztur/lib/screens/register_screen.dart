import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart' show HubColors;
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
  final _cityCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _acceptedTerms = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (final c in _tracked) {
      c.removeListener(_refresh);
    }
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
  void initState() {
    super.initState();
    // o progresso no topo acompanha o que já foi preenchido
    for (final c in _tracked) {
      c.addListener(_refresh);
    }
  }

  List<TextEditingController> get _tracked => [_nameCtrl, _emailCtrl, _propertyNameCtrl, _cityCtrl, _passwordCtrl, _confirmPasswordCtrl];

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool get _personalDone => _nameCtrl.text.trim().contains(' ') && _emailCtrl.text.contains('@') && _emailCtrl.text.contains('.');
  bool get _propertyDone => _propertyNameCtrl.text.trim().isNotEmpty && _cityCtrl.text.trim().isNotEmpty;
  bool get _accessDone => _passwordCtrl.text.length >= 6 && _confirmPasswordCtrl.text == _passwordCtrl.text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HubColors.greenEnd,
      body: Stack(
        children: [
          // mesmo fundo da tela de entrada
          const Positioned.fill(child: LoginBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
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
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: HubColors.gold, borderRadius: BorderRadius.circular(20)),
                                child: const Text(
                                  'NOVO PRODUTOR RURAL',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest, letterSpacing: 0.8),
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Título Principal
                              const Text(
                                'Criar sua conta',
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Cadastre sua propriedade e tenha acesso a crédito facilitado, projetos com IA e capacitação turística.',
                                style: TextStyle(fontSize: 14.5, color: Colors.white.withValues(alpha: 0.88), height: 1.4, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 18),
                              _buildProgress(),
                              const SizedBox(height: 18),

                              // Mensagem de Erro
                              if (_errorMessage != null)
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  margin: const EdgeInsets.only(bottom: 14),
                                  decoration: BoxDecoration(color: const Color(0xFFFDECEA), borderRadius: BorderRadius.circular(14)),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.error_outline_rounded, color: Color(0xFFB3261E), size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(_errorMessage!, style: const TextStyle(fontSize: 14, color: Color(0xFFB3261E), fontWeight: FontWeight.w700)),
                                      ),
                                    ],
                                  ),
                                ),

                              // SEÇÃO 1: Dados do Produtor
                              _sectionCard(
                                number: 1,
                                title: 'Seus Dados Pessoais',
                                icon: Icons.person_rounded,
                                done: _personalDone,
                                children: [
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
                                  // lado a lado em telas largas; um embaixo do outro no celular
                                  LayoutBuilder(builder: (context, box) {
                                    final phone = _buildTextField(
                                      controller: _phoneCtrl,
                                      label: 'WhatsApp / Celular',
                                      hint: '(64) 99876-5432',
                                      icon: Icons.phone_outlined,
                                      keyboard: TextInputType.phone,
                                    );
                                    final doc = _buildTextField(
                                      controller: _cpfCnpjCtrl,
                                      label: 'CPF ou CNPJ',
                                      hint: '000.000.000-00',
                                      icon: Icons.badge_outlined,
                                      keyboard: TextInputType.number,
                                    );
                                    if (box.maxWidth < 420) {
                                      return Column(children: [phone, const SizedBox(height: 14), doc]);
                                    }
                                    return Row(children: [Expanded(child: phone), const SizedBox(width: 12), Expanded(child: doc)]);
                                  }),
                                ],
                              ),

                              // SEÇÃO 2: Dados da Pousada / Propriedade
                              _sectionCard(
                                number: 2,
                                title: 'Sua Propriedade Rural',
                                icon: Icons.cottage_rounded,
                                done: _propertyDone,
                                children: [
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
                                ],
                              ),

                              // SEÇÃO 3: Senha de Acesso
                              _sectionCard(
                                number: 3,
                                title: 'Segurança de Acesso',
                                icon: Icons.lock_rounded,
                                done: _accessDone,
                                children: [
                                  _buildTextField(
                                    controller: _passwordCtrl,
                                    label: 'Senha de acesso *',
                                    hint: 'Mínimo de 6 dígitos',
                                    icon: Icons.lock_outline_rounded,
                                    obscure: _hidePassword,
                                    suffix: IconButton(
                                      tooltip: _hidePassword ? 'Mostrar senha' : 'Esconder senha',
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
                                      tooltip: _hideConfirmPassword ? 'Mostrar senha' : 'Esconder senha',
                                      icon: Icon(_hideConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: RaizTurTheme.textMuted),
                                      onPressed: () => setState(() => _hideConfirmPassword = !_hideConfirmPassword),
                                    ),
                                    validator: (v) {
                                      if (v != _passwordCtrl.text) return 'As senhas não conferem';
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  // Checkbox LGPD / Termos
                                  Material(
                                    color: const Color(0xFFF5F8F6),
                                    borderRadius: BorderRadius.circular(14),
                                    child: InkWell(
                                      onTap: () => setState(() => _acceptedTerms = !_acceptedTerms),
                                      borderRadius: BorderRadius.circular(14),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(4, 6, 12, 8),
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
                                                padding: EdgeInsets.only(top: 10),
                                                child: Text(
                                                  'Declaro que os dados fornecidos são verídicos e concordo com os Termos de Uso e Política de Privacidade (LGPD) do RaizTur.',
                                                  style: TextStyle(fontSize: 13, color: Color(0xFF55665C), height: 1.35),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 6),
                              // Botão Cadastrar (mesmo botão da tela de entrada)
                              AuthButton(
                                label: 'Criar Conta & Começar',
                                loading: _isLoading,
                                loadingLabel: 'Salvando no banco de dados...',
                                onPressed: _isLoading ? null : _submitRegister,
                              ),
                              const SizedBox(height: 14),

                              // Link Já possui conta?
                              Center(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    Text('Já possui uma conta?', style: TextStyle(fontSize: 14.5, color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w600)),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      style: TextButton.styleFrom(foregroundColor: HubColors.gold, minimumSize: const Size(48, 44)),
                                      child: const Text('Fazer login', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Topo: voltar (redondo, como no app) e a logo da Raiztur.
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          Tooltip(
            message: 'Voltar ao Login',
            child: Material(
              color: Colors.white.withValues(alpha: 0.16),
              shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.35))),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context),
                child: const SizedBox(width: 44, height: 44, child: Icon(Icons.arrow_back_rounded, color: Colors.white)),
              ),
            ),
          ),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: RaizTurTheme.buildLogo(size: 40, radius: 12),
          ),
          const Spacer(),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  /// Etapas do cadastro: cada uma fica marcada quando está preenchida.
  Widget _buildProgress() {
    Widget step(String label, bool done, bool current) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 6,
                decoration: BoxDecoration(
                  color: done ? HubColors.gold : Colors.white.withValues(alpha: current ? 0.55 : 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Row(children: [
                if (done) ...[const Icon(Icons.check_circle_rounded, size: 15, color: HubColors.gold), const SizedBox(width: 4)],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white.withValues(alpha: done || current ? 1 : 0.7)),
                  ),
                ),
              ]),
            ],
          ),
        );
    final current = !_personalDone ? 0 : (!_propertyDone ? 1 : 2);
    return Row(children: [
      step('Seus dados', _personalDone, current == 0),
      const SizedBox(width: 8),
      step('Propriedade', _propertyDone, current == 1),
      const SizedBox(width: 8),
      step('Acesso', _accessDone, current == 2),
    ]);
  }

  /// Cartão branco de uma seção, no padrão dos cards do app.
  Widget _sectionCard({required int number, required String title, required IconData icon, required bool done, required List<Widget> children}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: done ? HubColors.gold : Colors.transparent, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 30, offset: const Offset(0, 14), spreadRadius: -6),
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [HubColors.green, HubColors.greenEnd], begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest, letterSpacing: -0.3)),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: done
                    ? const Icon(Icons.check_circle_rounded, key: ValueKey('ok'), color: RaizTurTheme.forestGreen, size: 26)
                    : Text('$number/3', key: const ValueKey('n'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: RaizTurTheme.textMuted)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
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
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: w));
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      textInputAction: TextInputAction.next,
      style: const TextStyle(fontSize: 16, color: RaizTurTheme.textDark, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFA1B0A6), fontWeight: FontWeight.normal),
        labelStyle: const TextStyle(fontSize: 15, color: RaizTurTheme.textMuted),
        prefixIcon: Icon(icon, color: RaizTurTheme.forestGreen),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFFF5F8F6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: border(RaizTurTheme.borderLight, 1.2),
        focusedBorder: border(RaizTurTheme.forestGreen, 2),
        errorBorder: border(const Color(0xFFE02424), 1.2),
        focusedErrorBorder: border(const Color(0xFFE02424), 2),
      ),
    );
  }
}
