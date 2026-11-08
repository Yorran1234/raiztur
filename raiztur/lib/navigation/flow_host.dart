import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../theme/raiztur_theme.dart';
import 'flow_controller.dart';

/// Desenha a etapa atual do fluxo com transição horizontal da tela inteira.
///
/// Todas as etapas abertas continuam montadas (fora da tela), então os dados
/// preenchidos não se perdem ao voltar, ao ir para o Início ou ao abrir as
/// Configurações.
class FlowHost extends StatefulWidget {
  final Widget home;
  final VoidCallback onProfile;
  const FlowHost({super.key, required this.home, required this.onProfile});

  @override
  State<FlowHost> createState() => _FlowHostState();
}

class _FlowHostState extends State<FlowHost> with SingleTickerProviderStateMixin {
  static const _homeKey = 'home';
  final controller = FlowController.instance;

  late final AnimationController _anim = AnimationController(vsync: this, duration: kFlowDuration, value: 1);
  late final Animation<double> _curve = CurvedAnimation(parent: _anim, curve: kFlowCurve);

  /// Camadas montadas: 'home' ou a FlowEntry de cada etapa
  final List<Object> _layers = [_homeKey];
  Object _current = _homeKey;
  Object? _previous;
  bool _forward = true;
  int _seen = 0;

  @override
  void initState() {
    super.initState();
    controller.addListener(_onChange);
    _anim.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        setState(() {
          _previous = null;
          _prune();
        });
      }
    });
    _sync(animate: false);
  }

  @override
  void dispose() {
    controller.removeListener(_onChange);
    _anim.dispose();
    super.dispose();
  }

  Object get _target => controller.currentEntry ?? _homeKey;

  Set<Object> get _alive => {_homeKey, for (final s in controller.sessions.values) ...s.stack};

  void _onChange() {
    if (controller.transition == _seen) {
      setState(() {});
      return;
    }
    _sync(animate: true);
  }

  void _sync({required bool animate}) {
    _seen = controller.transition;
    for (final e in _alive) {
      if (!_layers.contains(e)) _layers.add(e);
    }
    final target = _target;
    if (target == _current) {
      setState(_prune);
      return;
    }
    setState(() {
      _previous = _current;
      _current = target;
      _forward = controller.lastWasForward;
    });
    if (animate) {
      _anim.forward(from: 0);
    } else {
      _anim.value = 1;
      _previous = null;
    }
  }

  /// Desmonta etapas que saíram da pilha (depois da animação)
  void _prune() {
    final alive = _alive;
    _layers.removeWhere((l) => !alive.contains(l) && l != _current && l != _previous);
  }

  double get _enterFrom => (_forward == kForwardEntersFromLeft) ? -1 : 1;

  /// Estrutura sempre igual para cada camada (só mudam os parâmetros),
  /// para o Flutter nunca recriar a tela e perder o que foi preenchido.
  Widget _layer(Object key) {
    final child = key == _homeKey ? widget.home : FlowEntryScope(entry: key as FlowEntry, child: key.child);
    final isCurrent = key == _current;
    final isPrevious = key == _previous && _anim.isAnimating;
    final visible = isCurrent || isPrevious;

    final Animation<Offset> position = isCurrent
        ? Tween(begin: Offset(_enterFrom, 0), end: Offset.zero).animate(_curve)
        : isPrevious
            ? Tween(begin: Offset.zero, end: Offset(-_enterFrom, 0)).animate(_curve)
            : const AlwaysStoppedAnimation(Offset.zero);

    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: SlideTransition(position: position, child: RepaintBoundary(child: child)),
        ),
      ),
    );
  }

  void _handleSwipe(DragEndDetails d, bool fromLeftEdge) {
    final v = d.primaryVelocity ?? 0;
    if ((fromLeftEdge && v > 250) || (!fromLeftEdge && v < -250)) controller.back();
  }

  @override
  Widget build(BuildContext context) {
    final atHome = controller.activeSession == null;
    final atProfile = controller.activeSession == 'perfil';
    return PopScope(
      canPop: atHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.back();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F8F7),
        // conteúdo passa por trás da barra inferior flutuante
        extendBody: true,
        appBar: FlowTopBar(onHome: controller.goHome, onProfile: widget.onProfile, profileActive: atProfile),
        body: Stack(
          children: [
            Positioned.fill(child: ClipRect(child: Stack(children: [for (final l in _layers) Positioned.fill(key: ObjectKey(l), child: _layer(l))]))),
            // Deslizar a partir da borda volta uma etapa
            if (!atHome) ...[
              Positioned(
                left: 0,
                top: 80,
                bottom: 0,
                width: 22,
                child: GestureDetector(behavior: HitTestBehavior.translucent, onHorizontalDragEnd: (d) => _handleSwipe(d, true)),
              ),
              Positioned(
                right: 0,
                top: 80,
                bottom: 0,
                width: 22,
                child: GestureDetector(behavior: HitTestBehavior.translucent, onHorizontalDragEnd: (d) => _handleSwipe(d, false)),
              ),
            ],
          ],
        ),
        bottomNavigationBar: FlowBottomBar(atHome: atHome, atProfile: atProfile, onHome: controller.goHome, onProfile: widget.onProfile),
      ),
    );
  }
}

/// Barra superior fixa: logo do RaizTur à esquerda e Perfil à direita.
class FlowTopBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onHome;
  final VoidCallback onProfile;
  final bool profileActive;
  const FlowTopBar({super.key, required this.onHome, required this.onProfile, this.profileActive = false});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: RaizTurTheme.borderLight))),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'RaizTur, ir para o Início',
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onHome,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RaizTurTheme.buildLogo(size: 40, radius: 12),
                        const SizedBox(width: 10),
                        const Text.rich(
                          TextSpan(children: [
                            TextSpan(text: 'raiz', style: TextStyle(color: RaizTurTheme.forestGreen)),
                            TextSpan(text: 'tur', style: TextStyle(color: Color(0xFFE09A00))),
                          ]),
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              // Símbolo de Notificação (ao lado esquerdo do Perfil)
              AnimatedBuilder(
                animation: Listenable.merge([
                  ProposalNotifier.proposals,
                  FlowController.instance,
                ]),
                builder: (ctx, _) {
                  final hasProposals = ProposalNotifier.proposals.value.isNotEmpty;
                  final inProgress = FlowController.instance.inProgress;
                  final hasAlerts = hasProposals || inProgress.isNotEmpty;

                  return Tooltip(
                    message: 'Notificações',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => RaizTurTheme.showNotificationBalloon(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFDFE8E0),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              hasAlerts
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_none_rounded,
                              color: const Color(0xFF133625),
                              size: 22,
                            ),
                            if (hasAlerts)
                              Positioned(
                                top: 9,
                                right: 10,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFB511),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: 'Meu perfil',
                child: Semantics(
                  button: true,
                  selected: profileActive,
                  label: 'Meu perfil',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onProfile,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: profileActive ? RaizTurTheme.forestGreen : const Color(0xFFEAF5EE),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        size: 26,
                        color: profileActive ? Colors.white : RaizTurTheme.forestGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Barra inferior com só dois botões: Início e Perfil.
class FlowBottomBar extends StatelessWidget {
  final bool atHome;
  final bool atProfile;
  final VoidCallback onHome;
  final VoidCallback onProfile;
  const FlowBottomBar({super.key, required this.atHome, this.atProfile = false, required this.onHome, required this.onProfile});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        // mais estreita que a tela: sobra espaço nas laterais
        padding: const EdgeInsets.fromLTRB(48, 4, 48, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: RaizTurTheme.borderLight),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 14, offset: const Offset(0, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _BarButton(icon: Icons.home_rounded, label: 'Início', active: atHome, onTap: onHome),
              _BarButton(icon: Icons.person_rounded, label: 'Perfil', active: atProfile, onTap: onProfile),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _BarButton({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: active ? RaizTurTheme.forestGreen : const Color(0xFFD7F0E1), shape: BoxShape.circle),
                child: Icon(icon, size: 26, color: active ? Colors.white : RaizTurTheme.forestGreen),
              ),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
            ],
          ),
        ),
      ),
    );
  }
}
