import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../screens/credit_tracking_page.dart';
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
  static const title = TextStyle(fontSize: 23, height: 1.2, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest);
  static const subtitle = TextStyle(fontSize: 15, height: 1.4, color: Color(0xFF55665C));
  static const cardTitle = TextStyle(fontSize: 17, height: 1.25, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest);
  static const cardText = TextStyle(fontSize: 14, height: 1.35, color: Color(0xFF55665C));
  static const label = TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.4, color: RaizTurTheme.forestGreen);
  static const body = TextStyle(fontSize: 15, height: 1.45, color: RaizTurTheme.textDark);
}

/// Estado visual de um card de escolha.
enum ChoiceState { normal, selected, done, disabled }

/// Card grande de decisão: ícone, título, descrição curta e indicador.
class ChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final VoidCallback? onTap;
  final ChoiceState state;

  /// true = escolha múltipla (mostra caixa de seleção em vez de seta)
  final bool multi;

  /// Texto curto à direita (ex.: "3 aulas", "2 novas")
  final String? badge;
  final Widget? leading;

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
  });

  @override
  Widget build(BuildContext context) {
    final selected = state == ChoiceState.selected;
    final disabled = state == ChoiceState.disabled || onTap == null;
    final done = state == ChoiceState.done;

    final border = selected ? RaizTurTheme.forestGreen : RaizTurTheme.borderMedium;
    final bg = selected ? RaizTurTheme.mintLight : Colors.white;

    Widget indicator;
    if (multi) {
      indicator = Icon(selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
          color: selected ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted, size: 28);
    } else if (selected || done) {
      indicator = const Icon(Icons.check_circle_rounded, color: RaizTurTheme.forestGreen, size: 28);
    } else {
      indicator = const Icon(Icons.chevron_right_rounded, color: RaizTurTheme.forestGreen, size: 30);
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      child: Opacity(
        opacity: disabled ? 0.45 : 1,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: border, width: selected ? 2 : 1.2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: disabled ? null : onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 76),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      leading ??
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: selected ? Colors.white : RaizTurTheme.mintLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, color: RaizTurTheme.forestGreen, size: 26),
                          ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(title, style: FlowText.cardTitle),
                            if (description != null && description!.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(description!, style: FlowText.cardText),
                            ],
                            if (badge != null) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(color: RaizTurTheme.amberLight, borderRadius: BorderRadius.circular(10)),
                                child: Text(badge!, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF6B4E00))),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      indicator,
                    ],
                  ),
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
    return Column(
      children: [
        // Cabeçalho fixo: atividade + voltar + progresso
        Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
          decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: RaizTurTheme.borderLight))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (onBack != null)
                    TextButton.icon(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded, size: 22),
                      label: Text(backLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      style: TextButton.styleFrom(foregroundColor: RaizTurTheme.forestGreen, minimumSize: const Size(48, 48)),
                    )
                  else
                    const SizedBox(width: 8),
                  const Spacer(),
                  Flexible(
                    child: Text(activity,
                        maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.right, style: FlowText.label),
                  ),
                ],
              ),
              if (step != null && totalSteps != null) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Row(
                    children: [
                      Text('Passo $step de $totalSteps', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: RaizTurTheme.textMuted)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: step! / totalSteps!,
                            minHeight: 8,
                            color: RaizTurTheme.forestGreen,
                            backgroundColor: RaizTurTheme.mintLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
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

/// Resumo compacto das escolhas anteriores; tocar em uma volta para alterá-la.
class AnswerSummary extends StatelessWidget {
  final List<FlowAnswer> answers;
  const AnswerSummary({super.key, required this.answers});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 6),
      decoration: BoxDecoration(color: const Color(0xFFF6F9F7), borderRadius: BorderRadius.circular(14), border: Border.all(color: RaizTurTheme.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SUAS ESCOLHAS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: RaizTurTheme.textMuted)),
          const SizedBox(height: 4),
          ...answers.map((a) => InkWell(
                onTap: a.onEdit,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      const Icon(Icons.check_rounded, size: 18, color: RaizTurTheme.forestGreen),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(text: '${a.label}: ', style: const TextStyle(color: RaizTurTheme.textMuted)),
                            TextSpan(text: a.value, style: const TextStyle(fontWeight: FontWeight.w800, color: RaizTurTheme.textDark)),
                          ]),
                          style: const TextStyle(fontSize: 14.5),
                        ),
                      ),
                      if (a.onEdit != null)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Text('Alterar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen, decoration: TextDecoration.underline)),
                        ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

/// Troca de etapa com deslocamento horizontal suave (avançar → da direita).
class FlowSwitcher extends StatelessWidget {
  final Object stepKey;
  final bool forward;
  final Widget child;
  const FlowSwitcher({super.key, required this.stepKey, required this.child, this.forward = true});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) {
        final incoming = child.key == ValueKey(stepKey);
        final dx = (incoming ? 1 : -1) * (forward ? 0.12 : -0.12);
        return FadeTransition(
          opacity: anim,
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
  const InfoRow({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: RaizTurTheme.forestGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 13.5, color: RaizTurTheme.textMuted)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cartão branco simples com borda, para agrupar informações.
class PlainCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const PlainCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: RaizTurTheme.borderMedium, width: 1.2)),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Topo das telas iniciais: marca + botão de conta com texto.
class AppHomeHeader extends StatelessWidget {
  final VoidCallback onAccount;
  const AppHomeHeader({super.key, required this.onAccount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
      child: Row(
        children: [
          RaizTurTheme.buildLogo(size: 40, radius: 10),
          const SizedBox(width: 10),
          const Flexible(child: Text.rich(
            TextSpan(children: [
              TextSpan(text: 'raiz', style: TextStyle(color: RaizTurTheme.forestGreen)),
              TextSpan(text: 'tur', style: TextStyle(color: Color(0xFFC98A00))),
            ]),
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -0.5),
            maxLines: 1,
            overflow: TextOverflow.clip,
          )),
          const Spacer(),
          ValueListenableBuilder<List<CreditApplication>>(
            valueListenable: ProposalNotifier.proposals,
            builder: (context, apps, _) => IconButton(
              tooltip: apps.isEmpty ? 'Avisos' : 'Avisos: ${apps.length} pedido(s) de crédito',
              onPressed: () => CreditTrackingPage.open(context),
              iconSize: 28,
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: Badge(
                isLabelVisible: apps.isNotEmpty,
                label: Text('${apps.length}'),
                backgroundColor: const Color(0xFFC98A00),
                child: Icon(apps.isEmpty ? Icons.notifications_none_rounded : Icons.notifications_active_rounded, color: RaizTurTheme.forestGreen),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onAccount,
            icon: const Icon(Icons.account_circle_outlined, size: 26),
            label: Text(MediaQuery.sizeOf(context).width < 420 ? 'Conta' : 'Minha conta', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            style: TextButton.styleFrom(foregroundColor: RaizTurTheme.forestGreen, minimumSize: const Size(48, 48)),
          ),
        ],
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
