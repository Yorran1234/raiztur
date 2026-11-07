import 'package:flutter/material.dart';

/// Navegação do app em forma de fluxo de cards.
///
/// O [FlowController] é o gerenciador central: guarda as "sessões" de cada
/// funcionalidade (Crescer, Crédito, Pousada), a pilha de etapas de cada uma,
/// o caminho percorrido e o sentido da última transição. Como as etapas
/// continuam montadas enquanto estão na pilha, os dados preenchidos ficam
/// guardados ao voltar, ao ir para o Início ou ao abrir as Configurações.

/// Sentido das transições. false = ao avançar, a tela atual sai pela
/// esquerda e a nova entra pela direita (padrão do Android/iOS); ao voltar,
/// o contrário. true = sentido invertido (nova tela entra pela esquerda).
const bool kForwardEntersFromLeft = false;

/// Duração e curva das transições entre etapas.
const Duration kFlowDuration = Duration(milliseconds: 320);
const Curve kFlowCurve = Curves.easeInOutCubic;

/// Uma etapa na pilha de uma sessão.
class FlowEntry {
  final String id;
  final String title;
  final WidgetBuilder builder;

  /// Tratamento de "voltar" dentro da própria etapa (passos internos).
  /// Retorna true quando a etapa voltou um passo internamente.
  bool Function()? backHandler;

  /// Texto curto de progresso (ex.: "Passo 3 de 7"), para "Continuar de onde parei".
  final ValueNotifier<String?> status = ValueNotifier(null);

  late final Widget child = Builder(builder: builder);

  FlowEntry({required this.id, required this.title, required this.builder});
}

/// Uma funcionalidade aberta (ex.: Crédito) com sua pilha de etapas.
class FlowSession {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<FlowEntry> stack = [];

  /// Sessão "por cima" (ex.: Perfil): ao fechar, volta para onde estava.
  final bool overlay;

  /// Sessão que estava aberta quando esta (overlay) foi aberta.
  String? returnTo;
  FlowSession({required this.id, required this.title, required this.icon, required this.color, this.overlay = false});
}

class FlowController extends ChangeNotifier {
  FlowController._();
  static final FlowController instance = FlowController._();

  final Map<String, FlowSession> sessions = {};

  /// Sessão visível (null = tela inicial)
  String? activeSession;

  /// Sentido da última troca (para a animação)
  bool lastWasForward = true;

  /// Contador de trocas, para o host saber que precisa animar
  int transition = 0;

  FlowSession? get current => activeSession == null ? null : sessions[activeSession];
  FlowEntry? get currentEntry => current?.stack.isNotEmpty == true ? current!.stack.last : null;

  /// Sessões que têm algo em andamento (para "Continuar de onde parei")
  List<FlowSession> get inProgress => sessions.values.where((s) => !s.overlay && (s.stack.length > 1 || (s.stack.isNotEmpty && s.stack.first.status.value != null))).toList();

  void _changed({required bool forward}) {
    lastWasForward = forward;
    transition++;
    notifyListeners();
  }

  /// Abre (ou retoma) uma funcionalidade. Se já existe, volta para onde parou.
  void openSession({required String id, required String title, required IconData icon, required Color color, required FlowEntry Function() root, bool overlay = false}) {
    final s = sessions.putIfAbsent(id, () => FlowSession(id: id, title: title, icon: icon, color: color, overlay: overlay));
    if (s.stack.isEmpty) s.stack.add(root());
    if (s.overlay && activeSession != id) s.returnTo = activeSession;
    activeSession = id;
    _changed(forward: true);
  }

  /// Avança para uma nova etapa na sessão atual.
  void push(FlowEntry entry) {
    final s = current;
    if (s == null) return;
    s.stack.add(entry);
    _changed(forward: true);
  }

  /// Troca a etapa atual por outra (ex.: pedido enviado → acompanhamento).
  void replace(FlowEntry entry) {
    final s = current;
    if (s == null || s.stack.isEmpty) return;
    s.stack.removeLast();
    s.stack.add(entry);
    _changed(forward: true);
  }

  /// Fecha a etapa atual. Na primeira etapa da sessão, volta para o Início.
  void pop() {
    final s = current;
    if (s == null) return;
    if (s.stack.length > 1) {
      s.stack.removeLast();
    } else {
      // sessão por cima (Perfil) volta para onde a pessoa estava
      activeSession = s.overlay && sessions.containsKey(s.returnTo) ? s.returnTo : null;
    }
    _changed(forward: false);
  }

  /// Volta um passo: primeiro dentro da etapa, depois na pilha, depois Início.
  /// Retorna false quando já está no Início (o sistema pode fechar o app).
  bool back() {
    if (activeSession == null) return false;
    final handled = currentEntry?.backHandler?.call() ?? false;
    if (!handled) pop();
    return true;
  }

  /// Volta para uma etapa do caminho (índice na pilha da sessão).
  void popTo(int index) {
    final s = current;
    if (s == null || index < 0 || index >= s.stack.length - 1) return;
    s.stack.removeRange(index + 1, s.stack.length);
    _changed(forward: false);
  }

  /// Vai para o Início sem apagar o que está em andamento.
  void goHome() {
    if (activeSession == null) return;
    activeSession = null;
    _changed(forward: false);
  }

  /// Encerra uma funcionalidade (descarta a pilha).
  void closeSession(String id) {
    sessions.remove(id);
    if (activeSession == id) activeSession = null;
    _changed(forward: false);
  }

  /// Ao sair da conta: descarta tudo o que estava em andamento.
  void clearAll() => reset();

  /// Volta ao estado inicial (também usado nos testes).
  void reset() {
    sessions.clear();
    activeSession = null;
    lastWasForward = true;
    transition = 0;
    notifyListeners();
  }
}

/// Dá às etapas acesso à sua [FlowEntry] (para voltar e informar progresso).
class FlowEntryScope extends InheritedWidget {
  final FlowEntry entry;
  const FlowEntryScope({super.key, required this.entry, required super.child});

  static FlowEntry? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<FlowEntryScope>()?.entry;

  @override
  bool updateShouldNotify(FlowEntryScope oldWidget) => entry != oldWidget.entry;
}

/// Atalhos usados pelas telas. Funcionam também fora do fluxo (ex.: testes),
/// usando o Navigator comum.
class FlowNav {
  static bool inFlow(BuildContext context) => FlowEntryScope.maybeOf(context) != null;

  /// Registra o "voltar" interno da etapa (passos dentro da mesma tela).
  static void onBack(BuildContext context, bool Function() handler) {
    FlowEntryScope.maybeOf(context)?.backHandler = handler;
  }

  /// Informa o progresso da etapa, para o card "Continuar de onde parei".
  static void reportStatus(BuildContext context, String? label) {
    final e = FlowEntryScope.maybeOf(context);
    if (e == null || e.status.value == label) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => e.status.value = label);
  }

  /// Avança para uma nova etapa.
  static void push(BuildContext context, {required String id, required String title, required WidgetBuilder builder}) {
    if (inFlow(context)) {
      FlowController.instance.push(FlowEntry(id: id, title: title, builder: builder));
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: builder));
    }
  }

  static void replace(BuildContext context, {required String id, required String title, required WidgetBuilder builder}) {
    if (inFlow(context)) {
      FlowController.instance.replace(FlowEntry(id: id, title: title, builder: builder));
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: builder));
    }
  }

  /// Fecha a etapa atual (volta para a anterior ou para o Início).
  static void close(BuildContext context) {
    if (inFlow(context)) {
      FlowController.instance.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  /// Voltar a partir da primeira tela de uma funcionalidade.
  static void exit(BuildContext context) {
    if (inFlow(context)) {
      FlowController.instance.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }
}
