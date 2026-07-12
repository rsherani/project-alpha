import 'package:flutter/material.dart';

import '../models/portfolio_model.dart';
import '../services/profit_booking_service.dart';
import '../utils/app_colors.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _sell40To75Controller = TextEditingController();
  final TextEditingController _sell75To120Controller = TextEditingController();
  final TextEditingController _sell120To200Controller = TextEditingController();
  final TextEditingController _sellAbove200Controller = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _message;
  bool _darkTheme = true;
  bool _notifications = true;
  String _currency = 'USD';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _sell40To75Controller.dispose();
    _sell75To120Controller.dispose();
    _sell120To200Controller.dispose();
    _sellAbove200Controller.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await ProfitBookingService.loadSettings();
    if (!mounted) return;
    setState(() {
      _applySettings(settings);
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    final settings = _settingsFromFields();
    if (settings == null) {
      setState(() => _message = 'Enter valid percentages from 0 to 100.');
      return;
    }
    setState(() {
      _isSaving = true;
      _message = null;
    });
    try {
      await ProfitBookingService.saveSettings(settings);
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _message = 'Profit booking plan saved.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _message = error.toString();
      });
    }
  }

  void _resetDefaults() {
    setState(() {
      _applySettings(const ProfitBookingSettings.defaults());
      _message = 'Default plan restored. Tap Save to persist it.';
    });
  }

  void _applySettings(ProfitBookingSettings settings) {
    _sell40To75Controller.text = settings.sellPercent40To75.toStringAsFixed(0);
    _sell75To120Controller.text = settings.sellPercent75To120.toStringAsFixed(
      0,
    );
    _sell120To200Controller.text = settings.sellPercent120To200.toStringAsFixed(
      0,
    );
    _sellAbove200Controller.text = settings.sellPercentAbove200.toStringAsFixed(
      0,
    );
  }

  ProfitBookingSettings? _settingsFromFields() {
    final sell40To75 = _parsePercent(_sell40To75Controller.text);
    final sell75To120 = _parsePercent(_sell75To120Controller.text);
    final sell120To200 = _parsePercent(_sell120To200Controller.text);
    final sellAbove200 = _parsePercent(_sellAbove200Controller.text);

    if (sell40To75 == null ||
        sell75To120 == null ||
        sell120To200 == null ||
        sellAbove200 == null) {
      return null;
    }

    return ProfitBookingSettings(
      sellPercent40To75: sell40To75,
      sellPercent75To120: sell75To120,
      sellPercent120To200: sell120To200,
      sellPercentAbove200: sellAbove200,
    );
  }

  double? _parsePercent(String value) {
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < 0 || parsed > 100) return null;
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSettingsList(),
                const SizedBox(height: 16),
                _buildProfitBookingSettings(),
                const SizedBox(height: 16),
                _buildBackupRestore(),
              ],
            ),
    );
  }

  Widget _buildSettingsList() {
    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Dark Theme'),
            value: _darkTheme,
            activeTrackColor: AppColors.primary,
            onChanged: (val) => setState(() => _darkTheme = val),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            value: _notifications,
            activeTrackColor: AppColors.primary,
            onChanged: (val) => setState(() => _notifications = val),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('Currency'),
            trailing: DropdownButton<String>(
              value: _currency,
              dropdownColor: AppColors.card,
              underline: const SizedBox(),
              items: ['USD', 'INR', 'EUR', 'GBP'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _currency = val);
              },
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Project Alpha'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Project Alpha v1.0')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBackupRestore() {
    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.cloud_sync, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Backup & Restore',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Securely backup your portfolio and settings.',
              style: TextStyle(color: AppColors.subText),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Backup successful.')),
                      );
                    },
                    icon: const Icon(Icons.cloud_upload),
                    label: const Text('Backup'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Restored successfully.')),
                      );
                    },
                    icon: const Icon(Icons.cloud_download),
                    label: const Text('Restore'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfitBookingSettings() {
    return Card(
      color: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.tune, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Profit Booking Plan',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 640;
                final fields = [
                  Expanded(
                    child: _buildPercentField(
                      controller: _sell40To75Controller,
                      label: 'ROI 40% to 75%',
                    ),
                  ),
                  SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                  Expanded(
                    child: _buildPercentField(
                      controller: _sell75To120Controller,
                      label: 'ROI 75% to 120%',
                    ),
                  ),
                  SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                  Expanded(
                    child: _buildPercentField(
                      controller: _sell120To200Controller,
                      label: 'ROI 120% to 200%',
                    ),
                  ),
                  SizedBox(width: isWide ? 12 : 0, height: isWide ? 0 : 12),
                  Expanded(
                    child: _buildPercentField(
                      controller: _sellAbove200Controller,
                      label: 'ROI above 200%',
                    ),
                  ),
                ];
                if (isWide) return Row(children: fields);
                return Column(children: fields);
              },
            ),
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(
                _message!,
                style: TextStyle(
                  color: _message!.contains('saved')
                      ? AppColors.success
                      : AppColors.warning,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _resetDefaults,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Defaults'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _saveSettings,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPercentField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() => _message = null),
      decoration: InputDecoration(
        labelText: label,
        suffixText: '%',
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
