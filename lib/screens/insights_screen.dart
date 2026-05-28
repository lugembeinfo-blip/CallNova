import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/phone_number.dart';
import '../theme/app_theme.dart';

class InsightsScreen extends StatelessWidget {
  final PhoneNumber phoneNumber;

  const InsightsScreen({super.key, required this.phoneNumber});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = phoneNumber.isSpam ? Colors.redAccent : AppTheme.cyan;

    return Scaffold(
      backgroundColor: AppTheme.darkBlue,
      appBar: AppBar(title: const Text('INSIGHTS')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildAvatar(color),
              const SizedBox(height: 24),
              Text(phoneNumber.displayName.toUpperCase(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text(phoneNumber.phoneNumber, style: const TextStyle(fontSize: 18, color: Colors.white38, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              _buildStatusBadge(color),
              const SizedBox(height: 40),
              _buildStatsRow(),
              const SizedBox(height: 40),
              _buildActionsGrid(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Color color) {
    return Container(
      width: 120, height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.1),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 30, spreadRadius: 5)],
      ),
      child: Center(
        child: Icon(phoneNumber.isSpam ? Icons.gpp_bad_rounded : Icons.person_rounded, size: 60, color: color),
      ),
    );
  }

  Widget _buildStatusBadge(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(phoneNumber.isSpam ? "SPAM DETECTED" : "VERIFIED CALLER", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.secondaryBlue, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem("Category", phoneNumber.category),
          _statItem("Risk", "${phoneNumber.spamScore}%"),
          _statItem("Reports", phoneNumber.reportCount.toString()),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildActionsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 2.5,
      children: [
        _actionBtn(Icons.call, "CALL", () => _launchUrl("tel:${phoneNumber.phoneNumber}")),
        _actionBtn(Icons.message, "SMS", () => _launchUrl("sms:${phoneNumber.phoneNumber}")),
        _actionBtn(Icons.chat, "WHATSAPP", () => _launchUrl("https://wa.me/${phoneNumber.phoneNumber.replaceAll("+", "")}")),
        _actionBtn(Icons.report, "REPORT", () => Navigator.pushNamed(context, '/report', arguments: phoneNumber.phoneNumber)),
      ],
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white10, foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
      ),
    );
  }
}
