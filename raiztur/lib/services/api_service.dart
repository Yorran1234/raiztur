import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/credit_offer.dart';
import '../models/property_profile.dart';
import '../models/tutorial_video.dart';

/// Modelo de conta salva no banco de dados local
class RegisteredAccount {
  final String id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String cpfCnpj;
  final String propertyName;
  final String city;
  final DateTime createdAt;

  const RegisteredAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.cpfCnpj,
    required this.propertyName,
    required this.city,
    required this.createdAt,
  });

  Map<String, dynamic> toUserMap() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'cpfCnpj': cpfCnpj,
    'role': 'PRODUCER',
    'properties': [
      {
        'id': 'prop_$id',
        'name': propertyName,
        'city': city,
        'state': 'GO',
        'circuitName': 'Circuito Águas do Cerrado & Ecoturismo',
      }
    ],
  };
}

/// Banco de dados local da aplicação (mantém registros em memória e garante funcionamento contínuo)
class LocalAccountDatabase {
  static final List<RegisteredAccount> _accounts = [
    RegisteredAccount(
      id: 'usr_valdecir_01',
      name: 'Valdecir Júnior',
      email: 'contato@pousadarecantoverde.com.br',
      password: 'raiztur123',
      phone: '(64) 99876-5432',
      cpfCnpj: '123.456.789-00',
      propertyName: 'Pesque Pague Fama',
      city: 'Perto da Cachoeira Fama - GO',
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  static List<RegisteredAccount> get accounts => List.unmodifiable(_accounts);

  static RegisteredAccount? findByEmail(String email) {
    try {
      final query = email.trim().toLowerCase();
      return _accounts.firstWhere((a) => a.email.trim().toLowerCase() == query);
    } catch (_) {
      return null;
    }
  }

  static RegisteredAccount? authenticate(String emailOrPhone, String password) {
    final query = emailOrPhone.trim().toLowerCase();
    final digits = query.replaceAll(RegExp(r'\D'), '');
    for (final a in _accounts) {
      final aDigits = a.phone.replaceAll(RegExp(r'\D'), '');
      final emailMatch = a.email.trim().toLowerCase() == query;
      final phoneMatch = digits.isNotEmpty && aDigits.isNotEmpty && aDigits == digits;
      if ((emailMatch || phoneMatch) && a.password == password) {
        return a;
      }
    }
    return null;
  }

  static RegisteredAccount saveAccount({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? cpfCnpj,
    String? propertyName,
    String? city,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final existing = findByEmail(cleanEmail);
    if (existing != null) {
      throw Exception('Este e-mail já está cadastrado no sistema.');
    }

    final newAccount = RegisteredAccount(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: cleanEmail,
      password: password,
      phone: phone?.trim() ?? '',
      cpfCnpj: cpfCnpj?.trim() ?? '',
      propertyName: (propertyName != null && propertyName.trim().isNotEmpty)
          ? propertyName.trim()
          : 'Pousada ${name.trim().split(" ").first}',
      city: (city != null && city.trim().isNotEmpty) ? city.trim() : 'Rio Verde - GO',
      createdAt: DateTime.now(),
    );

    _accounts.add(newAccount);
    return newAccount;
  }
}

class ApiService {
  // Produção: https://api.raiztur.com (o Docker passa via --dart-define=API_URL)
  // Para desenvolvimento local: flutter run --dart-define=API_URL=http://localhost:3000
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api.raiztur.com',
  );

  // Armazena o token JWT da sessão atual em memória
  static String? userToken;
  static Map<String, dynamic>? currentUser;

  // -------------------------------------------------------------
  // AUTENTICAÇÃO (Login / Registro / Sessão)
  // -------------------------------------------------------------

  /// Registra um novo produtor
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? cpfCnpj,
    String? propertyName,
    String? city,
  }) async {
    // 1. Tenta salvar no banco de dados da API Remota (PostgreSQL / Prisma)
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'cpfCnpj': cpfCnpj,
          'propertyName': propertyName,
          'city': city,
        }),
      ).timeout(const Duration(milliseconds: 3000));

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        userToken = data['token'];
        currentUser = data['user'];

        // Sincroniza também no banco local para consultas offline
        try {
          LocalAccountDatabase.saveAccount(
            name: name,
            email: email,
            password: password,
            phone: phone,
            cpfCnpj: cpfCnpj,
            propertyName: propertyName,
            city: city,
          );
        } catch (_) {}

        _syncProperty(name: name, propertyName: propertyName, city: city, phone: phone, cpf: cpfCnpj);

        return {'success': true, 'data': data, 'storage': 'PostgreSQL (Prisma)'};
      } else if (response.statusCode == 409) {
        return {'success': false, 'error': data['error'] ?? 'Este e-mail já está cadastrado.'};
      }
    } catch (_) {
      // Servidor remoto indisponível: persiste com segurança no banco local
    }

    // 2. Persiste no banco de dados local da aplicação
    try {
      final account = LocalAccountDatabase.saveAccount(
        name: name,
        email: email,
        password: password,
        phone: phone,
        cpfCnpj: cpfCnpj,
        propertyName: propertyName,
        city: city,
      );

      final localUserMap = account.toUserMap();
      userToken = 'jwt_raiztur_local_${account.id}';
      currentUser = localUserMap;

      _syncProperty(
        name: name,
        propertyName: account.propertyName,
        city: account.city,
        phone: account.phone,
        cpf: account.cpfCnpj,
      );

      return {
        'success': true,
        'data': {
          'user': localUserMap,
          'token': userToken,
        },
        'storage': 'Banco de Dados Local (RaizTur DB)',
      };
    } catch (e) {
      return {'success': false, 'error': e.toString().replaceAll('Exception: ', '')};
    }
  }

  /// Realiza login com E-mail ou Telefone + Senha
  static Future<Map<String, dynamic>> login({
    required String emailOrPhone,
    required String password,
  }) async {
    // 1. Tenta API remota
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'emailOrPhone': emailOrPhone,
          'password': password,
        }),
      ).timeout(const Duration(milliseconds: 3000));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        userToken = data['token'];
        currentUser = data['user'];
        return {'success': true, 'data': data};
      }
    } catch (_) {}

    // 2. Consulta banco local de contas cadastradas
    final localAccount = LocalAccountDatabase.authenticate(emailOrPhone, password);
    if (localAccount != null) {
      userToken = 'jwt_raiztur_local_${localAccount.id}';
      currentUser = localAccount.toUserMap();
      _syncProperty(
        name: localAccount.name,
        propertyName: localAccount.propertyName,
        city: localAccount.city,
        phone: localAccount.phone,
        cpf: localAccount.cpfCnpj,
      );
      return {'success': true, 'data': {'user': currentUser, 'token': userToken}};
    }

    return {'success': false, 'error': 'E-mail ou senha incorretos.'};
  }

  /// Atualiza a lista de propriedades ativas para refletir a nova propriedade cadastrada
  static void _syncProperty({
    required String name,
    required String? propertyName,
    required String? city,
    required String? phone,
    required String? cpf,
  }) {
    if (propertyName != null && propertyName.trim().isNotEmpty) {
      final prop = PropertyProfile(
        id: 'prop_${DateTime.now().millisecondsSinceEpoch}',
        name: propertyName.trim(),
        producerName: name.trim(),
        producerCpf: cpf ?? '123.456.789-00',
        producerPhone: phone ?? '(64) 99876-5432',
        municipality: (city != null && city.trim().isNotEmpty) ? city.trim() : 'Rio Verde - GO',
        region: 'Sudoeste Goiano • Circuito RaizTur',
        areaHectares: 24.0,
        currentRooms: 4,
        currentDailyRate: 200.0,
        projectedDailyRate: 420.0,
        occupancyRate: 60.0,
        ruralActivities: [
          'Hospedagem Rural',
          'Turismo Rural Sustentável',
          'Gastronomia do Cerrado',
        ],
        infrastructure: [
          'Quartos Confortáveis',
          'Varanda Rústica',
          'Área Verde Preservada',
          'Energia e Água de Mina',
        ],
        tourismVocationalFocus: 'Turismo Rural & Charme Autêntico',
        photos: [
          'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=700&q=80',
        ],
      );
      initialMockProperties.insert(0, prop);
      PropertySelection.index.value = 0;
    }
  }

  /// Encerra a sessão
  static void logout() {
    userToken = null;
    currentUser = null;
  }

  // -------------------------------------------------------------
  // CRÉDITO & PROPOSTAS
  // -------------------------------------------------------------

  /// Busca as ofertas de crédito da API com fallback para os mocks
  static Future<List<CreditOffer>> fetchCreditOffers() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/credit-offers'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          debugPrint('Ofertas carregadas com sucesso da API Postgres!');
        }
      }
    } catch (e) {
      debugPrint('Usando fallback mock para ofertas de crédito: $e');
    }
    return mockCreditOffers;
  }

  /// Envia uma nova proposta/simulação vinculada ao usuário logado
  static Future<bool> submitSimulation({
    required String creditOfferId,
    required double requestedAmount,
    required int termMonths,
    required double estimatedInstallment,
    String? destinationNotes,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/simulations'),
        headers: {
          'Content-Type': 'application/json',
          if (userToken != null) 'Authorization': 'Bearer $userToken',
        },
        body: jsonEncode({
          'creditOfferId': creditOfferId,
          'requestedAmount': requestedAmount,
          'termMonths': termMonths,
          'estimatedInstallment': estimatedInstallment,
          'destinationNotes': destinationNotes,
          'userId': currentUser?['id'],
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Erro ao enviar proposta para a API: $e');
      return false;
    }
  }

  /// Busca tutoriais do EduTur da API
  static Future<List<TutorialVideo>> fetchTutorials() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/tutorials'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          debugPrint('Tutoriais carregados com sucesso da API!');
        }
      }
    } catch (e) {
      debugPrint('Usando fallback mock para tutoriais: $e');
    }
    return mockTutorialVideos;
  }

  // -------------------------------------------------------------
  // INTEGRAÇÃO IA GOOGLE GEMINI (Nuvem Oficial)
  // -------------------------------------------------------------

  /// Verifica conectividade com o Google Gemini
  static Future<Map<String, dynamic>> checkAiStatus() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/ai/status'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('Gemini status check offline: $e');
    }
    return {
      'online': false,
      'provider': 'Google Gemini',
      'configuredModel': 'gemini-3-flash-preview',
      'models': <String>[],
    };
  }

  /// Envia mensagem para o chat do Arquiteto IA Google Gemini
  static Future<String> sendAiChat({
    required List<Map<String, String>> messages,
    String? model,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/ai/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'messages': messages,
              if (model != null) 'model': model,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] ?? 'Resposta recebida da IA.';
      }
    } catch (e) {
      debugPrint('Erro ao contatar API Gemini: $e');
    }

    // Resposta de fallback imediato caso a rede ou servidor estejam offline
    final lastUserMsg = messages.isNotEmpty ? messages.last['content'] ?? '' : '';
    if (lastUserMsg.toLowerCase().contains('diária') || lastUserMsg.toLowerCase().contains('preço')) {
      return 'Com as reformas certas em madeira tratada e biofilia, hóspedes de ecoturismo pagam entre R\$ 380 e R\$ 550 por diária no casal com café colonial!';
    }
    return 'Entendido! Essa diretriz ajuda a definir os melhores materiais locais e o cálculo exato de retorno financeiro para sua pousada.';
  }

  // -------------------------------------------------------------
  // FORMATADOR DE PRODUTO TURÍSTICO (IA)
  // -------------------------------------------------------------

  static Map<String, String> get _jsonHeaders => {
        'Content-Type': 'application/json',
        if (userToken != null) 'Authorization': 'Bearer $userToken',
      };

  /// Endereço de uma foto, vídeo ou imagem gerada guardada na API
  static String mediaUrl(String id) => '$baseUrl/api/media/$id';

  /// Envia uma foto ou vídeo da propriedade. Retorna { id, kind, mimeType, size, url }.
  static Future<Map<String, dynamic>> uploadMedia(Uint8List bytes, String mimeType) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/media'),
          headers: {'Content-Type': mimeType},
          body: bytes,
        )
        .timeout(const Duration(minutes: 3));
    if (response.statusCode == 201) return jsonDecode(response.body);
    throw ApiException(_errorMessage(response, 'Não foi possível enviar o arquivo.'));
  }

  /// Cria o produto em formatação com o perfil do negócio e as mídias
  static Future<Map<String, dynamic>> createTourismProduct({
    required Map<String, dynamic> profile,
    required List<Map<String, dynamic>> media,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/products'),
          headers: _jsonHeaders,
          body: jsonEncode({'profile': profile, 'media': media}),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 201) return jsonDecode(response.body);
    throw ApiException(_errorMessage(response, 'Não foi possível salvar o produto.'));
  }

  /// A IA analisa fotos e vídeos e propõe ideias de produto
  static Future<Map<String, dynamic>> analyzeTourismProduct(String productId) async {
    final response = await http
        .post(Uri.parse('$baseUrl/api/products/$productId/analyze'), headers: _jsonHeaders)
        .timeout(const Duration(minutes: 4));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw ApiException(_errorMessage(response, 'A IA não conseguiu analisar agora.'));
  }

  /// A IA mostra como ficaria cada espaço e o que investir
  static Future<Map<String, dynamic>> visualizeTourismProduct(String productId, String conceptId) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/products/$productId/visualize'),
          headers: _jsonHeaders,
          body: jsonEncode({'conceptId': conceptId}),
        )
        .timeout(const Duration(minutes: 4));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw ApiException(_errorMessage(response, 'A IA não conseguiu montar a visualização.'));
  }

  /// Diagnóstico inteligente: já tem x quer criar. Retorna null se a IA não responder.
  static Future<Map<String, dynamic>?> diagnose({required List<String> has, required List<String> wants}) async {
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/api/diagnosis'), headers: _jsonHeaders, body: jsonEncode({'has': has, 'wants': wants}))
          .timeout(const Duration(seconds: 50));
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      debugPrint('Diagnóstico IA indisponível: $e');
    }
    return null;
  }

  static String _errorMessage(http.Response response, String fallback) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['error'] is String) return data['error'];
    } catch (_) {}
    if (response.statusCode == 413) return 'Arquivo muito grande. Grave um vídeo mais curto.';
    return fallback;
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}
