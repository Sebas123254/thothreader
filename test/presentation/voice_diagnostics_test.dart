import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thothreader/presentation/providers/listen_mode_provider.dart';
import 'package:thothreader/presentation/providers/voice_diagnostics_provider.dart';
import 'package:thothreader/presentation/widgets/voice_diagnostics_panel.dart';
import 'package:thothreader/presentation/widgets/voice_microphone_control.dart';

void main() {
  test('keeps only the latest 20 diagnostic lines', () {
    final diagnostics = VoiceDiagnosticsNotifier();
    addTearDown(diagnostics.dispose);

    for (var index = 0; index < 21; index++) {
      diagnostics.record(
        'Evento $index',
        isTtsSpeaking: false,
        listenMode: ListenMode.headphones,
      );
    }

    expect(diagnostics.state, hasLength(20));
    expect(diagnostics.state.first, contains('Evento 1'));
    expect(diagnostics.state.last, contains('Evento 20'));
  });

  testWidgets('long-pressing the microphone opens the collapsible panel', (
    tester,
  ) async {
    var expanded = false;
    var longPressed = false;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(voiceDiagnosticsProvider.notifier)
        .record(
          'Estado del reconocimiento: listening',
          isTtsSpeaking: true,
          listenMode: ListenMode.speaker,
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Column(
                children: [
                  VoiceMicrophoneControl(
                    onLongPress: () => setState(() {
                      longPressed = true;
                      expanded = true;
                    }),
                  ),
                  VoiceDiagnosticsPanel(
                    isExpanded: expanded,
                    onToggle: () => setState(() => expanded = !expanded),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      find.textContaining('Estado del reconocimiento: listening'),
      findsNothing,
    );
    await tester.longPress(find.byTooltip('Activar micrófono'));
    await tester.pumpAndSettle();
    expect(longPressed, isTrue);
    expect(
      find.textContaining('Estado del reconocimiento: listening'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Ocultar diagnóstico'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Estado del reconocimiento: listening'),
      findsNothing,
    );
  });
}
