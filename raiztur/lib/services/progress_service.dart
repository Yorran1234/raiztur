import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/credit_application.dart';
import '../models/journey.dart';
import '../models/property_profile.dart';
import '../models/regulation.dart';
import 'api_service.dart';

/// Salva o progresso do produtor (trilha, regulamentação, pedidos de crédito
/// e quartos) para não começar do zero toda vez.
///
/// - Guarda no aparelho (por usuário) e na API, na conta do usuário.
/// - Ao entrar, usa a versão mais nova entre as duas.
/// - Cada mudança é salva sozinha, 1 segundo e meio depois.
class ProgressService {
  static const _version = 1;
  static String? _userId;
  static Timer? _debounce;
  static bool _applying = false;

  static List<Listenable> get _sources => [
        JourneyStore.has,
        JourneyStore.wants,
        JourneyStore.diagnosis,
        JourneyStore.visited,
        JourneyStore.completed,
        RegulationStore.activities,
        RegulationStore.operating,
        RegulationStore.statuses,
        ProposalNotifier.proposals,
        RoomStore.byProperty,
      ];

  static String get _key => 'raiztur_progress_${_userId ?? 'anon'}';

  /// Contas criadas sem a API (modo offline) não salvam no servidor
  static bool get _canSync => ApiService.userToken != null && !ApiService.userToken!.startsWith('jwt_raiztur_local_');

  // ---------------------------------------------------------------
  // Converter para JSON e de volta
  // ---------------------------------------------------------------

  static Map<String, dynamic> toJson() {
    final d = JourneyStore.diagnosis.value;
    return {
      'v': _version,
      'savedAt': DateTime.now().toUtc().toIso8601String(),
      'journey': {
        'has': JourneyStore.has.value.toList(),
        'wants': JourneyStore.wants.value.toList(),
        'visited': JourneyStore.visited.value.toList(),
        'completed': JourneyStore.completed.value.toList(),
        'diagnosis': d == null
            ? null
            : {'challenge': d.challenge, 'opportunities': d.opportunities, 'firstSteps': d.firstSteps, 'byAi': d.byAi},
      },
      'regulation': {
        'activities': RegulationStore.activities.value.toList(),
        'operating': RegulationStore.operating.value,
        'statuses': RegulationStore.statuses.value.map((k, v) => MapEntry(k, v.name)),
      },
      'credits': mockCreditApplications.map((a) => a.toJson()).toList(),
      'rooms': RoomStore.byProperty.value,
    };
  }

  static Set<String> _strings(dynamic v) => ((v as List?) ?? []).map((e) => e.toString()).toSet();

  static void apply(Map<String, dynamic> j) {
    _applying = true;
    try {
      final journey = (j['journey'] as Map?)?.cast<String, dynamic>() ?? {};
      JourneyStore.has.value = _strings(journey['has']);
      JourneyStore.wants.value = _strings(journey['wants']);
      JourneyStore.visited.value = _strings(journey['visited']);
      JourneyStore.completed.value = _strings(journey['completed']);
      final d = (journey['diagnosis'] as Map?)?.cast<String, dynamic>();
      JourneyStore.diagnosis.value = d == null
          ? null
          : Diagnosis(
              challenge: d['challenge']?.toString() ?? '',
              opportunities: _strings(d['opportunities']).toList(),
              firstSteps: ((d['firstSteps'] as List?) ?? []).map((e) => e.toString()).toList(),
              byAi: d['byAi'] == true,
            );

      final reg = (j['regulation'] as Map?)?.cast<String, dynamic>() ?? {};
      RegulationStore.activities.value = _strings(reg['activities']);
      RegulationStore.operating.value = reg['operating'] is bool ? reg['operating'] as bool : null;
      RegulationStore.statuses.value = ((reg['statuses'] as Map?) ?? {}).map((k, v) => MapEntry(
            k.toString(),
            RegStatus.values.firstWhere((s) => s.name == v, orElse: () => RegStatus.missing),
          ));

      final credits = ((j['credits'] as List?) ?? []).whereType<Map>().map((m) => CreditApplication.fromJson(m.cast<String, dynamic>())).toList();
      mockCreditApplications
        ..clear()
        ..addAll(credits);
      ProposalNotifier.proposals.value = List.from(credits);

      final rooms = ((j['rooms'] as Map?) ?? {}).map((k, v) => MapEntry(
            k.toString(),
            ((v as List?) ?? []).whereType<Map>().map((r) => r.cast<String, dynamic>()).toList(),
          ));
      RoomStore.byProperty.value = rooms;
    } catch (e) {
      debugPrint('Progresso salvo com formato inesperado: $e');
    } finally {
      _applying = false;
    }
  }

  // ---------------------------------------------------------------
  // Começar (ao entrar) e parar (ao sair)
  // ---------------------------------------------------------------

  /// Restaura o progresso do usuário e passa a salvar cada mudança.
  static Future<void> start(String userId) async {
    stop();
    _userId = userId;

    Map<String, dynamic>? local;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) local = (jsonDecode(raw) as Map).cast<String, dynamic>();
    } catch (_) {}

    Map<String, dynamic>? remote;
    if (_canSync) {
      try {
        final res = await http
            .get(Uri.parse('${ApiService.baseUrl}/api/progress'), headers: ApiService.authHeaders)
            .timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          final data = (jsonDecode(res.body) as Map)['data'];
          if (data is Map) remote = data.cast<String, dynamic>();
        }
      } catch (e) {
        debugPrint('Progresso da API indisponível, usando o do aparelho: $e');
      }
    }

    // saiu da conta enquanto carregava
    if (_userId != userId) return;

    DateTime when(Map<String, dynamic>? m) => DateTime.tryParse(m?['savedAt']?.toString() ?? '') ?? DateTime(2000);
    final best = (remote != null && (local == null || !when(local).isAfter(when(remote)))) ? remote : local;
    if (best != null) apply(best);
    // o aparelho tinha algo mais novo que a API: envia
    if (best != null && best == local && _canSync) _save();

    for (final s in _sources) {
      s.addListener(_schedule);
    }
  }

  /// Para de salvar (ao sair da conta). Não apaga o que já foi salvo.
  static void stop() {
    _debounce?.cancel();
    for (final s in _sources) {
      s.removeListener(_schedule);
    }
    _userId = null;
  }

  static void _schedule() {
    if (_applying || _userId == null) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), _save);
  }

  /// Salva agora (aparelho e API)
  static Future<void> _save() async {
    if (_userId == null) return;
    final data = toJson();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(data));
    } catch (_) {}
    if (!_canSync) return;
    try {
      await http
          .put(
            Uri.parse('${ApiService.baseUrl}/api/progress'),
            headers: {'Content-Type': 'application/json', ...ApiService.authHeaders},
            body: jsonEncode({'data': data}),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Não salvou o progresso na API agora (fica no aparelho): $e');
    }
  }
}
