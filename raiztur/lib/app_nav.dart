import 'package:flutter/foundation.dart';

/// Aba ativa do app; permite que a jornada leve o produtor às outras abas.
class AppNav {
  static const inicio = 0;
  static const credito = 1;
  static const produto = 2;
  static const edutur = 3;
  static const pousada = 4;

  static final ValueNotifier<int> tab = ValueNotifier(inicio);

  static void go(int index) => tab.value = index;
}
