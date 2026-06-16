import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/wallet_content.dart';
import 'package:flutter/material.dart';

class HelperWalletScreen extends StatelessWidget {
  const HelperWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HelperShell(title: 'Wallet', child: WalletContent());
  }
}
