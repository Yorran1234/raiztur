import 'package:flutter/material.dart';

import '../models/credit_offer.dart';
import '../screens/credit_marketplace_screen.dart';
import '../screens/credit_request_page.dart';
import '../screens/profile_page.dart';
import '../screens/credit_tracking_page.dart';
import '../screens/fama_plan_screen.dart';
import '../screens/journey_screen.dart';
import '../screens/property_management_screen.dart';
import '../widgets/flow_ui.dart';
import 'flow_controller.dart';

/// As três funcionalidades da tela inicial e os atalhos entre elas.
class AppFlows {
  static FlowController get _c => FlowController.instance;

  /// 🟢 Crescer meu negócio: jornada, diagnóstico, produto, regulamentação, aulas
  static void openCrescer() => _c.openSession(
        id: 'crescer',
        title: 'Crescer meu negócio',
        icon: Icons.trending_up_rounded,
        color: HubColors.green,
        root: () => FlowEntry(id: 'jornada', title: 'Crescer meu negócio', builder: (_) => const JourneyScreen()),
      );

  /// 🟡 Crédito
  static void openCredito() => _c.openSession(
        id: 'credito',
        title: 'Crédito',
        icon: Icons.account_balance_wallet_rounded,
        color: HubColors.goldEnd,
        root: () => FlowEntry(id: 'credito', title: 'Crédito', builder: (_) => const CreditMarketplaceScreen()),
      );

  /// 🟢 Minha pousada (mesmo verde de Crescer)
  static void openPousada() => _c.openSession(
        id: 'pousada',
        title: 'Minha pousada',
        icon: Icons.cottage_rounded,
        color: HubColors.green,
        root: () => FlowEntry(id: 'pousada', title: 'Minha pousada', builder: (_) => const PropertyManagementScreen()),
      );

  /// 👤 Perfil: abre dentro do fluxo (barras continuam na tela), por cima do
  /// que está em andamento. Ao fechar, volta para a etapa onde a pessoa estava.
  static void openPerfil() => _c.openSession(
        id: 'perfil',
        title: 'Meu perfil',
        icon: Icons.person_rounded,
        color: HubColors.green,
        overlay: true,
        root: () => FlowEntry(id: 'perfil', title: 'Meu perfil', builder: (_) => const ProfilePage()),
      );

  /// Abre "Meu plano" (hoje x com o plano) dentro de Minha pousada
  static void openPlano() {
    openPousada();
    if (_c.currentEntry?.id != 'plano') {
      _c.push(FlowEntry(id: 'plano', title: 'Meu plano', builder: (_) => const FamaPlanScreen()));
    }
  }

  /// Abre o acompanhamento dos pedidos dentro de Crédito
  static void openTracking() {
    openCredito();
    if (_c.currentEntry?.id != 'acompanhamento') {
      _c.push(FlowEntry(id: 'acompanhamento', title: 'Meus pedidos', builder: (_) => const CreditTrackingPage()));
    }
  }

  /// Abre um pedido de crédito dentro de Crédito
  static void openCreditRequest(CreditOffer offer, {double? initialAmount}) {
    openCredito();
    _c.push(FlowEntry(id: 'pedido', title: 'Pedir crédito', builder: (_) => CreditRequestPage(offer: offer, initialAmount: initialAmount)));
  }
}
