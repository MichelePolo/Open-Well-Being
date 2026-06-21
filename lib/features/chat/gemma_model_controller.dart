import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'llm_engine.dart';
import 'llm_engine_provider.dart';

class GemmaModelState {
  const GemmaModelState({
    this.status = LlmModelStatus.absent,
    this.progress = 0,
  });
  final LlmModelStatus status;
  final double progress;

  GemmaModelState copyWith({LlmModelStatus? status, double? progress}) =>
      GemmaModelState(
        status: status ?? this.status,
        progress: progress ?? this.progress,
      );
}

class GemmaModelController extends Notifier<GemmaModelState> {
  @override
  GemmaModelState build() => const GemmaModelState();

  Future<void> download() async {
    state = state.copyWith(status: LlmModelStatus.downloading, progress: 0);
    try {
      final engine = ref.read(llmEngineProvider);
      await engine.downloadModel(
        onProgress: (p) {
          state = state.copyWith(progress: p);
        },
      );
      state = state.copyWith(status: LlmModelStatus.ready, progress: 1.0);
    } catch (_) {
      state = state.copyWith(status: LlmModelStatus.error);
    }
  }
}

final gemmaModelControllerProvider =
    NotifierProvider<GemmaModelController, GemmaModelState>(
  GemmaModelController.new,
);
