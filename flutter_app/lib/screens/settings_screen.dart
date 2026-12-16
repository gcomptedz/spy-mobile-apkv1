import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../services/permissions_service.dart';
import '../services/screenshot_service.dart';
import '../providers/monitoring_provider.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _serverUrlController;
  late TextEditingController _intervalController;
  Map<String, bool> _permissions = {};

  @override
  void initState() {
    super.initState();
    _serverUrlController = TextEditingController(text: AppConfig.getServerUrl());
    _intervalController = TextEditingController(
      text: AppConfig.getCollectionInterval().toString(),
    );
    _loadPermissions();
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    final perms = await PermissionsService.checkAllPermissions();
    setState(() {
      _permissions = perms;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Server Section
          Text(
            'SERVER',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _serverUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Server URL',
                      hintText: 'https://server.com',
                      prefixIcon: Icon(Icons.cloud),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _intervalController,
                    decoration: const InputDecoration(
                      labelText: 'Collection Interval (seconds)',
                      hintText: '120',
                      prefixIcon: Icon(Icons.timer),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Settings'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Permissions Section
          Text(
            'PERMISSIONS',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _buildPermissionTile(
                  'Location',
                  'Required to track GPS',
                  Icons.location_on,
                  _permissions['location'] ?? false,
                  () => PermissionsService.requestLocationPermission().then((_) => _loadPermissions()),
                ),
                const Divider(height: 1),
                _buildPermissionTile(
                  'Background Location',
                  'For continuous monitoring',
                  Icons.location_searching,
                  _permissions['locationAlways'] ?? false,
                  () => PermissionsService.requestLocationPermission().then((_) => _loadPermissions()),
                ),
                const Divider(height: 1),
                _buildPermissionTile(
                  'Storage',
                  'To save screenshots',
                  Icons.sd_storage,
                  _permissions['storage'] ?? false,
                  () => PermissionsService.requestStoragePermission().then((_) => _loadPermissions()),
                ),
                const Divider(height: 1),
                _buildPermissionTile(
                  'Camera',
                  'To capture images',
                  Icons.camera_alt,
                  _permissions['camera'] ?? false,
                  () => PermissionsService.requestCameraPermission().then((_) => _loadPermissions()),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Storage Section
          Text(
            'STORAGE',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.screenshot),
                  title: const Text('Screenshots'),
                  subtitle: FutureBuilder<double>(
                    future: ScreenshotService.getTotalScreenshotsSize(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text('${snapshot.data?.toStringAsFixed(2)} MB');
                      }
                      return const Text('Calculating...');
                    },
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: _deleteOldScreenshots,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cleaning_services),
                  title: const Text('Clear old data'),
                  subtitle: const Text('Remove data older than 7 days'),
                  onTap: _confirmCleanup,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Information Section
          Text(
            'INFORMATION',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_android),
                  title: const Text('Device ID'),
                  subtitle: Text(AppConfig.getDeviceId()),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      // TODO: Copy to clipboard
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('ID copied')),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('Version'),
                  subtitle: const Text('2.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('Technology'),
                  subtitle: const Text('Flutter / Dart'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Reset Button
          ElevatedButton.icon(
            onPressed: _confirmReset,
            icon: const Icon(Icons.refresh),
            label: const Text('Reset App'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionTile(
    String title,
    String subtitle,
    IconData icon,
    bool granted,
    VoidCallback onRequest,
  ) {
    return ListTile(
      leading: Icon(icon, color: granted ? Colors.green : Colors.grey),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: granted
          ? const Icon(Icons.check_circle, color: Colors.green)
          : TextButton(
              onPressed: onRequest,
              child: const Text('Allow'),
            ),
    );
  }

  Future<void> _saveSettings() async {
    final prefs = AppConfig.prefs;
    await prefs.setString('server_url', _serverUrlController.text);
    await prefs.setInt('collection_interval', int.parse(_intervalController.text));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _deleteOldScreenshots() async {
    final count = await ScreenshotService.deleteOldScreenshots(daysOld: 7);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$count old screenshots removed'),
        ),
      );
      setState(() {}); // Refresh UI
    }
  }

  Future<void> _confirmCleanup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Cleanup'),
        content: const Text(
          'This will remove all data older than 7 days. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _deleteOldScreenshots();
    }
  }

  Future<void> _confirmReset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset App'),
        content: const Text(
          'This will reset all settings and data. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final provider = context.read<MonitoringProvider>();
      provider.reset();
      await AppConfig.prefs.clear();
      await AppConfig.initialize();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('App reset successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}
