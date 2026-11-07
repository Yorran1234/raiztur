import 'package:flutter/material.dart';
import '../models/credit_application.dart';
import '../theme/raiztur_theme.dart';

class CreditTrackingModal extends StatefulWidget {
  const CreditTrackingModal({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreditTrackingModal(),
    );
  }

  @override
  State<CreditTrackingModal> createState() => _CreditTrackingModalState();
}

class _CreditTrackingModalState extends State<CreditTrackingModal> {
  late List<CreditApplication> _applications;

  @override
  void initState() {
    super.initState();
    _applications = List.from(ProposalNotifier.proposals.value);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Suas Propostas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: RaizTurTheme.darkForest,
                        letterSpacing: -0.4,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Acompanhe o andamento bancário em tempo real',
                      style: TextStyle(
                        fontSize: 12,
                        color: RaizTurTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: RaizTurTheme.darkForest),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: RaizTurTheme.borderLight),

          // Lista de propostas ou estado vazio
          Expanded(
            child: _applications.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF1F5F2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.description_outlined,
                              size: 40,
                              color: Color(0xFF718078),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Nenhuma proposta em andamento',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF133625),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Simule uma linha de crédito no marketplace e solicite para acompanhar o andamento da análise aqui.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF718078),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _applications.length,
                    itemBuilder: (context, index) {
                      final app = _applications[index];
                      return ProposalTrackingCard(
                        title: 'Acompanhe sua proposta',
                        subtitle: '${app.lineName} • ${app.bankName}',
                        currentStep: _mapStatusToStep(app.status),
                        onDetails: () {},
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  int _mapStatusToStep(String status) {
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
}

// Card de Acompanhamento Idêntico à Imagem enviada pelo usuário
class ProposalTrackingCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int currentStep; // 1: Enviada, 2: Análise Técnica, 3: Vistoria, 4: Liberado
  final VoidCallback onDetails;

  const ProposalTrackingCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.currentStep,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE4EDE6),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Linha Superior: Ícone gráfico + Título + "Ver detalhes ->"
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ícone de Gráfico de Barras em fundo menta claro
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5EE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Icon(
                    Icons.bar_chart_rounded,
                    color: RaizTurTheme.forestGreen,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: RaizTurTheme.darkForest,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7E74),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onDetails,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Ver detalhes',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: RaizTurTheme.forestGreen,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: RaizTurTheme.forestGreen,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Stepper Horizontal de 4 Etapas
          Row(
            children: [
              _buildStepNode(stepNumber: 1, label: '1. Enviada', isDone: currentStep > 1, isCurrent: currentStep == 1),
              _buildStepConnector(isDone: currentStep > 1),
              _buildStepNode(stepNumber: 2, label: '2. Análise Técnica', isDone: currentStep > 2, isCurrent: currentStep == 2),
              _buildStepConnector(isDone: currentStep > 2),
              _buildStepNode(stepNumber: 3, label: '3. Vistoria', isDone: currentStep > 3, isCurrent: currentStep == 3),
              _buildStepConnector(isDone: currentStep > 3),
              _buildStepNode(stepNumber: 4, label: '4. Liberado', isDone: currentStep >= 4, isCurrent: currentStep == 4),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepConnector({required bool isDone}) {
    return Expanded(
      child: Container(
        height: 3,
        color: isDone ? RaizTurTheme.forestGreen : const Color(0xFFE2E8E4),
      ),
    );
  }

  Widget _buildStepNode({
    required int stepNumber,
    required String label,
    required bool isDone,
    required bool isCurrent,
  }) {
    Widget circle;

    if (isDone) {
      // Concluído: Círculo verde floresta com check branco
      circle = Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: RaizTurTheme.forestGreen,
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(Icons.check_rounded, color: Colors.white, size: 18),
        ),
      );
    } else if (isCurrent) {
      // Atual: Borda amarela/dourada com fundo amarelo claro e número
      circle = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF9E6),
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFFFC021),
            width: 2.2,
          ),
        ),
        child: Center(
          child: Text(
            '$stepNumber',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: Color(0xFFB57E00),
            ),
          ),
        ),
      );
    } else {
      // Futuro: Círculo cinza claro com borda sutil
      circle = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFDCE4DF),
            width: 1.8,
          ),
        ),
        child: Center(
          child: Text(
            '$stepNumber',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8A9C92),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        circle,
        const SizedBox(height: 6),
        SizedBox(
          width: 58,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: (isDone || isCurrent) ? FontWeight.w800 : FontWeight.w500,
              color: isCurrent ? RaizTurTheme.darkForest : const Color(0xFF6B7E74),
              letterSpacing: -0.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
