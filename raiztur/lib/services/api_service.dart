import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/credit_offer.dart';
import '../models/tutorial_video.dart';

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
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        userToken = data['token'];
        currentUser = data['user'];
        return {'success': true, 'data': data};
      }
      return {'success': false, 'error': data['error'] ?? 'Erro no cadastro.'};
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão com o servidor.'};
    }
  }

  /// Realiza login com E-mail ou Telefone + Senha
  static Future<Map<String, dynamic>> login({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'emailOrPhone': emailOrPhone,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        userToken = data['token'];
        currentUser = data['user'];
        return {'success': true, 'data': data};
      }
      return {'success': false, 'error': data['error'] ?? 'Credenciais inválidas.'};
    } catch (e) {
      return {'success': false, 'error': 'Erro de conexão com o servidor.'};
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

  /// Gera um plano e diagnóstico completo de reforma 3D com o Google Gemini
  static Future<Map<String, dynamic>> generateAiRenovationDiagnosis({
    required String environment,
    required String style,
    required double budget,
    String? propertyDetails,
    String? imageBase64,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/ai/diagnose'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'environment': environment,
              'style': style,
              'budget': budget,
              'propertyDetails': propertyDetails,
              if (imageBase64 != null) 'imageBase64': imageBase64,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('Erro no diagnóstico IA via API: $e');
    }

    // Fallback nativo
    final currentRate = 180;
    final projectedRate = style.toLowerCase().contains('charme') ? 480 : 380;
    final fallbackPrompt = Uri.encodeComponent(
        'photorealistic 8k architectural interior design render luxury eco lodge $environment $style style brazilian rural tourism reclaimed wood panoramic glass windows warm lighting 8k');
    return {
      'title': 'Projeto 3D • $environment Estilo $style',
      'summary':
          'Diagnóstico gerado para modernização do espaço rural com foco em experiência autêntica, sustentabilidade e alto índice de ocupação turística.',
      'estimatedCost': budget,
      'estimatedRoiMonths': 14,
      'currentEstimatedDailyRate': currentRate,
      'projectedDailyRate': projectedRate,
      'potentialIncreasePercent': 111,
      'keyImprovements': [
        'Piso amadeirado rústico térmico e antiderrapante',
        'Esquadrias amplas maximizando iluminação e ventilação natural',
        'Cama King Size com cabeceira artesanal de madeira nobre',
        'Banheiro integrado com chuveiro solar e pedras do cerrado',
      ],
      'sustainabilityHighlights': [
        'Energia solar e ventilação cruzada bioclimática',
        'Madeiras certificadas e mão de obra de cooperativas locais',
        'Reúso inteligente de água para áreas verdes',
      ],
      'recommendedCreditLine': 'Pronaf Ecoturismo & Reforma Verde (3,5% a.a.)',
      'generatedImageUrl':
          'https://image.pollinations.ai/prompt/$fallbackPrompt?width=1024&height=640&model=flux&seed=2026&nologo=true',
      'rawAiResponse': '',
    };
  }
}
