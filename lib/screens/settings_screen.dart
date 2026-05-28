import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoBlock = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _autoBlock = prefs.getBool('auto_block') ?? false;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        children: [
          _buildSectionHeader('General'),
          SwitchListTile(
            title: const Text('Auto-block Spam'),
            subtitle: const Text('Automatically reject calls from known spam numbers'),
            value: _autoBlock,
            activeThumbColor: AppTheme.cyan,
            onChanged: (val) {
              setState(() => _autoBlock = val);
              _saveSetting('auto_block', val);
            },
          ),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: Text(isDark ? 'High-Tech Dark Enabled' : 'Modern Light Enabled'),
            value: isDark,
            activeThumbColor: AppTheme.cyan,
            onChanged: (val) {
              themeProvider.toggleTheme(val);
            },
          ),
          const Divider(indent: 16, endIndent: 16, color: Colors.white10),
          _buildSectionHeader('Account'),
          ListTile(
            leading: const Icon(Icons.person_outline, color: AppTheme.cyan),
            title: const Text('Profile Settings'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help_outline, color: AppTheme.cyan),
            title: const Text('Help & Support'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppTheme.cyan),
            title: const Text('About CallNova'),
            subtitle: const Text('v1.0.0'),
            onTap: () {},
          ),
          const SizedBox(height: 40),
          Center(
            child: Opacity(
              opacity: 0.3,
              child: Column(
                children: [
                  const Icon(Icons.radar, size: 40, color: AppTheme.cyan),
                  const SizedBox(height: 8),
                  const Text('CALLNOVA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const Text('Securing your connections', style: TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.cyan,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          fontSize: 12,
        ),
      ),
    );
  }
}
