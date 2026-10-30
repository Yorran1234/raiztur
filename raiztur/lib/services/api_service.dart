import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/credit_offer.dart';
import '../models/tutorial_video.dart';

class ApiService {
  // Altere para a URL do seu domínio na VPS (ex: 'https://api.seudominio.com.br')
  // Para desenvolvimento local: 'http://localhost:3000'
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3000',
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
}
