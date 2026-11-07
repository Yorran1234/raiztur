import 'package:flutter/material.dart';

import 'credit_offer.dart';

/// Um documento ou condição que o banco costuma pedir para liberar o crédito.
class CreditRequirement {
  final String id;
  final String title;

  /// Pergunta feita ao produtor ("Você tem...?")
  final String question;

  /// O que é, em linguagem simples
  final String what;

  /// Passo a passo para conseguir
  final List<String> howTo;
  final IconData icon;

  /// Obrigatório = sem ele o pedido não pode ser enviado
  final bool required;

  /// Por que é pedido nesta linha (quando depende da linha)
  final String? reason;

  const CreditRequirement({
    required this.id,
    required this.title,
    required this.question,
    required this.what,
    required this.howTo,
    required this.icon,
    this.required = true,
    this.reason,
  });
}

/// Documentos normalmente pedidos para crédito de turismo rural.
/// É uma lista orientativa: o banco confirma a lista final na análise.
List<CreditRequirement> requirementsFor(CreditOffer offer) {
  final bank = offer.bankName.toLowerCase();
  final isFungetur = offer.category == 'FUNGETUR' || offer.lineName.toLowerCase().contains('fungetur');
  final isCooperative = bank.contains('sicredi');

  return [
    const CreditRequirement(
      id: 'id',
      title: 'Documento com foto e CPF',
      question: 'Você tem RG e CPF (ou CNH) em dia?',
      what: 'Documento com foto do produtor que vai pedir o crédito. A CNH já vale como RG e CPF.',
      icon: Icons.badge_outlined,
      howTo: [
        'Confira se o documento não está rasgado ou com a foto muito antiga.',
        'Se precisar tirar ou renovar, procure uma unidade do Vapt Vupt (em Goiás) ou o órgão de identificação do seu estado.',
        'Leve certidão de nascimento ou casamento.',
      ],
    ),
    const CreditRequirement(
      id: 'address',
      title: 'Comprovante de endereço',
      question: 'Você tem um comprovante de endereço recente?',
      what: 'Conta de luz, água ou telefone no seu nome, dos últimos 3 meses.',
      icon: Icons.home_outlined,
      howTo: [
        'Separe a última conta de luz, água ou telefone.',
        'Se a conta estiver no nome de outra pessoa da família, peça também uma declaração de residência assinada por ela.',
      ],
    ),
    const CreditRequirement(
      id: 'land',
      title: 'Documento da terra',
      question: 'Você tem o documento da propriedade?',
      what: 'Escritura ou matrícula do imóvel no cartório. Se a terra não for sua, contrato de arrendamento ou comodato registrado. Junto, o CCIR do Incra.',
      icon: Icons.landscape_outlined,
      howTo: [
        'Peça a certidão de matrícula atualizada no Cartório de Registro de Imóveis da cidade.',
        'Emita o CCIR no site do Incra (sncr.serpro.gov.br) com o código do imóvel.',
        'Se a terra for arrendada, registre o contrato em cartório.',
      ],
    ),
    const CreditRequirement(
      id: 'car',
      title: 'CAR – Cadastro Ambiental Rural',
      question: 'A propriedade tem o CAR feito?',
      what: 'Cadastro ambiental obrigatório de todo imóvel rural. Os bancos pedem o recibo do CAR.',
      icon: Icons.forest_outlined,
      howTo: [
        'Faça ou consulte o cadastro no site car.gov.br.',
        'A Emater ou o sindicato rural da sua cidade ajudam a fazer de graça.',
        'Guarde o recibo de inscrição: é ele que o banco pede.',
      ],
    ),
    const CreditRequirement(
      id: 'clean',
      title: 'CPF sem restrição',
      question: 'Seu CPF está sem dívidas em atraso (nome limpo)?',
      what: 'Os bancos consultam se há dívidas atrasadas no seu nome antes de aprovar.',
      icon: Icons.verified_user_outlined,
      howTo: [
        'Consulte de graça no Registrato, do Banco Central (registrato.bcb.gov.br), ou no Serasa.',
        'Se tiver dívida, negocie antes de pedir: o Serasa Limpa Nome e o próprio banco têm acordos.',
        'Depois de pagar, o nome sai da lista em até 5 dias úteis.',
      ],
    ),
    const CreditRequirement(
      id: 'income',
      title: 'Comprovante de renda',
      question: 'Você consegue mostrar quanto ganha?',
      what: 'Notas de venda da produção, extrato bancário dos últimos meses ou a declaração do Imposto de Renda.',
      icon: Icons.receipt_long_outlined,
      howTo: [
        'Junte as notas de venda (leite, queijo, hospedagem) dos últimos 6 meses.',
        'Peça no banco o extrato dos últimos 3 a 6 meses.',
        'Se declara Imposto de Renda, separe a última declaração e o recibo.',
      ],
    ),
    const CreditRequirement(
      id: 'quotes',
      title: 'Orçamentos do que vai fazer',
      question: 'Você já tem orçamentos do que vai comprar ou construir?',
      what: 'O banco quer saber onde o dinheiro vai ser usado. Geralmente pede 2 ou 3 orçamentos por item.',
      icon: Icons.request_quote_outlined,
      howTo: [
        'Use a lista de investimento do Produto IA como guia do que orçar.',
        'Peça orçamento por escrito em 2 ou 3 lojas ou com 2 ou 3 pedreiros.',
        'O orçamento deve ter nome da empresa, CNPJ, data e valor.',
      ],
    ),
    CreditRequirement(
      id: 'cadastur',
      title: 'Cadastur',
      question: 'Seu negócio tem Cadastur?',
      what: 'Cadastro do Ministério do Turismo para quem presta serviço turístico. É gratuito.',
      icon: Icons.travel_explore_outlined,
      required: isFungetur,
      reason: isFungetur ? 'Obrigatório para o FUNGETUR.' : 'Não é obrigatório nesta linha, mas ajuda na aprovação.',
      howTo: const [
        'Acesse cadastur.turismo.gov.br e entre com a conta gov.br.',
        'Escolha a atividade (ex.: meio de hospedagem) e preencha os dados do negócio.',
        'O certificado sai no próprio site e vale por 2 anos.',
      ],
    ),
    if (isFungetur)
      const CreditRequirement(
        id: 'cnpj',
        title: 'CNPJ do negócio',
        question: 'Seu negócio de turismo tem CNPJ?',
        what: 'O FUNGETUR atende empresas do turismo, então o pedido é feito com o CNPJ.',
        icon: Icons.business_outlined,
        reason: 'Obrigatório para o FUNGETUR.',
        howTo: [
          'Procure um contador ou a Sala do Empreendedor da prefeitura.',
          'Confira se a atividade do CNPJ inclui turismo ou hospedagem.',
        ],
      ),
    if (isCooperative)
      const CreditRequirement(
        id: 'coop',
        title: 'Ser associado da cooperativa',
        question: 'Você já é associado do Sicredi?',
        what: 'Cooperativas de crédito só emprestam para associados.',
        icon: Icons.groups_outlined,
        reason: 'Obrigatório para linhas do Sicredi.',
        howTo: [
          'Vá a uma agência do Sicredi com documento, comprovante de endereço e de renda.',
          'Abra a conta e faça a associação (é preciso integralizar uma cota-capital).',
        ],
      ),
    const CreditRequirement(
      id: 'caf',
      title: 'CAF (antiga DAP)',
      question: 'Você tem CAF – Cadastro da Agricultura Familiar?',
      what: 'Mostra que você é agricultor familiar. Dá acesso a linhas com juros menores, como o Pronaf.',
      icon: Icons.agriculture_outlined,
      required: false,
      reason: 'Não é obrigatório nesta linha, mas abre portas para crédito mais barato.',
      howTo: [
        'Procure a Emater, o sindicato dos trabalhadores rurais ou a Secretaria de Agricultura da cidade.',
        'Leve documentos pessoais, da terra e informações da produção.',
      ],
    ),
  ];
}
