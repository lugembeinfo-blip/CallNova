import 'package:flutter/material.dart';
import '../models/phone_number.dart';
import '../theme/app_theme.dart';

class SpamCard extends StatelessWidget {
  final PhoneNumber phoneNumber;

  const SpamCard({super.key, required this.phoneNumber});

  @override
  Widget build(BuildContext context) {
    final color = phoneNumber.isSpam ? Colors.redAccent : AppTheme.cyan;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.secondaryBlue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, '/insights', arguments: phoneNumber),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(phoneNumber.isSpam ? Icons.warning_rounded : Icons.verified_user, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(phoneNumber.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(phoneNumber.phoneNumber, style: const TextStyle(color: Colors.white38, fontSize: 13), maxLines: 1),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildRiskIndicator(color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRiskIndicator(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: Text('${phoneNumber.spamScore}%', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
        const SizedBox(height: 4),
        Text(phoneNumber.category.toUpperCase(), style: const TextStyle(fontSize: 9, color: Colors.white24, letterSpacing: 1, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
