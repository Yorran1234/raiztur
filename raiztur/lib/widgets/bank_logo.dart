import 'package:flutter/material.dart';

import '../theme/raiztur_theme.dart';

/// Caminho do logo oficial do banco, quando existe.
String? bankLogoAsset(String bankName) {
  final n = bankName.toLowerCase();
  if (n.contains('sicredi')) return 'assets/banks/sicredi.png';
  if (n.contains('caixa')) return 'assets/banks/caixa.png';
  if (n.contains('santander')) return 'assets/banks/santander.png';
  if (n.contains('brasil') || n == 'bb') return 'assets/banks/banco_do_brasil.png';
  return null;
}

/// Logo do banco numa placa branca; sem logo, mostra o ícone de banco.
class BankLogo extends StatelessWidget {
  final String bankName;
  final double size;
  const BankLogo({super.key, required this.bankName, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final asset = bankLogoAsset(bankName);
    final fallback = Icon(Icons.account_balance_rounded, color: RaizTurTheme.forestGreen, size: size * 0.55);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RaizTurTheme.borderLight),
      ),
      child: asset == null
          ? fallback
          : ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(asset, fit: BoxFit.contain, semanticLabel: bankName, errorBuilder: (c, e, s) => fallback),
            ),
    );
  }
}
