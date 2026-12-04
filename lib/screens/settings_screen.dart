import 'package:flutter/material.dart';

import '../models/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  int _nearestPresetIndex(Duration delay) {
    final ms = delay.inMilliseconds;
    final presets = AppSettings.dragDelayPresetsMs;
    var bestIndex = 0;
    var bestDiff = (presets[0] - ms).abs();
    for (var i = 1; i < presets.length; i++) {
      final diff = (presets[i] - ms).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIndex = i;
      }
    }
    return bestIndex;
  }

  @override
  Widget build(BuildContext context) {
    const presets = AppSettings.dragDelayPresetsMs;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text('Settings'),
      ),
      body: ListenableBuilder(
        listenable: AppSettings.instance,
        builder: (context, _) {
          final selectedIndex = _nearestPresetIndex(AppSettings.instance.dragDelay);
          final selectedMs = presets[selectedIndex];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Drag to Attack Delay',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    selectedMs == 0 ? 'No delay' : '$selectedMs ms',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: selectedIndex.toDouble(),
                min: 0,
                max: (presets.length - 1).toDouble(),
                divisions: presets.length - 1,
                label: selectedMs == 0 ? 'No delay' : '$selectedMs ms',
                onChanged: (double newIndex) {
                  final ms = presets[newIndex.round()];
                  AppSettings.instance.dragDelay = Duration(milliseconds: ms);
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: presets.map((ms) {
                    return SizedBox(
                      width: 36,
                      child: Center(
                        child: Text(
                          '$ms',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
