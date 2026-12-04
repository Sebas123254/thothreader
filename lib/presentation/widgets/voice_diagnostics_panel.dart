import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/voice_diagnostics_provider.dart';

class VoiceDiagnosticsPanel extends ConsumerWidget {
  const VoiceDiagnosticsPanel({
    required this.isExpanded,
    required this.onToggle,
    super.key,
  });

  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(voiceDiagnosticsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          dense: true,
          title: const Text('Diagnóstico de voz'),
          trailing: IconButton(
            tooltip: isExpanded ? 'Ocultar diagnóstico' : 'Mostrar diagnóstico',
            onPressed: onToggle,
            icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
          ),
        ),
        if (isExpanded)
          SizedBox(
            height: 160,
            child: lines.isEmpty
                ? const Center(child: Text('Sin eventos de voz'))
                : ListView.builder(
                    itemCount: lines.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 3,
                      ),
                      child: Text(lines[index]),
                    ),
                  ),
          ),
      ],
    );
  }
}
