import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Getting started', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Complete phone verification before posting or applying to tasks.'),
          SizedBox(height: 16),
          Text('Payments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Fund task escrow with M-Pesa. Wallet top-ups and withdrawals are available from your dashboard.'),
          SizedBox(height: 16),
          Text('Verification', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('ID verification unlocks high-value tasks and broader helper coverage. Submit documents from Settings.'),
          SizedBox(height: 16),
          Text('Disputes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Open a dispute from the task detail screen and upload evidence while the case is reviewed.'),
        ],
      ),
    );
  }
}