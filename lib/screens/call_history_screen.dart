import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:call_log/call_log.dart';
import '../providers/call_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/loading_overlay.dart';

import 'insights_screen.dart';

class CallHistoryView extends StatelessWidget {
  const CallHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CallProvider>();

    return LoadingOverlay(
      isLoading: provider.isLoading && provider.recentCalls.isEmpty,
      child: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.cyan,
          onRefresh: provider.fetchRecentCalls,
          child: provider.recentCalls.isEmpty && !provider.isLoading
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                  itemCount: provider.recentCalls.length,
                  itemBuilder: (context, index) => _CallLogTile(entry: provider.recentCalls[index]),
                ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: constraints.maxHeight,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history, size: 64, color: Colors.white.withValues(alpha: 0.2)),
              const SizedBox(height: 16),
              const Text('No recent calls found.', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CallLogTile extends StatelessWidget {
  final CallLogEntry entry;
  const _CallLogTile({required this.entry});

  void _handleNavigation(BuildContext context) async {
    final provider = context.read<CallProvider>();
    final caller = await provider.lookupNumber(entry.number ?? '');
    
    if (caller != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InsightsScreen(
            phoneNumber: caller,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.fromMillisecondsSinceEpoch(entry.timestamp ?? 0);
    final timeStr = DateFormat('MMM d, HH:mm').format(date);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: AppTheme.secondaryBlue, borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _handleNavigation(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _buildCallTypeIcon(entry.callType),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name ?? entry.number ?? 'Unknown',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            entry.number ?? '',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('• $timeStr', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.info_outline, color: AppTheme.cyan, size: 20),
                    onPressed: () => _handleNavigation(context),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.report_gmailerrorred, color: Colors.redAccent, size: 20),
                    onPressed: () => Navigator.pushNamed(context, '/report', arguments: entry.number),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCallTypeIcon(CallType? type) {
    IconData icon;
    Color color;
    switch (type) {
      case CallType.incoming: icon = Icons.call_received; color = Colors.greenAccent; break;
      case CallType.outgoing: icon = Icons.call_made; color = AppTheme.cyan; break;
      case CallType.missed: icon = Icons.call_missed; color = Colors.redAccent; break;
      default: icon = Icons.call; color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 18),
    );
  }
}
