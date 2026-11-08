/// Aula do EduTur: um vídeo público do YouTube escolhido por tema, com um
/// checklist curto para o produtor aplicar na propriedade.
///
/// Título e canal são os do próprio YouTube (conferidos pelo oEmbed).
/// A capa vem do YouTube: https://i.ytimg.com/vi/<youtubeId>/hqdefault.jpg
class TutorialVideo {
  final String id;
  final String youtubeId;
  final String title;
  final String channelName;
  final String category;
  final String description;

  /// Checklist de aplicação prática na propriedade
  final List<String> actionPlan;

  const TutorialVideo({
    required this.id,
    required this.youtubeId,
    required this.title,
    required this.channelName,
    required this.category,
    required this.description,
    required this.actionPlan,
  });

  String get thumbnailUrl => 'https://i.ytimg.com/vi/$youtubeId/hqdefault.jpg';
  String get watchUrl => 'https://www.youtube.com/watch?v=$youtubeId';
}

final List<TutorialVideo> mockTutorialVideos = [
  // Atrair Turistas
  const TutorialVideo(
    id: 'vid_turismo_sebrae',
    youtubeId: 'tN_Upf4VUzI',
    title: 'Como ganhar dinheiro com turismo rural? Veja dicas do Sebrae e exemplos reais',
    channelName: 'Canal Rural',
    category: 'Atrair Turistas',
    description: 'Dicas do Sebrae e histórias de produtores que transformaram a propriedade em destino e passaram a ter uma renda a mais com visitantes.',
    actionPlan: [
      'Listar o que a propriedade já tem de diferente (paisagem, produção, comida, histórias)',
      'Escolher uma primeira experiência simples para vender',
      'Procurar o Sebrae da sua região para orientação gratuita',
    ],
  ),
  const TutorialVideo(
    id: 'vid_turismo_comecar',
    youtubeId: 'YaSIAoAhYNg',
    title: 'Comece agora a investir no turismo rural: assista e saiba como',
    channelName: 'Turismo de Valor',
    category: 'Atrair Turistas',
    description: 'Por onde começar a investir no turismo rural: o que avaliar na propriedade antes de gastar e como dar os primeiros passos.',
    actionPlan: [
      'Definir quem você quer receber (famílias, grupos, escolas, casais)',
      'Calcular quanto pode investir sem apertar as contas',
      'Começar pequeno e melhorar com a opinião dos primeiros visitantes',
    ],
  ),

  // Reformas & Obras
  const TutorialVideo(
    id: 'vid_chale_7500',
    youtubeId: 'MYSa3D4nw9Q',
    title: 'Fazendo um chalé sozinho em 3 meses com R\$ 7.500',
    channelName: 'Sítio Urbano',
    category: 'Reformas & Obras',
    description: 'A construção de um chalé de baixo custo do começo ao fim, mostrando materiais, etapas e quanto custou de verdade.',
    actionPlan: [
      'Escolher um lugar plano, com vista bonita e longe do barulho',
      'Fazer a lista de materiais e pedir orçamento em pelo menos 3 lojas',
      'Separar uma reserva de 15% para imprevistos da obra',
    ],
  ),
  const TutorialVideo(
    id: 'vid_chale_rustico',
    youtubeId: 'C9Eiq8nnJLY',
    title: 'Faça você mesmo: chalé rústico de madeira tratada',
    channelName: 'Will .C.L.',
    category: 'Reformas & Obras',
    description: 'Passo a passo de um chalé rústico com eucalipto tratado, com as peças usadas em cada parte da estrutura.',
    actionPlan: [
      'Usar madeira tratada (eucalipto) para durar mais e evitar cupim',
      'Planejar banheiro e ponto de água antes de levantar as paredes',
      'Conferir as regras da prefeitura para construir em área rural',
    ],
  ),

  // Marketing Digital & Fotos
  const TutorialVideo(
    id: 'vid_insta_conteudos',
    youtubeId: 'FL5fld00VEI',
    title: 'Melhores conteúdos para pousadas trabalharem no Instagram',
    channelName: 'Hospedin',
    category: 'Marketing Digital & Fotos',
    description: 'Que tipo de post funciona para hospedagem: bastidores, experiências, fotos dos quartos e o que os hóspedes contam.',
    actionPlan: [
      'Tirar fotos de dia, com luz natural e o quarto arrumado',
      'Postar pelo menos 3 vezes por semana, mostrando a rotina da roça',
      'Repostar as fotos e os elogios dos hóspedes',
    ],
  ),
  const TutorialVideo(
    id: 'vid_insta_tudo',
    youtubeId: 'WlF2FZkcs3o',
    title: 'Tudo sobre Instagram para hotéis e pousadas',
    channelName: 'Guilherme Minaré',
    category: 'Marketing Digital & Fotos',
    description: 'Como transformar o perfil do Instagram em um canal de reservas: bio, destaques, link de contato e o que postar.',
    actionPlan: [
      'Colocar na bio o que você oferece, a cidade e o link do WhatsApp',
      'Criar destaques: Quartos, Passeios, Comida e Como chegar',
      'Responder todas as mensagens no mesmo dia',
    ],
  ),

  // Gastronomia Rural
  const TutorialVideo(
    id: 'vid_cafe_colonial',
    youtubeId: 'APGQllXvVgo',
    title: 'Café colonial no campo vira experiência em Londrina',
    channelName: 'Ric Rural',
    category: 'Gastronomia Rural',
    description: 'Uma família que transformou o café da roça em experiência: comida caseira, produtos da propriedade e contato com a natureza.',
    actionPlan: [
      'Montar o cardápio com o que a propriedade já produz',
      'Definir um preço por pessoa e um horário fixo para o café',
      'Vender também os produtos (queijo, doce, pão) para levar',
    ],
  ),
  const TutorialVideo(
    id: 'vid_cafe_roca',
    youtubeId: '3xi-pQwlDj0',
    title: 'Café da manhã rural feito com alimentos aqui da roça',
    channelName: 'Caminhos da Roça',
    category: 'Gastronomia Rural',
    description: 'Um café da manhã montado com o que é produzido na própria roça, do jeito que encanta quem vem da cidade.',
    actionPlan: [
      'Servir em louça e toalha simples, com cara de casa de roça',
      'Contar ao visitante de onde vem cada alimento',
      'Seguir as regras de higiene da vigilância sanitária',
    ],
  ),

  // Gestão Financeira
  const TutorialVideo(
    id: 'vid_fluxo_pousada',
    youtubeId: 'd8FwGl0UeAM',
    title: 'O que é fluxo de caixa da pousada?',
    channelName: 'Viver de Pousada',
    category: 'Gestão Financeira',
    description: 'A diferença entre lucro e fluxo de caixa, e por que acompanhar o dinheiro que entra e sai evita aperto na pousada.',
    actionPlan: [
      'Anotar todo dinheiro que entra e sai, todos os dias',
      'Separar as contas da casa das contas do negócio',
      'Guardar parte do que entra para a parcela do crédito',
    ],
  ),
  const TutorialVideo(
    id: 'vid_fluxo_sebrae',
    youtubeId: '67sMVbPVqCU',
    title: 'Dicas para fazer fluxo de caixa e sair do vermelho',
    channelName: 'Sebrae',
    category: 'Gestão Financeira',
    description: 'Dicas práticas do Sebrae para montar o fluxo de caixa do pequeno negócio e sair do vermelho.',
    actionPlan: [
      'Usar uma planilha simples ou o App Sebrae para o fluxo de caixa',
      'Revisar os números toda semana',
      'Planejar os meses de pouco movimento com antecedência',
    ],
  ),
];
