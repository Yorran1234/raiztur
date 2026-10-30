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
    _applications = List.from(mockCreditApplications);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              border: Border(bottom: BorderSide(color: RaizTurTheme.borderLight)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.track_changes_rounded, color: RaizTurTheme.forestGreen, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Acompanhamento de Crédito',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: RaizTurTheme.darkForest,
                        ),
                      ),
                      Text(
                        'Status em tempo real das suas propostas aos bancos',
                        style: TextStyle(fontSize: 11, color: RaizTurTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
          ),

          // Lista de Propostas
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _applications.length,
              itemBuilder: (context, index) {
                final app = _applications[index];
                return _buildApplicationCard(app);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationCard(CreditApplication app) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RaizTurTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banco + Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.bankName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: RaizTurTheme.textDark),
                  ),
                  Text(
                    '${app.lineName} • Prot: ${app.protocol}',
                    style: const TextStyle(fontSize: 10.5, color: RaizTurTheme.textMuted),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 8,
                      height: 8,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFD97706)),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      app.statusLabel,
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Valor e Parcela
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: RaizTurTheme.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Valor Solicitado', style: TextStyle(fontSize: 10.5, color: RaizTurTheme.textMuted)),
                    Text(
                      'R\$ ${app.requestedAmount.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: RaizTurTheme.forestGreen),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Condição', style: TextStyle(fontSize: 10.5, color: RaizTurTheme.textMuted)),
                    Text(
                      '${app.installments}x de R\$ ${app.monthlyPayment.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Stepper de Progresso (RF36)
          const Text('Etapas do Processo', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: RaizTurTheme.textDark)),
          const SizedBox(height: 10),
          _buildProgressStepper(app.progressStep),

          const SizedBox(height: 16),

          // Documentos Exigidos pelo Banco (RF37)
          const Text('Documentação da Solicitação', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: RaizTurTheme.textDark)),
          const SizedBox(height: 8),
          ...app.requiredDocuments.map((doc) => _buildDocumentItem(doc)),
        ],
      ),
    );
  }

  Widget _buildProgressStepper(int currentStep) {
    final steps = ['Enviada', 'Análise', 'Aprovada', 'Contratada'];
    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          final stepIndex = index ~/ 2;
          final isCompleted = stepIndex < currentStep;
          return Expanded(
            child: Container(
              height: 2,
              color: isCompleted ? RaizTurTheme.forestGreen : const Color(0xFFE2E8F0),
            ),
          );
        } else {
          final stepIndex = index ~/ 2;
          final isDone = stepIndex < currentStep;
          final isCurrent = stepIndex == currentStep - 1;
          return Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? RaizTurTheme.forestGreen : (isCurrent ? RaizTurTheme.amberGold : const Color(0xFFE2E8F0)),
                ),
                child: Center(
                  child: isDone
                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                      : Text(
                          '${stepIndex + 1}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isCurrent ? Colors.white : const Color(0xFF94A3B8),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[stepIndex],
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                  color: isCurrent ? RaizTurTheme.textDark : RaizTurTheme.textMuted,
                ),
              ),
            ],
          );
        }
      }),
    );
  }

  Widget _buildDocumentItem(ApplicationDocument doc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: doc.isUploaded ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: doc.isUploaded ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A)),
      ),
      child: Row(
        children: [
          Icon(
            doc.isUploaded ? Icons.check_circle : Icons.upload_file_rounded,
            size: 18,
            color: doc.isUploaded ? RaizTurTheme.forestGreen : const Color(0xFFD97706),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.title,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: RaizTurTheme.textDark),
                ),
                Text(
                  doc.isUploaded ? (doc.uploadedFileName ?? 'Arquivo anexado') : 'Pendente de envio',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: doc.isUploaded ? RaizTurTheme.forestGreen : const Color(0xFFB45309),
                  ),
                ),
              ],
            ),
          ),
          if (!doc.isUploaded)
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Documento "${doc.title}" anexado com sucesso!'),
                    backgroundColor: RaizTurTheme.forestGreen,
                  ),
                );
              },
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(50, 26)),
              child: const Text('Anexar', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}

