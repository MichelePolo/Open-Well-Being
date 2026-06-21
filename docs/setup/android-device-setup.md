# Setup Android SDK + device (Pixel 7A) su Linux

> Guida per abilitare la build/installazione su Android partendo da una macchina che ha
> **già Flutter** (`~/development/flutter`) e **JDK 17 (Temurin)** ma **non** ha l'Android SDK.
> Ambiente di riferimento: Ubuntu 26.04. Device: Google Pixel 7A.
>
> Useremo gli **Android command-line tools** (senza Android Studio completo).

## 0. Prerequisiti (già soddisfatti)

- Flutter stable 3.44.2 in `~/development/flutter` (PATH: `export PATH="$PATH:$HOME/development/flutter/bin"`).
- `java -version` → OpenJDK 17 (Temurin). ✓
- ~1,6 TB liberi in home. ✓

---

## 1. Cartella SDK + variabili d'ambiente

```bash
mkdir -p "$HOME/Android/Sdk"
```

Aggiungi in fondo a `~/.bashrc` (poi `source ~/.bashrc` o apri un nuovo terminale):

```bash
# --- Android SDK ---
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
# --- Flutter (se non già presente) ---
export PATH="$PATH:$HOME/development/flutter/bin"
```

---

## 2. Scaricare i command-line tools

La pagina ufficiale (sezione *"Command line tools only"*, Linux):
👉 https://developer.android.com/studio#command-tools

Il nome del file contiene un numero di build che cambia (es. `commandlinetools-linux-11076708_latest.zip`).
Copia il link dalla pagina e scarica/scompatta nella **struttura esatta** che `sdkmanager` si aspetta
(`cmdline-tools/latest/`):

```bash
cd /tmp
# sostituisci l'URL con quello attuale copiato dalla pagina:
wget -O cmdline-tools.zip "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
unzip -q cmdline-tools.zip -d cmdline-tools-tmp
mkdir -p "$ANDROID_HOME/cmdline-tools/latest"
mv cmdline-tools-tmp/cmdline-tools/* "$ANDROID_HOME/cmdline-tools/latest/"
rm -rf cmdline-tools-tmp cmdline-tools.zip
```

Verifica:
```bash
sdkmanager --version    # deve stampare una versione, es. 12.0
```
> Se `sdkmanager` non si trova, non hai ancora ricaricato il PATH (punto 1) o la cartella `latest/` non è corretta.

---

## 3. Installare i pacchetti SDK

```bash
sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0"
```

- `platform-tools` → include **`adb`** (comunicazione col device).
- `platforms;android-35` + `build-tools;35.0.0` → SDK di compilazione richiesto da Flutter 3.44
  (il Pixel 7A gira Android 13/14: si compila con un'API più alta e si esegue su una più bassa, è normale).

---

## 4. Collegare l'SDK a Flutter + accettare le licenze

```bash
export PATH="$PATH:$HOME/development/flutter/bin"
flutter config --android-sdk "$ANDROID_HOME"
flutter doctor --android-licenses     # premi 'y' a tutte
flutter doctor                        # atteso: [✓] Android toolchain
```

A questo punto **`[✓] Android toolchain`** deve comparire verde.

---

## 5. Abilitare il debug USB sul Pixel 7A

Sul telefono:
1. **Impostazioni → Info sul telefono** → tocca **"Numero build" 7 volte** (compare "Sei uno sviluppatore").
2. **Impostazioni → Sistema → Opzioni sviluppatore** → attiva **"Debug USB"**.
3. Collega il Pixel al PC via **cavo USB** (dati, non solo carica).
4. Sul telefono apparirà **"Consentire il debug USB?"** → spunta *"Consenti sempre da questo computer"* → **Consenti**.
5. (Se chiede la modalità USB, scegli **"Trasferimento file" / PTP**, non "solo ricarica".)

Verifica dal PC:
```bash
adb devices            # deve elencare il seriale del Pixel come "device" (non "unauthorized")
flutter devices        # deve mostrare "Pixel 7A (mobile) • android-arm64"
```
> Se appare `unauthorized`: guarda lo schermo del telefono e accetta il prompt. Se non appare nulla:
> prova un altro cavo/porta, `adb kill-server && adb start-server`, o controlla che il cavo sia "dati".

### Alternativa: debug wireless (senza cavo, Android 11+)
Stesso Wi-Fi PC↔telefono. In **Opzioni sviluppatore → Debug wireless** → "Accoppia dispositivo con codice":
```bash
adb pair <IP>:<PORTA_PAIRING>     # inserisci il codice mostrato sul telefono
adb connect <IP>:<PORTA>          # la porta "Debug wireless" (diversa da quella di pairing)
flutter devices
```

---

## 6. Primo avvio dell'app sul Pixel 🚀

```bash
cd /home/michele/Documenti/Workspaces/Open-Well-Being
export PATH="$PATH:$HOME/development/flutter/bin"
flutter devices                       # individua l'id del Pixel
flutter run -d <id-del-pixel>         # build debug + install + hot reload
```
In alternativa, generare un APK installabile:
```bash
flutter build apk --debug
# output: build/app/outputs/flutter-apk/app-debug.apk
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

> **Cosa aspettarsi:** l'app gira con i backend **di default** (Echo per la chat, audio silenzioso,
> notifiche no-op, dialer no-op): è il primo smoke test end-to-end su device reale. I plugin veri
> (Gemma, just_audio, notifiche, `tel:`) si cablano nei piani successivi.

---

## Troubleshooting rapido

| Sintomo | Causa / fix |
|---|---|
| `sdkmanager: command not found` | PATH non ricaricato, o `cmdline-tools/latest/` non corretta (punto 2). |
| `flutter doctor` Android ancora ✗ | manca `flutter config --android-sdk`, o licenze non accettate (punto 4). |
| device `unauthorized` | accetta il prompt sullo schermo del Pixel; spunta "consenti sempre". |
| device non compare | cavo "solo ricarica" → usa cavo dati; `adb kill-server && adb start-server`. |
| `Could not resolve` / Gradle lento al 1° build | normale: scarica le dipendenze Gradle la prima volta (richiede rete + qualche minuto). |

## Riferimenti
- Command-line tools: https://developer.android.com/studio#command-tools
- Setup Android per Flutter su Linux: https://flutter.dev/to/linux-android-setup
