# Modello Gemma on-device — configurazione

L'app usa **Gemma 3 270M** (`.task`, ~304 MB) scaricato al primo avvio via `flutter_gemma`
(engine MediaPipe). I modelli Gemma su HuggingFace sono **gated**: serve un token HF.

## 1. Token HuggingFace (mai committato)

1. Crea un token (read) su https://huggingface.co/settings/tokens
2. Accetta le condizioni del modello su https://huggingface.co/litert-community/gemma-3-270m-it
3. Copia il template e inserisci il token:
   ```bash
   cp config.json.example config.json
   # poi modifica config.json inserendo il tuo token hf_...
   ```
   `config.json` è in `.gitignore`: non finirà mai nel repository.

## 2. Avvio sul device

Il token viene iniettato a build-time (non compare nei sorgenti):
```bash
export PATH="$PATH:$HOME/development/flutter/bin"
flutter run -d <id-del-pixel> --dart-define-from-file=config.json
```
Per un APK:
```bash
flutter build apk --debug --dart-define-from-file=config.json
```

## 3. Primo utilizzo

1. App → **Impostazioni → Assistente AI → Scarica modello AI** → attendi il download (~304 MB, una sola volta).
2. **Chat**: i messaggi ora ricevono risposte generate da Gemma on-device.
3. Riavviando l'app il modello resta installato (nessun nuovo download).

## Dettagli

- Modello: `https://huggingface.co/litert-community/gemma-3-270m-it/resolve/main/gemma3-270m-it-q8.task`
- `ModelType.gemmaIt`; finestra di contesto `maxTokens: 1024`.
- Solo **arm64-v8a** è ben supportato per l'inferenza; l'emulatore x86_64 può non eseguire il modello — usare il Pixel 7A.
- Sicurezza: il guardrail anti-crisi gira PRIMA del modello; il system prompt completo è iniettato; l'output passa per `guardAiOutput`.
