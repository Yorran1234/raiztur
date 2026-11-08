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
  // Persona de demonstração: Valdecir Júnior (ver models/demo_persona.dart)
  const PropertyProfile(
    id: 'prop_pesque_pague_fama',
    name: 'Pesque Pague Fama',
    producerName: 'Valdecir Júnior',
    producerCpf: '123.456.789-00',
    producerPhone: '(64) 99876-5432',
    municipality: 'Perto da Cachoeira Fama - GO',
    region: 'Goiás • virando o EcoPark Fama',
    areaHectares: 20.0,
    currentRooms: 0,
    currentDailyRate: 60.0,
    projectedDailyRate: 150.0,
    occupancyRate: 35.0,
    ruralActivities: [
      'Pesque e pague',
      'Restaurante de culinária local',
      'Lago iluminado à noite',
      'Passeio até a Cachoeira Fama',
    ],
    infrastructure: [
      'Lagos de pesca',
      'Restaurante',
      'Pérgola iluminada para eventos',
      'Estacionamento',
    ],
    lgpdConsent: true,
    tourismVocationalFocus: 'Pesca, comida da roça e lazer em família',
    photos: [
      'assets/fama/fama-entrada-noite.jpg',
      'assets/fama/fama-lago-noite.jpg',
      'assets/fama/fama-obras.jpg',
      'assets/fama/ecopark-fama.jpg',
    ],
  ),
];


/// Propriedade escolhida, compartilhada entre Pousada e Perfil.
class PropertySelection {
  static final ValueNotifier<int> index = ValueNotifier(0);
  static PropertyProfile get current => initialMockProperties[index.value.clamp(0, initialMockProperties.length - 1)];
}
