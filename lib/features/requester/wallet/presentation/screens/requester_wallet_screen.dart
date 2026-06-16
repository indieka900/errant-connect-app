import 'package:errantconnect_mobile/features/shared/presentation/widgets/role_shell.dart';
import 'package:errantconnect_mobile/features/shared/presentation/widgets/wallet_content.dart';
import 'package:flutter/material.dart';

class RequesterWalletScreen extends StatelessWidget {
  const RequesterWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RequesterShell(title: 'Wallet', child: WalletContent());
  }
}
