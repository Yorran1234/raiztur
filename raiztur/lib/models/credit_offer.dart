import 'package:flutter/material.dart';

class CreditOffer {
  final String id;
  final String bankName;
  final String lineName;
  final String category;
  final String maxAmount;
  final String interestRate;
  final String rateHighlight; // ex: "Aprovação Rápida", "Taxa Subsidiada"
  final String gracePeriod; // Carência
  final String maxTerm; // Prazo máximo
  final String approvalChance; // "Alta chance de aprovação"
  final String description;
  final Color brandColor;
  final IconData bankIcon;
  final List<String> highlights;
  final bool isPreApproved;

  // Propriedades visuais do Cartão
  final String cardTitle;
  final String cardFlag; // 'Mastercard', 'Visa', 'Elo'
  final Color cardGradientStart;
  final Color cardGradientEnd;
  final String cardLastDigits;

  const CreditOffer({
    required this.id,
    required this.bankName,
    required this.lineName,
    required this.category,
    required this.maxAmount,
    required this.interestRate,
    required this.rateHighlight,
    required this.gracePeriod,
    required this.maxTerm,
    required this.approvalChance,
    required this.description,
    required this.brandColor,
    required this.bankIcon,
    required this.highlights,
    this.isPreApproved = false,
    required this.cardTitle,
    this.cardFlag = 'Mastercard',
    required this.cardGradientStart,
    required this.cardGradientEnd,
    required this.cardLastDigits,
  });
}

final List<CreditOffer> mockCreditOffers = [
  // 1. SICREDI - Verde Sicredi
  const CreditOffer(
    id: 'sicredi_eco',
    bankName: 'Sicredi Cooperativa',
    lineName: 'EcoCrédito Turismo',
    category: 'Ecoturismo',
    maxAmount: 'R\$ 80.000,00',
    interestRate: '5% a.a. + INPC',
    rateHighlight: 'Taxa Reduzida',
    gracePeriod: 'Carência até 24m',
    maxTerm: 'Até 120 meses',
    approvalChance: 'Alta aprovação',
    description: 'Até 5% a.a. + INPC com prazo estendido de até 120 meses e carência de até 24 meses.',
    brandColor: Color(0xFF007A33),
    bankIcon: Icons.park,
    isPreApproved: true,
    cardTitle: 'Sicredi Turismo',
    cardFlag: 'Mastercard Black',
    cardGradientStart: Color(0xFF005824),
    cardGradientEnd: Color(0xFF008D3E),
    cardLastDigits: '8942',
    highlights: [
      'Taxa de até 5% a.a. + INPC',
      'Prazo total de até 120 meses',
      'Carência de até 24 meses',
    ],
  ),

  // 2. CAIXA - Azul Caixa
  const CreditOffer(
    id: 'caixa_fungetur',
    bankName: 'Caixa Econômica',
    lineName: 'FUNGETUR Turismo',
    category: 'FUNGETUR',
    maxAmount: 'R\$ 100.000,00',
    interestRate: '0,58% a.m.',
    rateHighlight: 'Taxa Subsidiada',
    gracePeriod: '24 meses carência',
    maxTerm: '72 meses',
    approvalChance: 'Fundo Governamental',
    description: 'Fundo Geral do Turismo para expansão e modernização da infraestrutura turística.',
    brandColor: Color(0xFF005CA9),
    bankIcon: Icons.account_balance,
    isPreApproved: true,
    cardTitle: 'Caixa FUNGETUR',
    cardFlag: 'Elo Nanquim',
    cardGradientStart: Color(0xFF004D8C),
    cardGradientEnd: Color(0xFF0073D1),
    cardLastDigits: '4190',
    highlights: [
      'Garantia facilitada pelo FGO Turismo',
      'Até 2 anos para iniciar pagamento',
    ],
  ),

  // 3. BANCO DO BRASIL - Azul e Ouro BB
  const CreditOffer(
    id: 'bb_proger',
    bankName: 'Banco do Brasil',
    lineName: 'Proger Turismo',
    category: 'Reformas',
    maxAmount: 'R\$ 70.000,00',
    interestRate: '0,65% a.m.',
    rateHighlight: 'Menor Juros',
    gracePeriod: '12 meses carência',
    maxTerm: '48 meses',
    approvalChance: 'Pré-Aprovado',
    description: 'Linha especial para reformas, compra de equipamentos e melhoria de ambientes.',
    brandColor: Color(0xFF0038A8),
    bankIcon: Icons.business_center,
    isPreApproved: true,
    cardTitle: 'Ourocard PJ Turismo',
    cardFlag: 'Visa Platinum',
    cardGradientStart: Color(0xFF002A7A),
    cardGradientEnd: Color(0xFF0052CC),
    cardLastDigits: '7723',
    highlights: [
      'Financiamento ágil sem burocracia',
      'Parcelas flexíveis para o negócio',
    ],
  ),

  // 4. SANTANDER - Vermelho Santander
  const CreditOffer(
    id: 'santander_prospera',
    bankName: 'Banco Santander',
    lineName: 'Santander Prospera',
    category: 'Giro Rápido',
    maxAmount: 'R\$ 50.000,00',
    interestRate: '0,75% a.m.',
    rateHighlight: '100% Digital',
    gracePeriod: '6 meses carência',
    maxTerm: '36 meses',
    approvalChance: 'Rápida liberação',
    description: 'Capital de giro e reformas express para pousadas, restaurantes e atrativos locais.',
    brandColor: Color(0xFFCC0000),
    bankIcon: Icons.restaurant,
    isPreApproved: false,
    cardTitle: 'Santander Negócios',
    cardFlag: 'Mastercard Gold',
    cardGradientStart: Color(0xFF990000),
    cardGradientEnd: Color(0xFFE50000),
    cardLastDigits: '5512',
    highlights: [
      'Sem alienação de imóvel',
      'Contratação simplificada no app',
    ],
  ),
];
