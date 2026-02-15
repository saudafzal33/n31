import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../engines/plateau_detector.dart';
import '../models/weight_log.dart';
import '../storage/encrypted_local_store.dart';

class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily Weight Tracking', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Row(
            children: [
              FilledButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: const Text('Log weight'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder(
              future: context.read<EncryptedLocalStore>().readWeights(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final logs = (snap.data as List<WeightLog>)..sort((a, b) => a.date.compareTo(b.date));

                if (logs.isEmpty) return const Center(child: Text('No weights logged yet.'));

                final plateau = PlateauDetector.isPlateau(logs);
                final ma7 = PlateauDetector.movingAverage7(logs);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (plateau)
                      Card(
                        color: Theme.of(context).colorScheme.tertiaryContainer,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Plateau detected: no meaningful drop in the last 14 days.'),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: LineChart(
                            LineChartData(
                              titlesData: const FlTitlesData(show: false),
                              gridData: const FlGridData(show: false),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: [
                                    for (int i = 0; i < logs.length; i++)
                                      FlSpot(i.toDouble(), logs[i].weightKg),
                                  ],
                                  dotData: const FlDotData(show: false),
                                ),
                                LineChartBarData(
                                  spots: [
                                    for (int i = 0; i < ma7.length; i++)
                                      FlSpot(i.toDouble(), ma7[i]),
                                  ],
                                  isCurved: true,
                                  dotData: const FlDotData(show: false),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        itemCount: logs.length,
                        itemBuilder: (context, i) {
                          final w = logs[logs.length - 1 - i];
                          return ListTile(
                            title: Text('${w.weightKg.toStringAsFixed(1)} kg'),
                            subtitle: Text('${w.date.year}-${w.date.month.toString().padLeft(2, '0')}-${w.date.day.toString().padLeft(2, '0')}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final store = context.read<EncryptedLocalStore>();
                                final all = await store.readWeights();
                                all.removeWhere((x) => x.date == w.date);
                                await store.writeWeights(all);
                                if (mounted) setState(() {});
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _add() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log today\'s weight'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Weight (kg)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );

    if (ok != true) return;
    final kg = double.tryParse(controller.text.trim());
    if (kg == null || kg <= 0) return;

    final store = context.read<EncryptedLocalStore>();
    final all = await store.readWeights();
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day);

    all.removeWhere((x) => x.date == date);
    all.add(WeightLog(date: date, weightKg: kg));
    await store.writeWeights(all);

    if (mounted) setState(() {});
  }
}
