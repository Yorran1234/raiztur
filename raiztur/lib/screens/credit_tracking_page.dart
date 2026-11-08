import 'package:flutter/material.dart';

import '../models/credit_application.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/bank_logo.dart';
import '../widgets/flow_ui.dart';

/// Acompanhamento dos pedidos de crédito enviados.
class CreditTrackingPage extends StatelessWidget {
  const CreditTrackingPage({super.key});

  static void open(BuildContext context) => FlowNav.push(context, id: 'acompanhamento', title: 'Meus pedidos', builder: (_) => const CreditTrackingPage());

  static const _steps = ['Pedido enviado', 'Análise do banco', 'Vistoria na propriedade', 'Dinheiro liberado'];

  // Mesmo mapeamento de status do acompanhamento anterior
  static int stepFor(String status) {
    switch (status) {
      case 'ENVIADA':
        return 1;
      case 'EM_ANALISE':
        return 2;
      case 'DOCS_PENDENTES':
        return 3;
      case 'APROVADA':
      case 'CONTRATADA':
        return 4;
      default:
        return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ValueListenableBuilder<List<CreditApplication>>(
          valueListenable: ProposalNotifier.proposals,
          builder: (context, apps, _) {
            if (apps.isEmpty) {
              return Column(
                children: [
                  _backBar(context),
                  Expanded(
                    child: StatusView(
                      icon: Icons.description_outlined,
                      color: RaizTurTheme.textMuted,
                      title: 'Você ainda não pediu crédito',
                      message: 'Escolha uma linha de crédito, simule as parcelas e envie o pedido. Ele vai aparecer aqui.',
                      actions: [PrimaryButton(label: 'Ver linhas de crédito', icon: Icons.credit_card_rounded, onPressed: () => FlowNav.close(context))],
                    ),
                  ),
                ],
              );
            }
            return FlowStepView(
              activity: 'MEUS PEDIDOS',
              title: 'Seus pedidos de crédito',
              subtitle: 'Veja em que etapa está cada pedido.',
              onBack: () => FlowNav.close(context),
              children: apps.map((a) => _ApplicationCard(app: a, current: stepFor(a.status))).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _backBar(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => FlowNav.close(context),
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('Voltar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          style: TextButton.styleFrom(foregroundColor: RaizTurTheme.forestGreen, minimumSize: const Size(48, 48)),
        ),
      );
}

class _ApplicationCard extends StatelessWidget {
  final CreditApplication app;
  final int current;
  const _ApplicationCard({required this.app, required this.current});

  @override
  Widget build(BuildContext context) {
    return PlainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BankLogo(bankName: app.bankName, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.lineName, style: FlowText.cardTitle),
                    Text('${app.bankName} • ${formatReais(app.requestedAmount)}', style: FlowText.cardText),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Protocolo ${app.protocol}', style: const TextStyle(fontSize: 13.5, color: RaizTurTheme.textMuted)),
          const SizedBox(height: 12),
          ...List.generate(CreditTrackingPage._steps.length, (i) {
            final n = i + 1;
            final done = n < current || (n == current && n == CreditTrackingPage._steps.length);
            final now = n == current && !done;
            final icon = done ? Icons.check_circle_rounded : (now ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded);
            final color = done || now ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted;
            final tag = done ? 'Feito' : (now ? 'Agora' : 'Falta');
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(CreditTrackingPage._steps[i],
                        style: TextStyle(fontSize: 15.5, fontWeight: now ? FontWeight.w800 : FontWeight.w600, color: done || now ? RaizTurTheme.textDark : RaizTurTheme.textMuted)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: now ? RaizTurTheme.amberLight : (done ? RaizTurTheme.mintLight : const Color(0xFFF1F4F2)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(tag, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: now ? const Color(0xFF6B4E00) : color)),
                  ),
                ],
              ),
            );
          }),
          if (current == 2) ...[
            const SizedBox(height: 6),
            const HelpTip('O banco está analisando seu pedido. Você não precisa fazer nada agora.', icon: Icons.schedule_rounded),
          ],
          if (current == 3) ...[
            const SizedBox(height: 6),
            const HelpTip('Crédito pré-aprovado. Para liberar o dinheiro, o banco ainda precisa validar a propriedade (vistoria e documentos).', icon: Icons.fact_check_outlined),
          ],
        ],
      ),
    );
  }
}
