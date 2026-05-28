import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/phone_number.dart';
import '../providers/call_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/loading_overlay.dart';

class DetailsScreen extends StatefulWidget {
  final String phoneNumber;

  const DetailsScreen({super.key, required this.phoneNumber});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  PhoneNumber? _details;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final provider = context.read<CallProvider>();
    final result = await provider.lookupNumber(widget.phoneNumber);
    if (mounted) {
      setState(() {
        _details = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBlue,
      appBar: AppBar(
        title: const Text('INSIGHTS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: LoadingOverlay(
          isLoading: _isLoading,
          child: _details == null && !_isLoading
              ? const Center(child: Text('Data not available', style: TextStyle(color: Colors.white)))
              : _details == null
                  ? const SizedBox()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      child: Column(
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 32),
                          if (_details!.business != null) ...[
                            _buildBusinessCard(),
                            const SizedBox(height: 24),
                          ],
                          _buildScoreSection(),
                          const SizedBox(height: 24),
                          _buildStatsSection(),
                          const SizedBox(height: 32),
                          _buildActionButtons(),
                          const SizedBox(height: 40), // Bottom padding
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final isSpam = _details!.isSpam;
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 90,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSpam ? Colors.red.withValues(alpha: 0.1) : AppTheme.cyan.withValues(alpha: 0.1),
                boxShadow: [
                  BoxShadow(
                    color: (isSpam ? Colors.red : AppTheme.cyan).withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  )
                ],
              ),
            ),
            Icon(
              isSpam ? Icons.gpp_bad_rounded : Icons.verified_user_rounded,
              size: 48,
              color: isSpam ? Colors.redAccent : AppTheme.cyan,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _details!.displayName.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.white),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          _details!.phoneNumber,
          style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.5), letterSpacing: 2),
        ),
      ],
    );
  }

  Widget _buildBusinessCard() {
    final biz = _details!.business!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.cyan.withValues(alpha: 0.15), Colors.transparent],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cyan.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.business_center_rounded, color: AppTheme.cyan, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        biz.name, 
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (biz.isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, color: AppTheme.cyan, size: 14),
                    ],
                  ],
                ),
                Text(
                  biz.category, 
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (biz.website != null) 
                  Text(
                    biz.website!, 
                    style: const TextStyle(color: AppTheme.cyan, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildScoreSection() {
    final score = _details!.spamScore.toDouble();
    final color = _getScoreColor(_details!.spamScore);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.secondaryBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text(
            'RISK LEVEL',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 0,
                    centerSpaceRadius: 55,
                    startDegreeOffset: 270,
                    sections: [
                      PieChartSectionData(
                        color: color,
                        value: score,
                        radius: 10,
                        showTitle: false,
                        badgeWidget: _buildGlowPoint(color),
                        badgePositionPercentageOffset: 1,
                      ),
                      PieChartSectionData(
                        color: Colors.white.withValues(alpha: 0.05),
                        value: 100 - score,
                        radius: 6,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${score.toInt()}%',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
                    ),
                    Text(
                      _details!.isSpam ? 'SPAM' : 'SAFE',
                      style: TextStyle(fontSize: 9, color: color.withValues(alpha: 0.7), letterSpacing: 2),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowPoint(Color color) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 2)
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.secondaryBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REPORT HISTORY',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 100,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 20,
                barTouchData: BarTouchData(enabled: false),
                titlesData: const FlTitlesData(show: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _makeGroupData(0, 5),
                  _makeGroupData(1, 10),
                  _makeGroupData(2, 15),
                  _makeGroupData(3, 8),
                  _makeGroupData(4, 12),
                  _makeGroupData(5, 18),
                  _makeGroupData(6, _details!.reportCount > 20 ? 20 : _details!.reportCount.toDouble()),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniStat('Category', _details!.category),
              _buildMiniStat('Reports', _details!.reportCount.toString()),
              _buildMiniStat('Status', _details!.isSpam ? 'Flagged' : 'Verified'),
            ],
          )
        ],
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: x == 6 ? (_details!.isSpam ? Colors.redAccent : AppTheme.cyan) : Colors.white.withValues(alpha: 0.1),
          width: 10,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.3)), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.call_rounded, size: 20),
                label: const Text('CALL'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.message_rounded, size: 20),
                label: const Text('SMS'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/report', arguments: _details!.phoneNumber),
            icon: const Icon(Icons.shield_outlined, size: 20),
            label: const Text('BLOCK & REPORT SPAM'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              elevation: 4,
              shadowColor: Colors.redAccent.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(int score) {
    if (score < 20) return AppTheme.cyan;
    if (score < 60) return Colors.orangeAccent;
    return Colors.redAccent;
  }
}
