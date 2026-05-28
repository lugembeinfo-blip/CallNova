import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/call_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/loading_overlay.dart';

class ReportScreen extends StatefulWidget {
  final String? initialNumber;
  const ReportScreen({super.key, this.initialNumber});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numberController;
  final TextEditingController _nameController = TextEditingController();
  String _selectedCategory = 'Telemarketing';

  final List<String> _categories = [
    'Telemarketing',
    'Fraud/Scam',
    'Debt Collection',
    'Political',
    'Prank Call',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(text: widget.initialNumber);
  }

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submitReport() async {
    if (_formKey.currentState!.validate()) {
      final success = await context.read<CallProvider>().reportSpam(
        _numberController.text,
        _selectedCategory,
        _nameController.text.isEmpty ? null : _nameController.text,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Report submitted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to submit report. Is the server running?'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: context.watch<CallProvider>().isLoading,
      child: Scaffold(
        backgroundColor: AppTheme.darkBlue,
        appBar: AppBar(title: const Text('REPORT SPAM')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'IDENTIFY THREATS',
                    style: TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                  const Text(
                    'Help the community by reporting suspicious numbers.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _numberController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone, color: AppTheme.cyan),
                    ),
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Caller Name (Optional)',
                      prefixIcon: Icon(Icons.person_outline, color: AppTheme.cyan),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    dropdownColor: AppTheme.secondaryBlue,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Spam Category',
                    ),
                    items: _categories.map((cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(cat),
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _submitReport,
                      child: const Text('SUBMIT REPORT'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
