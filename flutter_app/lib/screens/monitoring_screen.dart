import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/monitoring_provider.dart';
import '../services/monitoring_service.dart';

class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor de Atividade'),
        actions: [
          Consumer<MonitoringProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: const Icon(Icons.delete_sweep),
                onPressed: provider.logs.isEmpty ? null : () {
                  provider.clearLogs();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Logs limpos')),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<MonitoringProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              // Header com estatísticas
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          context,
                          'Status',
                          provider.isMonitoring ? 'ATIVO' : 'INATIVO',
                          provider.isMonitoring ? Colors.green : Colors.grey,
                        ),
                        _buildStatItem(
                          context,
                          'Coletas',
                          provider.collectionCount.toString(),
                          Colors.blue,
                        ),
                        _buildStatItem(
                          context,
                          'Logs',
                          provider.logs.length.toString(),
                          Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const Divider(height: 1),
              
              // Lista de Logs
              Expanded(
                child: provider.logs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.list_alt,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Nenhum log ainda',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Inicie o monitoramento para ver os logs',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: provider.logs.length,
                        padding: const EdgeInsets.all(8),
                        itemBuilder: (context, index) {
                          final log = provider.logs[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 8,
                            ),
                            child: ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 4,
                                backgroundColor: _getLogColor(log),
                              ),
                              title: Text(
                                log,
                                style: const TextStyle(fontSize: 13),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.copy, size: 16),
                                onPressed: () {
                                  // TODO: Copiar log para clipboard
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Log copiado'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
              
              // Botão de Estatísticas Detalhadas
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => _showDetailedStats(context),
                  icon: const Icon(Icons.analytics),
                  label: const Text('Ver Estatísticas Detalhadas'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, Color color) {
    return Column(
      children: [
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
    );
  }

  Color _getLogColor(String log) {
    if (log.contains('Erro')) return Colors.red;
    if (log.contains('iniciado')) return Colors.green;
    if (log.contains('parado')) return Colors.orange;
    return Colors.blue;
  }

  Future<void> _showDetailedStats(BuildContext context) async {
    final stats = await MonitoringService.getStatistics();
    
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Estatísticas Detalhadas'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatRow('Status', stats['is_monitoring'] ? 'Ativo' : 'Inativo'),
              _buildStatRow('Total de Coletas', stats['collection_count'].toString()),
              _buildStatRow('Screenshots (MB)', stats['screenshots_size_mb']),
              _buildStatRow('Intervalo (s)', stats['interval_seconds'].toString()),
              _buildStatRow('Device ID', stats['device_id']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }
}
