import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'llm_engine.dart';

/// Default headless: nessun motore LLM reale (→ fallback Echo).
/// Sovrascritto nel Task 4 con l'engine Gemma reale.
final llmEngineProvider = Provider<LlmEngine>((ref) => const UnavailableLlmEngine());
