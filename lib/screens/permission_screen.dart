import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_theme.dart';
import '../services/native_service.dart';
import 'dart:io';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _phonePermission = false;
  bool _callLogPermission = false;
  bool _isScreeningRoleHeld = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final phoneStatus = await Permission.phone.status;
    
    bool screeningRole = false;
    if (Platform.isAndroid) {
      screeningRole = await NativeService.isCallScreeningRoleHeld();
    }

    setState(() {
      _phonePermission = phoneStatus.isGranted;
      _callLogPermission = phoneStatus.isGranted; // permission_handler groups these under .phone
      _isScreeningRoleHeld = screeningRole;
    });
  }

  Future<void> _requestPermissions() async {
    // 1. Request standard runtime permissions
    await [
      Permission.phone,
      Permission.contacts,
    ].request();

    // 2. On Android 10+, request the Call Screening Role
    if (Platform.isAndroid) {
      bool screeningRole = await NativeService.isCallScreeningRoleHeld();
      if (!screeningRole) {
        await NativeService.requestCallScreeningRole();
      }
    }

    await _checkPermissions();

    if (_phonePermission && _callLogPermission) {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBlue,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.security, size: 80, color: AppTheme.cyan),
                const SizedBox(height: 24),
                const Text(
                  'Full Protection Setup',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text(
                  'To block spam and show Caller ID, CallNova needs several system permissions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                _PermissionTile(
                  title: 'Phone & Call Logs',
                  subtitle: 'Identify numbers from your history',
                  isGranted: _phonePermission && _callLogPermission,
                  icon: Icons.call,
                ),
                const SizedBox(height: 16),
                _PermissionTile(
                  title: 'Call Screening',
                  subtitle: 'Enable system-level spam blocking',
                  isGranted: _isScreeningRoleHeld,
                  icon: Icons.shield,
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _requestPermissions,
                    child: const Text('Enable Protection'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                  child: const Text('I\'ll do it later', style: TextStyle(color: AppTheme.cyan)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isGranted;
  final IconData icon;

  const _PermissionTile({
    required this.title,
    required this.subtitle,
    required this.isGranted,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: isGranted ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
          child: Icon(icon, color: isGranted ? Colors.green : Colors.orange),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
        if (isGranted) const Icon(Icons.check_circle, color: Colors.green),
      ],
    );
  }
}
