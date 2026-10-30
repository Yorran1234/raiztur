import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('Iniciando o Seed do RaizTur...');

  // Hash da senha padrão: 'raiztur123'
  const passwordHash = await bcrypt.hash('raiztur123', 10);

  // 1. Criar usuário e pousada padrão
  const defaultUser = await prisma.user.upsert({
    where: { email: 'contato@pousadarecantoverde.com.br' },
    update: {
      passwordHash,
    },
    create: {
      name: 'Carlos & Silvia Andrade',
      email: 'contato@pousadarecantoverde.com.br',
      passwordHash,
      cpfCnpj: '12.345.678/0001-90',
      phone: '(35) 99876-5432',
      role: 'PRODUCER',
      properties: {
        create: {
          name: 'Pousada Recanto Verde',
          circuitName: 'Circuito Ecoturismo • Rede RaizTur',
          city: 'Gonçalves',
          state: 'MG',
          currentDailyRate: 220.0,
          projectedRate: 480.0,
          occupancyRate: 64.0,
          monthlyRevenue: 18500.0,
          totalRooms: 6,
          description: 'Pousada ecológica com chalés rústicos em meio à mata nativa da Serra da Mantiqueira.',
        },
      },
    },
  });

  console.log(`Usuário e Propriedade cadastrados: ${defaultUser.name}`);

  // 2. Ofertas de Crédito
  const creditOffers = [
    {
      id: 'sicredi_eco',
      bankName: 'Sicredi Cooperativa',
      lineName: 'EcoCrédito Turismo',
      category: 'Ecoturismo',
      maxAmount: 'R$ 80.000,00',
      maxAmountNumeric: 80000.0,
      interestRate: '5% a.a. + INPC',
      rateHighlight: 'Taxa Reduzida',
      gracePeriod: 'Carência até 24m',
      maxTerm: 'Até 120 meses',
      approvalChance: 'Alta aprovação',
      description: 'Até 5% a.a. + INPC com prazo estendido de até 120 meses e carência de até 24 meses.',
      brandColorHex: '#007A33',
      bankIconName: 'park',
      isPreApproved: true,
      cardTitle: 'Sicredi Turismo',
      cardFlag: 'Mastercard Black',
      cardGradientStart: '#005824',
      cardGradientEnd: '#008D3E',
      cardLastDigits: '8942',
      highlights: [
        'Taxa de até 5% a.a. + INPC',
        'Prazo total de até 120 meses',
        'Carência de até 24 meses',
      ],
    },
    {
      id: 'caixa_fungetur',
      bankName: 'Caixa Econômica',
      lineName: 'FUNGETUR Turismo',
      category: 'FUNGETUR',
      maxAmount: 'R$ 100.000,00',
      maxAmountNumeric: 100000.0,
      interestRate: '0,58% a.m.',
      rateHighlight: 'Taxa Subsidiada',
      gracePeriod: '24 meses carência',
      maxTerm: '72 meses',
      approvalChance: 'Fundo Governamental',
      description: 'Fundo Geral do Turismo para expansão e modernização da infraestrutura turística.',
      brandColorHex: '#005CA9',
      bankIconName: 'account_balance',
      isPreApproved: true,
      cardTitle: 'Caixa FUNGETUR',
      cardFlag: 'Elo Nanquim',
      cardGradientStart: '#004D8C',
      cardGradientEnd: '#0073D1',
      cardLastDigits: '4190',
      highlights: [
        'Subsídio do Ministério do Turismo',
        'Até 24 meses para começar a pagar',
        'Adequação e compra de equipamentos',
      ],
    },
    {
      id: 'bb_pronaf_eco',
      bankName: 'Banco do Brasil',
      lineName: 'Pronaf Turismo Rural',
      category: 'Agricultura Familiar',
      maxAmount: 'R$ 60.000,00',
      maxAmountNumeric: 60000.0,
      interestRate: '3% a.a. fixo',
      rateHighlight: 'Menor Juros do Mercado',
      gracePeriod: '36 meses carência',
      maxTerm: '120 meses',
      approvalChance: 'Subsidio Pronaf',
      description: 'Crédito especial para produtores rurais que operam ou desejam implantar pousadas, trilhas e gastronomia na roça.',
      brandColorHex: '#F6BC00',
      bankIconName: 'agriculture',
      isPreApproved: false,
      cardTitle: 'BB Pronaf Rural',
      cardFlag: 'Visa Platinum',
      cardGradientStart: '#003366',
      cardGradientEnd: '#005299',
      cardLastDigits: '6018',
      highlights: [
        'Taxa fixa de apenas 3% a.a.',
        'Até 3 anos de carência total',
        'Exclusivo para pequenos e médios produtores',
      ],
    },
    {
      id: 'bnb_proatur',
      bankName: 'Banco do Nordeste',
      lineName: 'Proatur Sustentável',
      category: 'Desenvolvimento Regional',
      maxAmount: 'R$ 150.000,00',
      maxAmountNumeric: 150000.0,
      interestRate: '4,5% a.a.',
      rateHighlight: 'Recursos FNE',
      gracePeriod: '12 meses carência',
      maxTerm: '96 meses',
      approvalChance: 'Alta Demanda',
      description: 'Financiamento com recursos do Fundo Constitucional para pousadas, camping e passeios ecológicos.',
      brandColorHex: '#C8102E',
      bankIconName: 'wb_sunny',
      isPreApproved: true,
      cardTitle: 'BNB Proatur',
      cardFlag: 'Mastercard Gold',
      cardGradientStart: '#8A0E22',
      cardGradientEnd: '#C8102E',
      cardLastDigits: '3371',
      highlights: [
        'Recursos subsidiados do FNE',
        'Financia até 100% do projeto',
        'Bônus de adimplência na pontualidade',
      ],
    },
  ];

  for (const offer of creditOffers) {
    await prisma.creditOffer.upsert({
      where: { id: offer.id },
      update: offer,
      create: offer,
    });
  }
  console.log(`Ofertas de crédito cadastradas: ${creditOffers.length}`);

  // 3. Vídeos do EduTur
  const tutorialVideos = [
    {
      id: 'vid_1',
      title: 'Do Crédito à Diária Alta: Como reformar quartos e chalés para faturar 3x mais',
      channelName: 'Academia VerdeX Turismo',
      channelAvatar: 'VX',
      isVerified: true,
      duration: '18:42',
      views: '24.5 mil visualizações',
      publishedAgo: 'há 2 dias',
      category: 'Reformas & Obras',
      likesCount: '2.1k',
      mentorRole: 'Especialista em Retrofit e Hotelaria',
      thumbnailGradientStart: '#1E3C72',
      thumbnailGradientEnd: '#2A5298',
      visualIconName: 'king_bed',
      description: 'Aprenda exatamente onde direcionar o crédito bancário recém-aprovado: banheiros de alto padrão, climatização silenciosa e iluminação quente.',
      actionPlan: [
        'Trocar lâmpadas frias por luminárias em tons quentes (2700K)',
        'Instalar ducha de alta pressão e espelho com LED para fotos',
        'Investir em colchão de molas ensacadas e enxoval 300 fios',
      ],
    },
    {
      id: 'vid_2',
      title: 'Instagram & TikTok para Pousadas: Atraindo turistas de capitais nos fins de semana',
      channelName: 'Marketing de Destino Brasil',
      channelAvatar: 'MD',
      isVerified: true,
      duration: '14:15',
      views: '19.8 mil visualizações',
      publishedAgo: 'há 5 dias',
      category: 'Marketing Digital',
      likesCount: '1.8k',
      mentorRole: 'Consultor de Tráfego e Destinos',
      thumbnailGradientStart: '#833AB4',
      thumbnailGradientEnd: '#FD1D1D',
      visualIconName: 'camera_alt',
      description: 'Como criar pontos instagramáveis dentro da sua propriedade com menos de R$ 3.000 do crédito e atrair turistas de alto valor.',
      actionPlan: [
        'Criar um cantinho com balanço rústico e vista panorâmica para fotos',
        'Configurar o Google Meu Negócio e responder 100% das avaliações',
        'Fazer anúncios geolocalizados para moradores de capitais num raio de 150km',
      ],
    },
    {
      id: 'vid_3',
      title: 'Gastronomia Regional de Sucesso: Café colonial e pratos típicos que fidelizam',
      channelName: 'Sabor & Hospitalidade',
      channelAvatar: 'SH',
      isVerified: true,
      duration: '22:10',
      views: '31.2 mil visualizações',
      publishedAgo: 'há 1 semana',
      category: 'Gastronomia',
      likesCount: '3.4k',
      mentorRole: 'Chef Consultor em Turismo Gastronômico',
      thumbnailGradientStart: '#D35400',
      thumbnailGradientEnd: '#E67E22',
      visualIconName: 'restaurant_menu',
      description: 'Receitas locais, apresentação dos pratos da fazenda e como transformar o café da manhã no ponto alto das avaliações.',
      actionPlan: [
        'Incluir no mínimo 3 produtos artesanais da própria propriedade ou vizinhos',
        'Servir café coado na hora na mesa com louça rústica de barro',
        'Criar tábuas de queijos e doces com plaquinhas contando a história da região',
      ],
    },
  ];

  for (const video of tutorialVideos) {
    await prisma.tutorialVideo.upsert({
      where: { id: video.id },
      update: video,
      create: video,
    });
  }
  console.log(`Vídeos do EduTur cadastrados: ${tutorialVideos.length}`);

  console.log('Seed concluído com sucesso!');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

