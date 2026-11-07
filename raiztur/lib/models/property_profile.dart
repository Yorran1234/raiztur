import 'package:flutter/foundation.dart';

class PropertyProfile {
  final String id;
  final String name;
  final String producerName;
  final String producerCpf;
  final String producerPhone;
  final String municipality; // ex: Rio Verde - GO
  final String region; // ex: Sudoeste Goiano / Circuito Serras de Goiás
  final double areaHectares;
  final int currentRooms;
  final double currentDailyRate;
  final double projectedDailyRate;
  final double occupancyRate;
  final List<String> ruralActivities; // ex: Pesque-Pague, Horta Orgânica, Galinheiro Caipira
  final List<String> infrastructure; // ex: Chalés de Alvenaria, Restaurante Rústico, Energia Solar, Wi-Fi Rural
  final bool lgpdConsent;
  final String tourismVocationalFocus; // ex: "Ecoturismo & Gastronomia Caipira"
  final List<String> photos;

  const PropertyProfile({
    required this.id,
    required this.name,
    required this.producerName,
    required this.producerCpf,
    required this.producerPhone,
    required this.municipality,
    required this.region,
    required this.areaHectares,
    required this.currentRooms,
    required this.currentDailyRate,
    required this.projectedDailyRate,
    required this.occupancyRate,
    required this.ruralActivities,
    required this.infrastructure,
    this.lgpdConsent = true,
    required this.tourismVocationalFocus,
    required this.photos,
  });

  PropertyProfile copyWith({
    String? id,
    String? name,
    String? producerName,
    String? producerCpf,
    String? producerPhone,
    String? municipality,
    String? region,
    double? areaHectares,
    int? currentRooms,
    double? currentDailyRate,
    double? projectedDailyRate,
    double? occupancyRate,
    List<String>? ruralActivities,
    List<String>? infrastructure,
    bool? lgpdConsent,
    String? tourismVocationalFocus,
    List<String>? photos,
  }) {
    return PropertyProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      producerName: producerName ?? this.producerName,
      producerCpf: producerCpf ?? this.producerCpf,
      producerPhone: producerPhone ?? this.producerPhone,
      municipality: municipality ?? this.municipality,
      region: region ?? this.region,
      areaHectares: areaHectares ?? this.areaHectares,
      currentRooms: currentRooms ?? this.currentRooms,
      currentDailyRate: currentDailyRate ?? this.currentDailyRate,
      projectedDailyRate: projectedDailyRate ?? this.projectedDailyRate,
      occupancyRate: occupancyRate ?? this.occupancyRate,
      ruralActivities: ruralActivities ?? this.ruralActivities,
      infrastructure: infrastructure ?? this.infrastructure,
      lgpdConsent: lgpdConsent ?? this.lgpdConsent,
      tourismVocationalFocus: tourismVocationalFocus ?? this.tourismVocationalFocus,
      photos: photos ?? this.photos,
    );
  }
}

// Lista de propriedades disponíveis para o produtor alternar (RF04 - Suporte a mais de uma propriedade)
final List<PropertyProfile> initialMockProperties = [
  const PropertyProfile(
    id: 'prop_recanto_verde',
    name: 'Pousada Recanto Verde',
    producerName: 'Carlos & Silvia Andrade',
    producerCpf: '123.456.789-00',
    producerPhone: '(64) 99876-5432',
    municipality: 'Rio Verde - GO',
    region: 'Circuito Águas do Cerrado & Ecoturismo',
    areaHectares: 18.5,
    currentRooms: 4,
    currentDailyRate: 190.0,
    projectedDailyRate: 380.0,
    occupancyRate: 58.0,
    ruralActivities: [
      'Pesque-Pague de Tilápias',
      'Café Colonial da Roça',
      'Galinhas Caipiras & Ovos da Fazenda',
      'Horta Agroecológica Familiar',
      'Trilha Ecológica da Bica',
    ],
    infrastructure: [
      '4 Quartos Rústicos',
      'Cozinha com Fogão a Lenha',
      'Varanda com Redário',
      'Energia Elétrica Rural',
      'Água de Mina Natural',
    ],
    lgpdConsent: true,
    tourismVocationalFocus: 'Ecoturismo, Pesca Esportiva & Gastronomia Regional',
    photos: [
      'Fachada Principal da Pousada',
      'Lago de Pesca e Área Verde',
      'Quarto Atual (Pendente de Retrofit)',
      'Restaurante do Fogão a Lenha',
    ],
  ),
  const PropertyProfile(
    id: 'prop_sitio_vista_alegre',
    name: 'Sítio Vista Alegre',
    producerName: 'Carlos & Silvia Andrade',
    producerCpf: '123.456.789-00',
    producerPhone: '(64) 99876-5432',
    municipality: 'Montividiu - GO',
    region: 'Região Turística do Sudoeste Goiano',
    areaHectares: 32.0,
    currentRooms: 2,
    currentDailyRate: 150.0,
    projectedDailyRate: 320.0,
    occupancyRate: 40.0,
    ruralActivities: [
      'Queijaria Artesanal',
      'Pomar de Frutas do Cerrado',
      'Passeio a Cavalo',
    ],
    infrastructure: [
      'Casa Sede Histórica',
      'Curral de Manejo',
      'Nascente Preservada',
    ],
    lgpdConsent: true,
    tourismVocationalFocus: 'Turismo Rural de Vivência & Queijos Artesanais',
    photos: [
      'Casa Sede do Sítio',
      'Queijaria e Curral',
    ],
  ),
];


/// Propriedade escolhida, compartilhada entre Pousada e Perfil.
class PropertySelection {
  static final ValueNotifier<int> index = ValueNotifier(0);
  static PropertyProfile get current => initialMockProperties[index.value.clamp(0, initialMockProperties.length - 1)];
}
