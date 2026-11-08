import 'package:flutter/material.dart';

import '../models/demo_persona.dart';
import '../navigation/app_flows.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import '../widgets/muted_video.dart';

/// Meu plano: como o Pesque Pague Fama está hoje e como fica com o plano
/// Raiztur (EcoPark Fama), com fotos, vídeos sem som, etapas e o crédito.
class FamaPlanScreen extends StatefulWidget {
  const FamaPlanScreen({super.key});

  static void open(BuildContext context) => FlowNav.push(
    context,
    id: 'plano',
    title: 'Meu plano',
    builder: (_) => const FamaPlanScreen(),
  );

  @override
  State<FamaPlanScreen> createState() => _FamaPlanScreenState();
}

class _FamaPlanScreenState extends State<FamaPlanScreen> {
  bool _withPlan = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: FlowStepView(
          activity: 'MEU PLANO',
          title:
              'Do ${DemoPersona.businessToday} ao ${DemoPersona.businessPlan}',
          subtitle: '${DemoPersona.producerName} • ${DemoPersona.place}',
          onBack: () => FlowNav.close(context),
          children: [
            const _PersonaCard(),
            const SizedBox(height: 4),
            _BeforeAfterSwitch(
              withPlan: _withPlan,
              onChanged: (v) => setState(() => _withPlan = v),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: _withPlan
                  ? const _PlanView(key: ValueKey('plano'))
                  : const _TodayView(key: ValueKey('hoje')),
            ),
            const SizedBox(height: 6),
            const _CompareCard(),
            const _StepsCard(),
            const _CreditCard(),
          ],
        ),
      ),
    );
  }
}

/// Foto e dados do Valdecir, com os destaques do plano.
class _PersonaCard extends StatelessWidget {
  const _PersonaCard();

  @override
  Widget build(BuildContext context) {
    return HubPanel(
      color: HubColors.green,
      colorEnd: HubColors.greenEnd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: HubColors.gold, width: 3),
                ),
                child: const CircleAvatar(
                  radius: 34,
                  backgroundImage: AssetImage(DemoPersona.photo),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DemoPersona.producerName,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Dono do ${DemoPersona.businessToday}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      DemoPersona.place,
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: _Chip(
                  icon: Icons.verified_rounded,
                  value: 'R\$ 150 mil',
                  label: 'pré-aprovado',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Chip(
                  icon: Icons.flag_rounded,
                  value:
                      '${DemoPersona.stepsDone} de ${DemoPersona.steps.length}',
                  label: 'etapas prontas',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Chip({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: HubColors.gold, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Botões "Hoje" e "Com o plano".
class _BeforeAfterSwitch extends StatelessWidget {
  final bool withPlan;
  final ValueChanged<bool> onChanged;
  const _BeforeAfterSwitch({required this.withPlan, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget tab(
      String label,
      IconData icon,
      bool selected,
      VoidCallback onTap,
    ) => Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? RaizTurTheme.forestGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: SizedBox(
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected ? Colors.white : RaizTurTheme.forestGreen,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : RaizTurTheme.forestGreen,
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
    );
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: RaizTurTheme.mintLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          tab(
            'Como está hoje',
            Icons.photo_camera_outlined,
            !withPlan,
            () => onChanged(false),
          ),
          const SizedBox(width: 5),
          tab(
            'Com o plano',
            Icons.auto_awesome_rounded,
            withPlan,
            () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

/// Hoje: fotos e vídeos do Pesque Pague Fama.
class _TodayView extends StatelessWidget {
  const _TodayView({super.key});

  @override
  Widget build(BuildContext context) {
    const captions = [
      'Entrada do Fama à noite',
      'Lago iluminado e pérgola',
      'Lagos durante as obras',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Pesque Pague Fama hoje', style: FlowText.cardTitle),
        const SizedBox(height: 4),
        const Text(
          'Lagos de pesca, restaurante de culinária local e a pérgola iluminada para eventos.',
          style: FlowText.body,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 300,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: DemoPersona.todayPhotos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _Photo(
              asset: DemoPersona.todayPhotos[i],
              caption: captions[i],
              width: 200,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            Icon(Icons.videocam_outlined, color: RaizTurTheme.forestGreen),
            SizedBox(width: 8),
            Expanded(child: Text('Vídeos da propriedade', style: FlowText.cardTitle)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: MutedVideo(
                asset: DemoPersona.todayVideos[0],
                poster: DemoPersona.todayPhotos[1],
                caption: 'Passeio à noite',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MutedVideo(
                asset: DemoPersona.todayVideos[1],
                poster: DemoPersona.todayPhotos[0],
                caption: 'Lago e pérgola',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Com o plano: a visão do EcoPark Fama e os produtos novos.
class _PlanView extends StatelessWidget {
  const _PlanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'EcoPark Fama: projeção com o plano',
          style: FlowText.cardTitle,
        ),
        const SizedBox(height: 4),
        const Text(
          'Projeção: a IA cruzou o que o Fama já tem com o que o Valdecir quer construir. É o que se espera com o plano, ainda não é resultado.',
          style: FlowText.body,
        ),
        const SizedBox(height: 12),
        const _Photo(
          asset: DemoPersona.planPhoto,
          caption: 'EcoPark Fama: lagos, quiosques e paisagismo',
          height: 260,
        ),
        const SizedBox(height: 16),
        const Text('Obras previstas no plano', style: FlowText.cardTitle),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(icon: Icons.cottage_outlined, label: 'Chalés'),
            _Tag(icon: Icons.pool_outlined, label: 'Piscinas com toboágua'),
            _Tag(
              icon: Icons.celebration_outlined,
              label: 'Espaço para eventos',
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Produtos turísticos planejados', style: FlowText.cardTitle),
        const SizedBox(height: 8),
        for (final p in DemoPersona.products)
          ChoiceCard(
            icon: p.icon,
            title: p.title,
            description: p.description,
            state: ChoiceState.done,
          ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  final String asset;
  final String caption;
  final double? width;
  final double? height;
  const _Photo({
    required this.asset,
    required this.caption,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: caption,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(asset, fit: BoxFit.cover),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 26, 12, 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Color(0xCC000000)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Text(
                    caption,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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

class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Tag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: RaizTurTheme.amberLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF6B4E00)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xFF6B4E00),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Comparação lado a lado: hoje x com o plano.
class _CompareCard extends StatelessWidget {
  const _CompareCard();

  @override
  Widget build(BuildContext context) {
    return HubWhiteCard(
      icon: Icons.compare_arrows_rounded,
      label: 'HOJE × PROJEÇÃO DO PLANO',
      child: Column(
        children: [
          for (final c in DemoPersona.comparison)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(c.icon, size: 18, color: RaizTurTheme.forestGreen),
                      const SizedBox(width: 6),
                      Text(c.label, style: FlowText.label),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _Side(text: c.today, plan: false)),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 10,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: RaizTurTheme.textMuted,
                        ),
                      ),
                      Expanded(child: _Side(text: c.plan, plan: true)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  final String text;
  final bool plan;
  const _Side({required this.text, required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: plan ? RaizTurTheme.mintLight : const Color(0xFFF4F6F5),
        borderRadius: BorderRadius.circular(12),
        border: plan
            ? Border.all(
                color: RaizTurTheme.forestGreen.withValues(alpha: 0.35),
              )
            : null,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.5,
          height: 1.3,
          fontWeight: plan ? FontWeight.w800 : FontWeight.w600,
          color: plan ? RaizTurTheme.darkForest : RaizTurTheme.textMuted,
        ),
      ),
    );
  }
}

/// As cinco etapas do plano e o andamento de cada uma.
class _StepsCard extends StatelessWidget {
  const _StepsCard();

  @override
  Widget build(BuildContext context) {
    return HubWhiteCard(
      icon: Icons.route_rounded,
      label: 'AS 5 ETAPAS DO PLANO',
      child: Column(
        children: [
          for (var i = 0; i < DemoPersona.steps.length; i++)
            _StepRow(n: i + 1, step: DemoPersona.steps[i]),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int n;
  final PlanStep step;
  const _StepRow({required this.n, required this.step});

  @override
  Widget build(BuildContext context) {
    final done = step.status == PlanStatus.done;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: done ? RaizTurTheme.forestGreen : RaizTurTheme.amberLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              done ? Icons.check_rounded : step.icon,
              color: done ? Colors.white : const Color(0xFF6B4E00),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$n. ${step.title}',
                        style: FlowText.cardTitle,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: done
                            ? RaizTurTheme.mintLight
                            : RaizTurTheme.amberLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        done ? 'Pronto' : 'Em andamento',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: done
                              ? RaizTurTheme.forestGreen
                              : const Color(0xFF6B4E00),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(step.description, style: FlowText.cardText),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Crédito pré-aprovado no Sicredi (ainda falta validar a propriedade).
class _CreditCard extends StatelessWidget {
  const _CreditCard();

  @override
  Widget build(BuildContext context) {
    return HubWhiteCard(
      icon: Icons.account_balance_rounded,
      label: 'CRÉDITO PRÉ-APROVADO',
      accent: HubColors.goldEnd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'R\$ 150 mil',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: RaizTurTheme.darkForest,
              letterSpacing: -1,
            ),
          ),
          const Text(
            'Pré-aprovado no Sicredi, pelo Pronampe, com o plano de negócio no formato do banco. Para liberar o dinheiro, ainda falta a validação da propriedade, que está em reforma.',
            style: FlowText.body,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.asset(
                DemoPersona.creditPhoto,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.2),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Apresentação do plano na agência Sicredi',
            style: FlowText.cardText,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Ver meu pedido de crédito',
            icon: Icons.timeline_rounded,
            onPressed: AppFlows.openTracking,
          ),
        ],
      ),
    );
  }
}
