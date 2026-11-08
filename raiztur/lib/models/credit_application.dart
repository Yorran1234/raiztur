import 'package:flutter/foundation.dart';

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


  Map<String, dynamic> toJson() => {
        'id': id,
        'protocol': protocol,
        'offerId': offerId,
        'bankName': bankName,
        'lineName': lineName,
        'requestedAmount': requestedAmount,
        'installments': installments,
        'monthlyPayment': monthlyPayment,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'purpose': purpose,
        'requiredDocuments': requiredDocuments.map((d) => d.toJson()).toList(),
      };

  factory CreditApplication.fromJson(Map<String, dynamic> j) => CreditApplication(
        id: j['id']?.toString() ?? '',
        protocol: j['protocol']?.toString() ?? '',
        offerId: j['offerId']?.toString() ?? '',
        bankName: j['bankName']?.toString() ?? '',
        lineName: j['lineName']?.toString() ?? '',
        requestedAmount: (j['requestedAmount'] as num?)?.toDouble() ?? 0,
        installments: (j['installments'] as num?)?.toInt() ?? 0,
        monthlyPayment: (j['monthlyPayment'] as num?)?.toDouble() ?? 0,
        status: j['status']?.toString() ?? 'ENVIADA',
        createdAt: DateTime.tryParse(j['createdAt']?.toString() ?? '') ?? DateTime.now(),
        purpose: j['purpose']?.toString() ?? '',
        requiredDocuments: ((j['requiredDocuments'] as List?) ?? [])
            .whereType<Map>()
            .map((d) => ApplicationDocument.fromJson(d.cast<String, dynamic>()))
            .toList(),
      );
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


  Map<String, dynamic> toJson() => {'title': title, 'description': description, 'isUploaded': isUploaded, 'uploadedFileName': uploadedFileName};

  factory ApplicationDocument.fromJson(Map<String, dynamic> j) => ApplicationDocument(
        title: j['title']?.toString() ?? '',
        description: j['description']?.toString() ?? '',
        isUploaded: j['isUploaded'] == true,
        uploadedFileName: j['uploadedFileName']?.toString(),
      );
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

// Lista de propostas ativas (inicia vazia até o usuário enviar uma proposta)
final List<CreditApplication> mockCreditApplications = [];

// Gerenciador reativo de propostas para notificações em tempo real
class ProposalNotifier {
  static final ValueNotifier<List<CreditApplication>> proposals =
      ValueNotifier<List<CreditApplication>>([]);

  static bool get hasActiveProposals => proposals.value.isNotEmpty;

  static void addProposal({
    required String offerId,
    required String bankName,
    required String lineName,
    required double requestedAmount,
    required int installments,
    required double monthlyPayment,
  }) {
    final randomProtocolNumber = 1000 + (DateTime.now().millisecondsSinceEpoch % 8999);
    final newApp = CreditApplication(
      id: 'app_${DateTime.now().millisecondsSinceEpoch}',
      protocol: 'RAIZ-$randomProtocolNumber',
      offerId: offerId,
      bankName: bankName,
      lineName: lineName,
      requestedAmount: requestedAmount,
      installments: installments,
      monthlyPayment: monthlyPayment,
      status: 'EM_ANALISE',
      createdAt: DateTime.now(),
      purpose: 'Retrofit e modernização da propriedade rural',
      requiredDocuments: const [
        ApplicationDocument(
          title: 'Documento Pessoal (RG / CNH)',
          description: 'Documento com foto do produtor rural proponente',
          isUploaded: true,
          uploadedFileName: 'documento_titular.pdf',
        ),
        ApplicationDocument(
          title: 'Dossiê Técnico RaizTur IA',
          description: 'Projeto arquitetônico e viabilidade econômica',
          isUploaded: true,
          uploadedFileName: 'dossie_ia_raiztur.pdf',
        ),
      ],
    );
    mockCreditApplications.insert(0, newApp);
    proposals.value = List.from(mockCreditApplications);
  }
}

