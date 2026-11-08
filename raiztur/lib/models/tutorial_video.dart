import 'package:flutter/material.dart';

class TutorialVideo {
  final String id;
  final String title;
  final String channelName;
  final String channelAvatar;
  final bool isVerified;
  final String duration;
  final String views;
  final String publishedAgo;
  final String category;
  final String description;
  final String likesCount;
  final Color thumbnailGradientStart;
  final Color thumbnailGradientEnd;
  final IconData visualIcon;
  final List<String> actionPlan; // Checklist de aplicação prática para o franqueado
  final String mentorRole;

  const TutorialVideo({
    required this.id,
    required this.title,
    required this.channelName,
    required this.channelAvatar,
    this.isVerified = true,
    required this.duration,
    required this.views,
    required this.publishedAgo,
    required this.category,
    required this.description,
    required this.likesCount,
    required this.thumbnailGradientStart,
    required this.thumbnailGradientEnd,
    required this.visualIcon,
    required this.actionPlan,
    required this.mentorRole,
  });
}

final List<TutorialVideo> mockTutorialVideos = [
  const TutorialVideo(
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
    thumbnailGradientStart: Color(0xFF1E3C72),
    thumbnailGradientEnd: Color(0xFF2A5298),
    visualIcon: Icons.king_bed,
    description: 'Aprenda exatamente onde direcionar o crédito bancário recém-aprovado: banheiros de alto padrão, climatização silenciosa e iluminação quente que encantam o hóspede moderno.',
    actionPlan: [
      'Trocar lâmpadas frias por luminárias em tons quentes (2700K)',
      'Instalar ducha de alta pressão e espelho com LED para fotos',
      'Investir em colchão de molas ensacadas e enxoval 300 fios',
    ],
  ),
  const TutorialVideo(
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
    thumbnailGradientStart: Color(0xFF833AB4),
    thumbnailGradientEnd: Color(0xFFFD1D1D),
    visualIcon: Icons.camera_alt,
    description: 'Como criar pontos instagramáveis dentro da sua propriedade com menos de R\$ 3.000 do crédito e atrair influenciadores e turistas dispostos a pagar mais.',
    actionPlan: [
      'Criar um cantinho com balanço rústico e vista panorâmica para fotos',
      'Configurar o Google Meu Negócio e responder 100% das avaliações',
      'Fazer anúncios geolocalizados para moradores de capitais num raio de 150km',
    ],
  ),
  const TutorialVideo(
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
    thumbnailGradientStart: Color(0xFF2B5212),
    thumbnailGradientEnd: Color(0xFF5E8F2A),
    visualIcon: Icons.restaurant_menu,
    description: 'Use o crédito para estruturar sua cozinha industrial e valorizar produtos de agricultores locais. A gastronomia típica aumenta o ticket médio do turista em até 65%.',
    actionPlan: [
      'Comprar maquinário profissional de panificação com carência do FUNGETUR',
      'Fazer parceria com produtores locais de queijo, mel e café artesanal',
      'Montar o cardápio com histórias dos pratos da região',
    ],
  ),
  const TutorialVideo(
    id: 'vid_4',
    title: 'Ecoturismo e Atrações ao Ar Livre: Criando trilhas, redários e passeios guiados',
    channelName: 'Rotas do Ecoturismo',
    channelAvatar: 'RE',
    isVerified: false,
    duration: '16:30',
    views: '12.4 mil visualizações',
    publishedAgo: 'há 2 semanas',
    category: 'Atrair Turistas',
    likesCount: '1.2k',
    mentorRole: 'Guia e Especialista em Turismo Rural',
    thumbnailGradientStart: Color(0xFF134E5E),
    thumbnailGradientEnd: Color(0xFF71B280),
    visualIcon: Icons.terrain,
    description: 'Se sua propriedade tem área verde, cachoeira ou vista para serra, transforme isso em passeios pagos e experiências de vivência campestre para famílias e casais.',
    actionPlan: [
      'Sinalizar trilhas com placas rústicas de madeira reciclada',
      'Construir um mirante ou deck de madeira para pôr do sol',
      'Oferecer piquenique regional ao ar livre como pacote opcional',
    ],
  ),
  const TutorialVideo(
    id: 'vid_5',
    title: 'Gestão Financeira do Crédito: Como pagar as parcelas sem sufocar o caixa da pousada',
    channelName: 'Finanças Turísticas Pro',
    channelAvatar: 'FP',
    isVerified: true,
    duration: '11:45',
    views: '15.6 mil visualizações',
    publishedAgo: 'há 3 semanas',
    category: 'Gestão Financeira',
    likesCount: '1.5k',
    mentorRole: 'Especialista em Financiamentos Bancários',
    thumbnailGradientStart: Color(0xFF0F2027),
    thumbnailGradientEnd: Color(0xFF2C5364),
    visualIcon: Icons.trending_up,
    description: 'Passo a passo de como aproveitar a carência de 12 a 24 meses do FUNGETUR para gerar receita antes de começar a pagar a primeira parcela.',
    actionPlan: [
      'Separar uma conta PJ exclusiva para o crédito e obras',
      'Negociar descontos de 15% à vista com fornecedores de material',
      'Criar fundo de reserva com o excedente das diárias de alta temporada',
    ],
  ),
];
