import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/app/providers.dart';
import 'package:open_well_being/features/chat/ai_provider.dart';
import 'package:open_well_being/features/chat/gemma_ai_provider.dart';
import 'package:open_well_being/features/chat/gemma_model_controller.dart';
import 'package:open_well_being/features/chat/llm_engine.dart';

class _FakeEngine implements LlmEngine {
  LlmModelStatus _status = LlmModelStatus.absent;
  @override
  LlmModelStatus get status => _status;
  @override
  Future<void> downloadModel({void Function(double)? onProgress}) async {
    onProgress?.call(0.5);
    onProgress?.call(1.0);
    _status = LlmModelStatus.ready;
  }
  @override
  Future<String> generate({required String system, required List<ChatTurn> history, required String message}) async => 'ok';
}

void main() {
  test('download porta lo stato a ready e aggiorna il progresso', () async {
    final container = ProviderContainer(
      overrides: [llmEngineProvider.overrideWithValue(_FakeEngine())],
    );
    addTearDown(container.dispose);
    expect(container.read(gemmaModelControllerProvider).status, LlmModelStatus.absent);
    await container.read(gemmaModelControllerProvider.notifier).download();
    final st = container.read(gemmaModelControllerProvider);
    expect(st.status, LlmModelStatus.ready);
    expect(st.progress, 1.0);
  });

  test('aiProviderProvider: Echo finché non pronto, Gemma quando ready', () async {
    final container = ProviderContainer(
      overrides: [llmEngineProvider.overrideWithValue(_FakeEngine())],
    );
    addTearDown(container.dispose);
    expect(container.read(aiProviderProvider), isA<EchoAIProvider>());
    await container.read(gemmaModelControllerProvider.notifier).download();
    expect(container.read(aiProviderProvider), isA<GemmaAIProvider>());
  });
}
