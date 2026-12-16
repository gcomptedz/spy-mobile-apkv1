import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/monitoring_provider.dart';
import '../services/monitoring_service.dart';
import '../services/permissions_service.dart';
import '../config/app_config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spy Monitor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showAboutDialog,
          ),
        ],
      ),
      body: Consumer<MonitoringProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(
                          provider.isMonitoring
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 64,
                          color: provider.isMonitoring
                              ? Colors.green
                              : Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          provider.isMonitoring
                              ? 'MONITORING ACTIVE'
                              : 'MONITORING INACTIVE',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: provider.isMonitoring
                                    ? Colors.green
                                    : Colors.grey,
                              ),
                        ),
                        if (provider.isMonitoring) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Collecting data every ${AppConfig.getCollectionInterval()}s',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Primary Action Button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _toggleMonitoring,
                  icon: Icon(
                    provider.isMonitoring ? Icons.stop : Icons.play_arrow,
                  ),
                  label: Text(
                    provider.isMonitoring ? 'STOP' : 'START',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: provider.isMonitoring
                        ? Colors.red
                        : Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                ),

                const SizedBox(height: 24),

                // Statistics
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Collections',
                        provider.collectionCount.toString(),
                        Icons.data_usage,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        'Device ID',
                        AppConfig.getDeviceId().substring(0, 8),
                        Icons.phone_android,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Last Collection
                if (provider.lastData != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.schedule, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Last Collection',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const Divider(),
                          _buildDataRow(
                            'Timestamp',
                            _formatTimestamp(provider.lastData!['timestamp']),
                          ),
                          if (provider.lastData!['location'] != null)
                            _buildDataRow(
                              'Location',
                              '${provider.lastData!['location']['latitude']?.toStringAsFixed(4)}, '
                              '${provider.lastData!['location']['longitude']?.toStringAsFixed(4)}',
                            ),
                          if (provider.lastData!['network'] != null)
                            _buildDataRow(
                              'Connection',
                              provider.lastData!['network']['connectionType'] ?? 'N/A',
                            ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Error Message
                if (provider.error != null)
                  Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              provider.error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dt = DateTime.parse(timestamp);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} '
             '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return timestamp;
    }
  }

  Future<void> _toggleMonitoring() async {
    final provider = context.read<MonitoringProvider>();

    if (provider.isMonitoring) {
      // Stop monitoring
      await MonitoringService.stopMonitoring();
      provider.setMonitoring(false);
      provider.addLog('Monitoring stopped');
    } else {
      // Check permissions before starting
      setState(() => _isLoading = true);

      final hasPermissions = await PermissionsService.requestAllPermissions();

      if (!hasPermissions) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Required permissions were not granted'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Start monitoring
      await MonitoringService.startMonitoring(
        onDataCollected: (data) {
          provider.updateLastData(data);
          provider.incrementCollectionCount();
        },
        onError: (error) {
          provider.setError(error);
        },
      );

      provider.setMonitoring(true);
      provider.addLog('Monitoring started');

      setState(() => _isLoading = false);
    }
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Spy Monitor',
      applicationVersion: '2.0.0',
      applicationIcon: const Icon(Icons.monitor, size: 48),
      children: [
        const Text(
          'Robust and professional mobile monitoring app.\n\n'
          'Features:\n'
          '• GPS location tracking\n'
          '• Network and connectivity info\n'
          '• Device data collection\n'
          '• Automatic server upload\n'
          '• Modern and intuitive interface',
        ),
      ],
    );
  }
}
