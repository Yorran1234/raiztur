import 'package:flutter/foundation.dart';

class PropertyProfile {
  /// id da propriedade inicial, ainda sem dados do produtor
  static const blankId = 'prop_minha';

  bool get isBlank => id == blankId;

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

/// Propriedade inicial, vazia: o produtor preenche com os dados dele.
/// Ao entrar, [PropertySelection.applyUser] coloca o nome, a propriedade e
/// a cidade da conta.
const PropertyProfile blankProperty = PropertyProfile(
  id: PropertyProfile.blankId,
  name: 'Minha propriedade',
  producerName: 'Produtor',
  producerCpf: '',
  producerPhone: '',
  municipality: '',
  region: '',
  areaHectares: 0,
  currentRooms: 0,
  currentDailyRate: 0,
  projectedDailyRate: 0,
  occupancyRate: 0,
  ruralActivities: [],
  infrastructure: [],
  tourismVocationalFocus: 'Cadastre as atividades da sua propriedade',
  photos: [],
);

// Propriedades do produtor (RF04 - suporte a mais de uma propriedade)
final List<PropertyProfile> initialMockProperties = [blankProperty];

/// Propriedade escolhida, compartilhada entre Pousada e Perfil.
class PropertySelection {
  static final ValueNotifier<int> index = ValueNotifier(0);
  static PropertyProfile get current => initialMockProperties[index.value.clamp(0, initialMockProperties.length - 1)];

  /// Coloca os dados da conta (nome, propriedade, cidade) na propriedade
  /// inicial. Só troca o que veio preenchido.
  static void applyUser({String? name, String? phone, String? cpf, String? propertyName, String? city}) {
    String? v(String? s) => (s != null && s.trim().isNotEmpty) ? s.trim() : null;
    final i = initialMockProperties.indexWhere((p) => p.id == PropertyProfile.blankId);
    final base = i >= 0 ? initialMockProperties[i] : blankProperty;
    final p = base.copyWith(
      producerName: v(name),
      producerPhone: v(phone),
      producerCpf: v(cpf),
      name: v(propertyName),
      municipality: v(city),
    );
    if (i >= 0) {
      initialMockProperties[i] = p;
    } else {
      initialMockProperties.insert(0, p);
    }
    index.value = 0;
  }

  /// Ao sair da conta: volta à propriedade vazia.
  static void reset() {
    initialMockProperties
      ..clear()
      ..add(blankProperty);
    index.value = 0;
  }
}

/// Quartos cadastrados em cada propriedade (salvos no progresso do usuário).
class RoomStore {
  static final ValueNotifier<Map<String, List<Map<String, dynamic>>>> byProperty = ValueNotifier({});

  static List<Map<String, dynamic>> of(String propertyId) => byProperty.value.putIfAbsent(propertyId, () => []);

  /// Avisa que um quarto mudou (para salvar o progresso)
  static void changed() => byProperty.value = {...byProperty.value};
}
