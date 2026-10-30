class CreditApplication {
  final String id;
  final String protocol;
  final String offerId;
  final String bankName;
  final String lineName;
  final double requestedAmount;
  final int installments;
  final double monthlyPayment;
  final String status; // 'ENVIADA', 'EM_ANALISE', 'DOCS_PENDENTES', 'APROVADA', 'CONTRATADA'
  final DateTime createdAt;
  final String purpose;
  final List<ApplicationDocument> requiredDocuments;

  const CreditApplication({
    required this.id,
    required this.protocol,
    required this.offerId,
    required this.bankName,
    required this.lineName,
    required this.requestedAmount,
    required this.installments,
    required this.monthlyPayment,
    required this.status,
    required this.createdAt,
    required this.purpose,
    required this.requiredDocuments,
  });

  String get statusLabel {
    switch (status) {
      case 'ENVIADA':
        return 'Proposta Enviada';
      case 'EM_ANALISE':
        return 'Em Análise pelo Banco';
      case 'DOCS_PENDENTES':
        return 'Documentos Pendentes';
      case 'APROVADA':
        return 'Crédito Aprovado!';
      case 'CONTRATADA':
        return 'Contrato Liberado';
      default:
        return status;
    }
  }

  int get progressStep {
    switch (status) {
      case 'ENVIADA':
        return 1;
      case 'EM_ANALISE':
        return 2;
      case 'DOCS_PENDENTES':
        return 2;
      case 'APROVADA':
        return 3;
      case 'CONTRATADA':
        return 4;
      default:
        return 1;
    }
  }
}

class ApplicationDocument {
  final String title;
  final String description;
  final bool isUploaded;
  final String? uploadedFileName;

  const ApplicationDocument({
    required this.title,
    required this.description,
    this.isUploaded = false,
    this.uploadedFileName,
  });

  ApplicationDocument copyWith({
    String? title,
    String? description,
    bool? isUploaded,
    String? uploadedFileName,
  }) {
    return ApplicationDocument(
      title: title ?? this.title,
      description: description ?? this.description,
      isUploaded: isUploaded ?? this.isUploaded,
      uploadedFileName: uploadedFileName ?? this.uploadedFileName,
    );
  }
}

// Propostas ativas para o usuário acompanhar no MVP
final List<CreditApplication> mockCreditApplications = [
  CreditApplication(
    id: 'app_001',
    protocol: 'SIC-RV-2026-8942',
    offerId: 'sicredi_eco',
    bankName: 'Sicredi Cooperativa',
    lineName: 'EcoCrédito Turismo',
    requestedAmount: 80000.0,
    installments: 60,
    monthlyPayment: 1773.33,
    status: 'EM_ANALISE',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    purpose: 'Retrofit Completo de Chalés e Banheiros',
    requiredDocuments: const [
      ApplicationDocument(
        title: 'Documento Pessoal (RG / CNH)',
        description: 'Documento com foto do produtor rural proponente',
        isUploaded: true,
        uploadedFileName: 'cnh_carlos_andrade.pdf',
      ),
      ApplicationDocument(
        title: 'Comprovante da Propriedade (CAR / ITR)',
        description: 'Cadastro Ambiental Rural ou Escritura/Contrato',
        isUploaded: true,
        uploadedFileName: 'car_recanto_verde_rio_verde.pdf',
      ),
      ApplicationDocument(
        title: 'Dossiê Técnico RaizTur',
        description: 'Plano de negócios, projeto arquitetônico e ROI gerado pela IA',
        isUploaded: true,
        uploadedFileName: 'dossie_executivo_recanto_verde_v1.pdf',
      ),
      ApplicationDocument(
        title: 'CAF / DAP (Declaração de Aptidão)',
        description: 'Cadastro Nacional da Agricultura Familiar (opcional para taxa subsidiada)',
        isUploaded: false,
      ),
    ],
  ),
];

