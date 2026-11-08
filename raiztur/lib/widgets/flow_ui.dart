import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';

/// Componentes do padrão "cards + passo a passo" do RaizTur.
///
/// Regras do padrão (usadas em todas as abas):
///  - uma decisão por etapa, em cards grandes (área de toque ≥ 64 px);
///  - tocar num card de escolha única já avança;
///  - escolhas anteriores aparecem resumidas no topo e podem ser alteradas;
///  - todo estado (carregando, vazio, erro, concluído) tem uma tela própria;
///  - informação nunca depende só da cor: sempre há ícone e/ou texto.

class FlowText {
  static const title = TextStyle(fontSize: 20, height: 1.25, fontWeight: FontWeight.w900, color: Color(0xFF133625), letterSpacing: -0.4);
  static const subtitle = TextStyle(fontSize: 13, height: 1.35, color: Color(0xFF6B7E74));
  static const cardTitle = TextStyle(fontSize: 14.5, height: 1.25, fontWeight: FontWeight.w800, color: Color(0xFF133625));
  static const cardText = TextStyle(fontSize: 12, height: 1.3, color: Color(0xFF718078));
  static const label = TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.6, color: Color(0xFF105B2C));
  static const body = TextStyle(fontSize: 13.5, height: 1.4, color: Color(0xFF133625));
}

/// Estado visual de um card de escolha.
enum ChoiceState { normal, selected, done, disabled }

/// Card de opção no mesmo visual dos cards da tela inicial ([HubCard]),
/// só que menor: degradê na cor da funcionalidade (verde ou dourado), ícone em placa de vidro e seta num círculo.
class ChoiceCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String? description;
  final VoidCallback? onTap;
  final ChoiceState state;

  /// true = escolha múltipla (mostra caixa de seleção em vez de seta)
  final bool multi;

  /// Texto curto (ex.: "3 aulas", "2 novas")
  final String? badge;
  final Widget? leading;

  /// Cor do card; se não informada, usa a cor da funcionalidade aberta
  final Color? color;
  final Color? colorEnd;

  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.onTap,
    this.state = ChoiceState.normal,
    this.multi = false,
    this.badge,
    this.leading,
    this.color,
    this.colorEnd,
  });

  /// Par de cores da funcionalidade em que o card está (igual à tela inicial)
  static (Color, Color) colorsOf(BuildContext context) {
    final c = FlowController.instance;
    final entry = FlowEntryScope.maybeOf(context);
    String? id;
    if (entry != null) {
      for (final s in c.sessions.values) {
        if (s.stack.contains(entry)) {
          id = s.id;
          break;
        }
      }
    }
    id ??= c.activeSession;
    switch (id) {
      case 'credito':
        return (HubColors.gold, HubColors.goldEnd);
      default:
        return (HubColors.green, HubColors.greenEnd);
    }
  }

  @override
  State<ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends State<ChoiceCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final selected = w.state == ChoiceState.selected;
    final disabled = w.state == ChoiceState.disabled || w.onTap == null;
    final done = w.state == ChoiceState.done;

    final fallback = ChoiceCard.colorsOf(context);
    final color = w.color ?? fallback.$1;
    final end = w.colorEnd ?? (w.color == null ? fallback.$2 : color);
    final fg = HubColors.onColor(color);
    final light = Color.lerp(color, Colors.white, 0.07)!;
    // contorno de seleção que contrasta com o fundo do card
    final outline = fg == Colors.white && color != HubColors.gold ? HubColors.gold : RaizTurTheme.darkForest;
    final radius = BorderRadius.circular(22);

    Widget indicator;
    if (w.multi) {
      indicator = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? fg : fg.withValues(alpha: 0.14),
          border: Border.all(color: fg.withValues(alpha: selected ? 1 : 0.45), width: 2),
        ),
        child: selected ? Icon(Icons.check_rounded, color: end, size: 20) : null,
      );
    } else if (selected || done) {
      indicator = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(shape: BoxShape.circle, color: fg),
        child: Icon(Icons.check_rounded, color: end, size: 20),
      );
    } else {
      indicator = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(shape: BoxShape.circle, color: fg.withValues(alpha: 0.18), border: Border.all(color: fg.withValues(alpha: 0.25))),
        child: Icon(Icons.arrow_forward_rounded, color: fg, size: 18),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      child: Opacity(
        opacity: disabled ? 0.45 : 1,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AnimatedScale(
            // feedback imediato ao tocar
            scale: _pressed ? 0.97 : 1,
            duration: const Duration(milliseconds: 110),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(colors: [light, color, end], stops: const [0, 0.45, 1], begin: Alignment.topLeft, end: Alignment.bottomRight),
                boxShadow: [
                  BoxShadow(color: end.withValues(alpha: _pressed ? 0.26 : 0.36), blurRadius: _pressed ? 10 : 18, offset: Offset(0, _pressed ? 4 : 8), spreadRadius: -6),
                  BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 4, offset: const Offset(0, 2)),
                ],
              ),
              foregroundDecoration: selected ? BoxDecoration(borderRadius: radius, border: Border.all(color: outline, width: 3)) : null,
              child: ClipRRect(
                borderRadius: radius,
                child: Stack(
                  children: [
                    // brilho de luz no topo
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.white.withValues(alpha: 0.10), Colors.white.withValues(alpha: 0.0)],
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                          ),
                        ),
                      ),
                    ),
                    // círculo de luz (sol) no canto
                    Positioned(
                      top: -40,
                      right: -30,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(colors: [Colors.white.withValues(alpha: 0.14), Colors.white.withValues(alpha: 0.0)]),
                        ),
                      ),
                    ),
                    // filete claro por dentro da borda (acabamento de relevo)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1.2)),
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: radius,
                        splashColor: fg.withValues(alpha: 0.12),
                        highlightColor: fg.withValues(alpha: 0.05),
                        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
                        onTapCancel: () => setState(() => _pressed = false),
                        onTap: disabled
                            ? null
                            : () {
                                setState(() => _pressed = false);
                                w.onTap!();
                              },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 76),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                            child: Row(
                              children: [
                                w.leading ??
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        gradient: LinearGradient(
                                          colors: [fg.withValues(alpha: 0.26), fg.withValues(alpha: 0.10)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        border: Border.all(color: fg.withValues(alpha: 0.28)),
                                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 8, offset: const Offset(0, 3))],
                                      ),
                                      child: Icon(w.icon, color: fg, size: 26),
                                    ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        w.title,
                                        style: TextStyle(
                                          fontSize: 16,
                                          height: 1.2,
                                          fontWeight: FontWeight.w900,
                                          color: fg,
                                          shadows: fg == Colors.white ? [Shadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 6, offset: const Offset(0, 1))] : null,
                                        ),
                                      ),
                                      if (w.description != null && w.description!.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(w.description!, style: TextStyle(fontSize: 13, height: 1.3, fontWeight: FontWeight.w600, color: fg.withValues(alpha: 0.9))),
                                      ],
                                      if (w.badge != null) ...[
                                        const SizedBox(height: 7),
                                        HubBadge(w.badge!, color: fg == Colors.white ? end : RaizTurTheme.darkForest, fontSize: 12),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                indicator,
                              ],
                            ),
                          ),
                        ),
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
}

/// Uma escolha já feita, mostrada de forma compacta no topo do fluxo.
class FlowAnswer {
  final String label;
  final String value;
  final VoidCallback? onEdit;
  const FlowAnswer(this.label, this.value, {this.onEdit});
}

/// Moldura de uma etapa: cabeçalho, progresso, resumo das escolhas,
/// cards da etapa e rodapé com Voltar/Continuar.
class FlowStepView extends StatelessWidget {
  final String activity;
  final int? step;
  final int? totalSteps;
  final String title;
  final String? subtitle;
  final List<FlowAnswer> answers;
  final List<Widget> children;
  final VoidCallback? onBack;
  final String backLabel;
  final String? primaryLabel;
  final IconData primaryIcon;
  final VoidCallback? onPrimary;
  final Widget? help;
  final ScrollController? scrollController;

  const FlowStepView({
    super.key,
    required this.activity,
    required this.title,
    this.step,
    this.totalSteps,
    this.subtitle,
    this.answers = const [],
    this.children = const [],
    this.onBack,
    this.backLabel = 'Voltar',
    this.primaryLabel,
    this.primaryIcon = Icons.arrow_forward_rounded,
    this.onPrimary,
    this.help,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final hasFooter = primaryLabel != null;
    final showTopBar = onBack != null || (step != null && totalSteps != null);

    return Column(
      children: [
        if (showTopBar)
          // sem fundo nem linha: o botão de voltar fica solto no topo da tela,
          // sem parecer uma segunda barra embaixo da barra superior
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                if (onBack != null) ...[
                  InkWell(
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFDFE8E0),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF133625),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (step != null && totalSteps != null) ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              'PASSO $step DE $totalSteps',
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, letterSpacing: 0.6, color: Color(0xFF105B2C)),
                            ),
                            const Spacer(),
                            Text(
                              '${(step! / totalSteps! * 100).round()}% Concluído',
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF718078)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: step! / totalSteps!,
                            minHeight: 6,
                            color: const Color(0xFF105B2C),
                            backgroundColor: const Color(0xFFEAF5EE),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const Spacer(),
                ],
              ],
            ),
          ),
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              if (answers.isNotEmpty) ...[
                AnswerSummary(answers: answers),
                const SizedBox(height: 18),
              ],
              Text(title, style: FlowText.title),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(subtitle!, style: FlowText.subtitle),
              ],
              const SizedBox(height: 18),
              ...children,
              if (help != null) ...[const SizedBox(height: 6), help!],
            ],
          ),
        ),
        if (hasFooter)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: RaizTurTheme.borderLight))),
            child: SafeArea(top: false, child: PrimaryButton(label: primaryLabel!, icon: primaryIcon, onPressed: onPrimary)),
          ),
      ],
    );
  }
}

/// Resumo das escolhas anteriores, no padrão dos cards do app: card branco
/// arredondado, faixa colorida da funcionalidade e "Alterar" em botão-pílula.
/// Tocar em uma linha volta para alterá-la.
class AnswerSummary extends StatelessWidget {
  final List<FlowAnswer> answers;
  const AnswerSummary({super.key, required this.answers});

  @override
  Widget build(BuildContext context) {
    final (color, end) = ChoiceCard.colorsOf(context);
    // tom escuro da funcionalidade, legível sobre o branco
    final accent = color == HubColors.gold ? const Color(0xFF8F5A00) : end;
    final radius = BorderRadius.circular(22);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(color: end.withValues(alpha: 0.16), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -6),
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // faixa de cabeçalho no degradê da funcionalidade
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color.lerp(color, Colors.white, 0.30)!, Color.lerp(color, Colors.white, 0.12)!, Color.lerp(end, Colors.white, 0.08)!],
                  stops: const [0, 0.45, 1],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Builder(builder: (context) {
                // faixa mais clara: texto verde-escuro no dourado, branco no verde
                final fg = Color.lerp(color, Colors.white, 0.12)!.computeLuminance() > 0.4 ? RaizTurTheme.darkForest : Colors.white;
                return Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        color: fg.withValues(alpha: 0.18),
                        border: Border.all(color: fg.withValues(alpha: 0.28)),
                      ),
                      child: Icon(Icons.fact_check_rounded, size: 17, color: fg),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('SUAS ESCOLHAS', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, letterSpacing: 0.8, color: fg)),
                    ),
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
                      child: Text('${answers.length}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: fg == Colors.white ? end : Colors.white)),
                    ),
                  ],
                );
              }),
            ),
            for (var i = 0; i < answers.length; i++) ...[
              if (i > 0) const Divider(height: 1, thickness: 1, indent: 52, color: Color(0xFFEFF3F0)),
              _AnswerRow(answer: answers[i], accent: accent),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  final FlowAnswer answer;
  final Color accent;
  const _AnswerRow({required this.answer, required this.accent});

  @override
  Widget build(BuildContext context) {
    final a = answer;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: a.onEdit,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.6)),
                  child: Icon(Icons.check_rounded, size: 15, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(a.label.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: RaizTurTheme.textMuted)),
                      const SizedBox(height: 1),
                      Text(a.value, style: const TextStyle(fontSize: 15, height: 1.25, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark)),
                    ],
                  ),
                ),
                if (a.onEdit != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: accent.withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_rounded, size: 14, color: accent),
                        const SizedBox(width: 4),
                        Text('Alterar', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accent)),
                      ],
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

/// Troca de etapa dentro de uma tela, com o mesmo deslocamento horizontal
/// da navegação entre telas (ver kForwardEntersFromLeft).
class FlowSwitcher extends StatelessWidget {
  final Object stepKey;
  final bool forward;
  final Widget child;
  const FlowSwitcher({super.key, required this.stepKey, required this.child, this.forward = true});

  @override
  Widget build(BuildContext context) {
    final enterFrom = (forward == kForwardEntersFromLeft) ? -1.0 : 1.0;
    return AnimatedSwitcher(
      duration: kFlowDuration,
      switchInCurve: kFlowCurve,
      switchOutCurve: kFlowCurve,
      transitionBuilder: (child, anim) {
        final incoming = child.key == ValueKey(stepKey);
        // a nova etapa entra por um lado; a anterior sai pelo outro
        final dx = incoming ? enterFrom : -enterFrom;
        return ClipRect(
          child: SlideTransition(position: Tween(begin: Offset(dx, 0), end: Offset.zero).animate(anim), child: child),
        );
      },
      layoutBuilder: (current, previous) => Stack(children: [...previous, if (current != null) current]),
      child: KeyedSubtree(key: ValueKey(stepKey), child: child),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool loading;
  const PrimaryButton({super.key, required this.label, this.icon = Icons.arrow_forward_rounded, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: RaizTurTheme.forestGreen,
        disabledBackgroundColor: const Color(0xFFD5DED8),
        disabledForegroundColor: const Color(0xFF7C8A82),
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: loading
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white))
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800))),
                const SizedBox(width: 8),
                Icon(icon, size: 22),
              ],
            ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const SecondaryButton({super.key, required this.label, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      label: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      style: OutlinedButton.styleFrom(
        foregroundColor: RaizTurTheme.forestGreen,
        minimumSize: const Size.fromHeight(54),
        side: const BorderSide(color: RaizTurTheme.forestGreen, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

/// Dica curta de ajuda no contexto.
class HelpTip extends StatelessWidget {
  final String text;
  final IconData icon;
  const HelpTip(this.text, {super.key, this.icon = Icons.lightbulb_outline_rounded});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: RaizTurTheme.amberLight, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: const Color(0xFF7A5A00)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4, color: Color(0xFF5C4500)))),
        ],
      ),
    );
  }
}

/// Telas de estado: carregando, vazio, erro, concluído.
class StatusView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Color color;
  final bool loading;
  final List<Widget> actions;

  /// true quando a tela de estado aparece dentro de uma lista (sem rolagem própria)
  final bool inline;

  const StatusView({super.key, required this.icon, required this.title, this.message, this.color = RaizTurTheme.forestGreen, this.loading = false, this.actions = const [], this.inline = false});

  const StatusView.loading({super.key, required this.title, this.message})
      : icon = Icons.hourglass_top_rounded,
        color = RaizTurTheme.forestGreen,
        loading = true,
        actions = const [],
        inline = false;

  factory StatusView.error({Key? key, required String message, VoidCallback? onRetry, VoidCallback? onBack}) => StatusView(
        key: key,
        icon: Icons.error_outline_rounded,
        color: const Color(0xFFB3261E),
        title: 'Algo não deu certo',
        message: message,
        actions: [
          if (onRetry != null) PrimaryButton(label: 'Tentar de novo', icon: Icons.refresh_rounded, onPressed: onRetry),
          if (onBack != null) ...[const SizedBox(height: 10), SecondaryButton(label: 'Voltar', icon: Icons.arrow_back_rounded, onPressed: onBack)],
        ],
      );

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: loading
                    ? Padding(padding: const EdgeInsets.all(26), child: CircularProgressIndicator(strokeWidth: 3.5, color: color))
                    : Icon(icon, size: 46, color: color),
              ),
              const SizedBox(height: 20),
              Text(title, textAlign: TextAlign.center, style: FlowText.title),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(message!, textAlign: TextAlign.center, style: FlowText.subtitle),
              ],
              if (actions.isNotEmpty) ...[const SizedBox(height: 24), ...actions],
            ],
          ),
        );
    if (inline) return Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Center(child: content));
    return Center(child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: content));
  }
}

/// Bloco de informação simples (rótulo + valor grande), sem virar painel.
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  /// Cor do texto e do ícone (ex.: branco dentro de um [HubPanel])
  final Color? foreground;
  const InfoRow({super.key, required this.icon, required this.label, required this.value, this.foreground});

  @override
  Widget build(BuildContext context) {
    final fg = foreground;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: fg ?? RaizTurTheme.forestGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 13.5, fontWeight: fg == null ? null : FontWeight.w600, color: fg?.withValues(alpha: 0.85) ?? RaizTurTheme.textMuted)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: fg ?? RaizTurTheme.textDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cartão branco simples, compacto e autêntico com borda e sombra suave
class PlainCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const PlainCard({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDFE8E0), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Formata reais: 12500 -> "R$ 12.500"
String formatReais(num value, {bool cents = false}) {
  final fixed = value.toStringAsFixed(cents ? 2 : 0);
  final parts = fixed.split('.');
  final intPart = parts[0].replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  return cents ? 'R\$ $intPart,${parts[1]}' : 'R\$ $intPart';
}

/// Caminho percorrido: "Início › Crédito › Pedir crédito". Tocar volta até ali.
class FlowBreadcrumb extends StatelessWidget {
  const FlowBreadcrumb({super.key});

  @override
  Widget build(BuildContext context) {
    final entry = FlowEntryScope.maybeOf(context);
    final c = FlowController.instance;
    final session = c.current;
    if (entry == null || session == null) return const SizedBox.shrink();
    final index = session.stack.indexOf(entry);
    if (index < 0) return const SizedBox.shrink();

    final crumbs = <(String, VoidCallback?)>[
      ('Início', c.goHome),
      for (var i = 0; i <= index; i++) (i == 0 ? session.title : session.stack[i].title, i == index ? null : () => c.popTo(i)),
    ];
    const sep = Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Icon(Icons.chevron_right_rounded, size: 16, color: RaizTurTheme.textMuted));

    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < crumbs.length; i++) ...[
            if (i > 0) sep,
            crumbs[i].$2 == null
                ? Text(crumbs[i].$1, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark))
                : InkWell(
                    onTap: crumbs[i].$2,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                      child: Text(crumbs[i].$1,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: RaizTurTheme.forestGreen, decoration: TextDecoration.underline)),
                    ),
                  ),
          ],
        ],
      ),
    );
  }
}

/// Cores dos cards de funcionalidade, tiradas da marca RaizTur:
/// só os tons da logo: verde floresta, dourado do sol ("tur") e um verde-musgo
/// que fica entre os dois. Cada par vai do tom principal ao mais escuro.
class HubColors {
  static const green = Color(0xFF1F9152);
  static const greenEnd = Color(0xFF0A4526);
  static const gold = Color(0xFFF5A623);
  static const goldEnd = Color(0xFFD9730B);
  static const moss = Color(0xFF5E8F2A);
  static const mossEnd = Color(0xFF2B5212);

  /// Texto e ícones sobre um fundo da marca: branco, exceto em fundos bem
  /// claros (ex.: amarelo do Banco do Brasil), que levam verde-escuro.
  static Color onColor(Color c) => c.computeLuminance() > 0.6 ? RaizTurTheme.darkForest : Colors.white;
}

/// Selo dos cards (ex.: "Diagnóstico feito", "3 linhas"): pílula branca com
/// bolinha ou ✓ na cor do card. Igual em todos os cards do app.
class HubBadge extends StatelessWidget {
  final String text;
  final Color color;
  final double fontSize;
  const HubBadge(this.text, {super.key, required this.color, this.fontSize = 12.5});

  @override
  Widget build(BuildContext context) {
    final done = text.toLowerCase().contains('feito') || text.contains('✓');
    final label = text.replaceAll('✓', '').trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done)
            Icon(Icons.check_rounded, size: fontSize + 2, color: color)
          else
            Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 5),
          Flexible(child: Text(label, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: color))),
        ],
      ),
    );
  }
}

/// Card grande de cor sólida para escolher uma funcionalidade.
/// O texto fica branco ou verde-escuro conforme o fundo, para ter contraste.
class HubCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final Color? colorEnd;
  final VoidCallback onTap;
  final String? badge;

  /// Altura mínima (a tela inicial calcula para os três cards caberem juntos)
  final double minHeight;

  /// Substitui o ícone (ex.: logo do banco numa placa branca)
  final Widget? leading;

  /// Versão mais compacta (ex.: paradas da trilha da jornada)
  final bool dense;

  /// Contorno de destaque (ex.: próxima etapa da trilha)
  final Color? outline;

  /// Card "vivo" (tela inicial): reflexo de luz que passa, ícone que flutua
  /// e seta que chama para o toque
  final bool animated;

  /// Defasagem da animação (0 a 1), para os cards não piscarem juntos
  final double animationPhase;
  const HubCard({super.key, required this.icon, required this.title, required this.description, required this.color, this.colorEnd, required this.onTap, this.badge, this.minHeight = 168, this.leading, this.dense = false, this.outline, this.animated = false, this.animationPhase = 0});

  @override
  State<HubCard> createState() => _HubCardState();
}

class _HubCardState extends State<HubCard> with SingleTickerProviderStateMixin {
  bool _pressed = false;
  AnimationController? _anim;

  @override
  void initState() {
    super.initState();
    if (widget.animated) _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 5200));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Movimento contínuo só quando o aparelho não pede "reduzir movimento"
    final a = _anim;
    if (a == null) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      a.stop();
    } else if (!a.isAnimating) {
      a.repeat();
    }
  }

  @override
  void dispose() {
    _anim?.dispose();
    super.dispose();
  }

  /// Momento da animação deste card (0 a 1)
  double get _t => ((_anim?.value ?? 0) + widget.animationPhase) % 1;

  /// Embrulha [child] num movimento contínuo (só se o card for animado)
  Widget _moving(Widget child, Offset Function(double wave) offset) {
    final a = _anim;
    if (a == null) return child;
    return AnimatedBuilder(
      animation: a,
      builder: (context, child) => Transform.translate(offset: offset(math.sin(_t * 2 * math.pi)), child: child),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = HubColors.onColor(widget.color);
    final end = widget.colorEnd ?? widget.color;
    final light = Color.lerp(widget.color, Colors.white, 0.07)!;
    final dense = widget.dense;
    final radius = BorderRadius.circular(dense ? 24 : 28);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: AnimatedScale(
        // feedback imediato ao tocar
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: radius,
            // degradê em três tons: luz no canto de cima, cor, sombra embaixo
            gradient: LinearGradient(colors: [light, widget.color, end], stops: const [0, 0.45, 1], begin: Alignment.topLeft, end: Alignment.bottomRight),
            // sombra colorida longa + sombra curta de contato (efeito de relevo)
            boxShadow: [
              BoxShadow(color: end.withValues(alpha: _pressed ? 0.30 : 0.42), blurRadius: _pressed ? 12 : 26, offset: Offset(0, _pressed ? 5 : 12), spreadRadius: -6),
              BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 4, offset: const Offset(0, 2)),
            ],
          ),
          foregroundDecoration: widget.outline == null ? null : BoxDecoration(borderRadius: radius, border: Border.all(color: widget.outline!, width: 4)),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                // brilho de luz no topo
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.white.withValues(alpha: 0.10), Colors.white.withValues(alpha: 0.0)],
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                      ),
                    ),
                  ),
                ),
                // círculo de luz (sol) no canto
                Positioned(
                  top: dense ? -50 : -70,
                  right: dense ? -40 : -50,
                  child: Container(
                    width: dense ? 130 : 180,
                    height: dense ? 130 : 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [Colors.white.withValues(alpha: 0.14), Colors.white.withValues(alpha: 0.0)]),
                    ),
                  ),
                ),
                // filete claro por dentro da borda (acabamento de relevo)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1.4)),
                    ),
                  ),
                ),
                // reflexo de luz que atravessa o card de tempos em tempos
                if (_anim != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _anim!,
                        builder: (context, _) {
                          final p = (_t / 0.32).clamp(0.0, 1.0);
                          final x = -2.2 + 4.4 * Curves.easeInOut.transform(p);
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(x - 0.9, -1),
                                end: Alignment(x + 0.9, 1),
                                colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.20), Colors.white.withValues(alpha: 0)],
                                stops: const [0.38, 0.5, 0.62],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: radius,
                    splashColor: fg.withValues(alpha: 0.12),
                    highlightColor: fg.withValues(alpha: 0.05),
                    onTapDown: (_) => setState(() => _pressed = true),
                    onTapCancel: () => setState(() => _pressed = false),
                    onTap: () {
                      setState(() => _pressed = false);
                      widget.onTap();
                    },
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: widget.minHeight),
                      child: Padding(
                        padding: EdgeInsets.all(dense ? 16 : 22),
                        child: Row(
                          children: [
                            widget.leading ??
                                _moving(Container(
                                  width: dense ? 56 : 72,
                                  height: dense ? 56 : 72,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(dense ? 16 : 20),
                                    gradient: LinearGradient(
                                      colors: [fg.withValues(alpha: 0.26), fg.withValues(alpha: 0.10)],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    border: Border.all(color: fg.withValues(alpha: 0.28)),
                                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 10, offset: const Offset(0, 4))],
                                  ),
                                  child: Icon(widget.icon, color: fg, size: dense ? 32 : 40),
                                ), (w) => Offset(0, w * 3.5)),
                            SizedBox(width: dense ? 12 : 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(widget.title,
                                      style: TextStyle(
                                        fontSize: dense ? 19 : 23,
                                        height: 1.15,
                                        fontWeight: FontWeight.w900,
                                        color: fg,
                                        shadows: fg == Colors.white ? [Shadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 6, offset: const Offset(0, 1))] : null,
                                      )),
                                  const SizedBox(height: 6),
                                  Text(widget.description, style: TextStyle(fontSize: dense ? 14.5 : 15.5, height: 1.3, fontWeight: FontWeight.w600, color: fg.withValues(alpha: 0.92))),
                                  if (widget.badge != null) ...[
                                    const SizedBox(height: 10),
                                    HubBadge(widget.badge!, color: fg == Colors.white ? end : RaizTurTheme.darkForest, fontSize: dense ? 12.5 : 13),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // seta dentro de um círculo (no card animado, a seta "chama" para o toque)
                            Container(
                              width: dense ? 36 : 44,
                              height: dense ? 36 : 44,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: fg.withValues(alpha: 0.18), border: Border.all(color: fg.withValues(alpha: 0.25))),
                              child: _moving(Icon(Icons.arrow_forward_rounded, color: fg, size: dense ? 20 : 24), (w) => Offset(w.abs() * 3, 0)),
                            ),
                          ],
                        ),
                      ),
                    ),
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

/// Painel de informação no mesmo padrão visual dos cards da tela inicial
/// ([HubCard]): degradê da marca, cantos bem arredondados e sombra suave.
/// Não é tocável; o conteúdo usa [HubPanel.foregroundOf] para ter contraste.
class HubPanel extends StatelessWidget {
  final Color color;
  final Color? colorEnd;
  final Widget child;
  const HubPanel({super.key, required this.color, this.colorEnd, required this.child});

  /// Branco ou verde-escuro, conforme o fundo
  static Color foregroundOf(Color c) => HubColors.onColor(c);

  @override
  Widget build(BuildContext context) {
    final end = colorEnd ?? color;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(colors: [Color.lerp(color, Colors.white, 0.07)!, color, end], stops: const [0, 0.45, 1], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [
            BoxShadow(color: end.withValues(alpha: 0.42), blurRadius: 26, offset: const Offset(0, 12), spreadRadius: -6),
            BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// Card branco no mesmo padrão dos cards da tela inicial ([HubCard]):
/// cantos bem arredondados, sombra suave em relevo, círculo de luz no canto
/// e ícone grande e transparente ao fundo. Usado para mostrar informação.
class HubWhiteCard extends StatelessWidget {
  final IconData icon;
  final String label;

  /// Cor de destaque (ícone e rótulo)
  final Color accent;
  final Widget child;
  const HubWhiteCard({super.key, required this.icon, required this.label, required this.child, this.accent = const Color(0xFF105B2C)});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(26);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border.all(color: const Color(0xFFE6EEE8)),
          boxShadow: [
            BoxShadow(color: const Color(0xFF0B3D1F).withValues(alpha: 0.14), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -6),
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              // círculo de luz no canto, na cor de destaque
              Positioned(
                top: -60,
                right: -45,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [accent.withValues(alpha: 0.10), accent.withValues(alpha: 0.0)]),
                  ),
                ),
              ),
              // faixa fina na cor de destaque, à esquerda
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.55)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: LinearGradient(
                              colors: [accent.withValues(alpha: 0.18), accent.withValues(alpha: 0.07)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: accent.withValues(alpha: 0.20)),
                          ),
                          child: Icon(icon, color: accent, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(label.toUpperCase(),
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.7, color: accent)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    child,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
