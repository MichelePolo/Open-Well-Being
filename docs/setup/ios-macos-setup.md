# Setup ambiente iOS (macOS)

> Obiettivo: avere la toolchain per **buildare, testare e pubblicare** la versione iOS dell'app
> (Apple Silicon). Complementa `flutter-setup.md` (Linux, solo-test): qui serve l'intera catena
> iOS. Riferimento del lavoro: `docs/superpowers/plans/2026-06-26-ios-port.md`.

## Stato della toolchain (aggiornare se cambia)

| Componente | Stato | Note |
|---|---|---|
| Homebrew, git, curl, unzip | ✅ | base |
| Flutter SDK (stable) | ✅ | clone in `~/development/flutter`, nel PATH via `~/.zshrc` |
| Dipendenze progetto (`flutter pub get`) | ✅ | risolte |
| CocoaPods | ✅ | `brew install cocoapods` (1.16.x) |
| `config.json` (token HF) | ⚠️ creato, **token da inserire** | richiesto per scaricare Gemma |
| **Xcode completo** | ❌ **da installare** | App Store — indispensabile per iOS |
| Android toolchain | ✗ non installato | irrilevante per il port iOS |

## 1. Flutter SDK

```bash
mkdir -p ~/development
git clone https://github.com/flutter/flutter.git -b stable ~/development/flutter
```
Aggiungere al PATH (già fatto in `~/.zshrc`):
```bash
export PATH="$PATH:$HOME/development/flutter/bin"
```
Verifica: `flutter --version` → `Flutter 3.4x.x • Dart 3.1x.x`.

## 2. CocoaPods

```bash
brew install cocoapods
pod --version
```
> Usare la formula Homebrew evita i problemi della Ruby di sistema (2.6).

## 3. Xcode completo (manuale, obbligatorio)

Solo i Command Line Tools **non bastano** (`flutter doctor` segnala "Xcode installation is incomplete").

1. Installare **Xcode** dal Mac App Store (richiede Apple ID; download multi-GB — tenere ≥ 25 GB liberi).
2. Post-installazione:
   ```bash
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -runFirstLaunch
   sudo xcodebuild -license accept
   ```
3. Verifica: `flutter doctor` deve mostrare `[✓] Xcode`.

## 4. Modello Gemma — token HuggingFace

Stesso meccanismo di Android (vedi `gemma-model.md`): token iniettato a build-time, mai committato.

1. Token (read) su https://huggingface.co/settings/tokens e accettare le condizioni del modello.
2. ```bash
   cp config.json.example config.json   # già fatto
   ```
   Inserire il proprio `hf_...` in `config.json` (è in `.gitignore`).
3. Avvio con: `flutter run --dart-define-from-file=config.json`.

## 5. Spazio disco

iOS richiede molto spazio (Xcode + simulatori). Verifica reale (APFS — non fidarsi di `df /`):
```bash
df -h /System/Volumes/Data
```
Per liberare spazio da Docker (immagini/cache inutilizzate, senza toccare container/volumi attivi):
```bash
docker system prune -a --volumes -f
```
Per rimuovere Docker del tutto: dati utente in `~/Library/Containers/com.docker.docker` (rm senza
sudo); app + helper root via uninstaller ufficiale:
```bash
sudo /Applications/Docker.app/Contents/MacOS/uninstall
```

## 6. Pronto

Quando `flutter doctor` mostra `[✓] Flutter` **e** `[✓] Xcode`, l'ambiente iOS è pronto: si
riprende il piano `docs/superpowers/plans/2026-06-26-ios-port.md` dal Task 1.

### Note
- Android toolchain non serve per il port iOS; resterà `✗` in `flutter doctor` (ok).
- Aggiornare Flutter: `flutter upgrade`.
