# Setup Android (Android Studio + emulatori) + Pixel 7A su Linux

> Guida per abilitare build/installazione su Android partendo da una macchina che ha
> **già Flutter** (`~/development/flutter`) e **JDK 17 (Temurin)** ma **non** ha l'Android SDK.
> Ambiente: Ubuntu 26.04. Device fisico: Google Pixel 7A. Percorso scelto: **Android Studio**
> (per avere anche gli **emulatori**/AVD).
>
> Stato hardware verificato su questa macchina: CPU AMD con virtualizzazione (`svm`),
> `/dev/kvm` presente, ~30 GB RAM → emulatore pienamente supportato. Manca solo l'aggiunta
> dell'utente al gruppo `kvm` (punto 1).

## 0. Prerequisiti (già soddisfatti)

- Flutter stable 3.44.2 in `~/development/flutter` (PATH: `export PATH="$PATH:$HOME/development/flutter/bin"`).
- `java -version` → OpenJDK 17 (Temurin). ✓ (Android Studio porta comunque un proprio JDK/JBR.)
- ~1,6 TB liberi in home. ✓

---

## 1. Abilitare KVM per l'utente (accelerazione emulatore)

La virtualizzazione è attiva e `/dev/kvm` esiste, ma l'utente deve poterlo usare senza root:

```bash
sudo usermod -aG kvm "$USER"
# (facoltativo, diagnostica)
sudo apt install -y cpu-checker && kvm-ok
```
> **Importante:** l'aggiunta al gruppo ha effetto solo dopo **logout/login** (o riavvio).
> Verifica dopo il re-login: `id | grep kvm` deve mostrare `kvm`.

---

## 2. Installare Android Studio

Scarica il `.tar.gz` per Linux dalla pagina ufficiale:
👉 https://developer.android.com/studio

```bash
cd /tmp
# sostituisci col file scaricato (il nome contiene la versione):
tar -xzf android-studio-*-linux.tar.gz
sudo mv android-studio /opt/android-studio
# primo avvio (wizard):
/opt/android-studio/bin/studio.sh
```
> Per comodità puoi creare una voce di menu dal wizard ("Create Desktop Entry") o un alias:
> `echo 'alias studio="/opt/android-studio/bin/studio.sh"' >> ~/.bashrc`.

### Wizard di primo avvio
1. Scegli **Standard** install.
2. Il wizard scarica automaticamente: **Android SDK**, **platform-tools** (include `adb`),
   un **platform** recente (Android 35) e un'immagine **emulatore**.
3. Posizione SDK di default: **`~/Android/Sdk`** (annotala).
4. Accetta le licenze nel wizard.

---

## 3. Variabili d'ambiente

Aggiungi in fondo a `~/.bashrc` (poi `source ~/.bashrc`):

```bash
# --- Android SDK ---
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/emulator"
# --- Flutter (se non già presente) ---
export PATH="$PATH:$HOME/development/flutter/bin"
```

---

## 4. Collegare l'SDK a Flutter + licenze

```bash
export PATH="$PATH:$HOME/development/flutter/bin"
flutter config --android-sdk "$ANDROID_HOME"
flutter doctor --android-licenses     # premi 'y' a tutte
flutter doctor                        # atteso: [✓] Android toolchain
```
Atteso: **`[✓] Android toolchain`** verde (e Android Studio rilevato).

---

## 5A. Creare ed avviare un EMULATORE (AVD)

**Da Android Studio:** menu **More Actions → Virtual Device Manager → Create Device**:
1. Scegli il profilo hardware **Pixel 7A** (o Pixel 7).
2. Scegli una **System Image**: API **34 o 35**, ABI **x86_64**, variante **Google APIs**
   (NON "Google Play" se vuoi il root-debug; "Google APIs" va benissimo). Scaricala.
3. Fine → avvia l'AVD con ▶.

**Da riga di comando (alternativa):**
```bash
sdkmanager "system-images;android-35;google_apis;x86_64"
avdmanager create avd -n pixel7a_api35 -k "system-images;android-35;google_apis;x86_64" -d pixel_7a
emulator -avd pixel7a_api35        # avvia (richiede KVM, punto 1)
flutter devices                    # l'emulatore appare come "sdk gphone64 ..."
```
> ⚠️ Se `emulator` dà errore di permessi/accelerazione: non hai ancora fatto logout/login dopo il punto 1.

## 5B. Collegare il PIXEL 7A fisico (debug USB)

Sul telefono:
1. **Impostazioni → Info sul telefono** → tocca **"Numero build" 7 volte**.
2. **Impostazioni → Sistema → Opzioni sviluppatore** → attiva **"Debug USB"**.
3. Collega il Pixel via **cavo USB dati** (non solo ricarica).
4. Sul telefono: **"Consentire il debug USB?"** → *"Consenti sempre da questo computer"* → **Consenti**.

```bash
adb devices            # il Pixel deve comparire come "device" (non "unauthorized")
flutter devices        # "Pixel 7A (mobile) • android-arm64"
```

### Alternativa: debug wireless (Android 11+, stesso Wi-Fi)
**Opzioni sviluppatore → Debug wireless → Accoppia dispositivo con codice**:
```bash
adb pair <IP>:<PORTA_PAIRING>     # inserisci il codice mostrato sul telefono
adb connect <IP>:<PORTA>          # porta "Debug wireless" (diversa dal pairing)
flutter devices
```

---

## 6. Primo avvio dell'app 🚀

```bash
cd /home/michele/Documenti/Workspaces/Open-Well-Being
export PATH="$PATH:$HOME/development/flutter/bin"
flutter devices                       # prendi l'id (emulatore o Pixel)
flutter run -d <id>                   # build debug + install + hot reload
```
APK installabile, in alternativa:
```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

> **Cosa aspettarsi:** l'app gira con i backend **di default** (Echo per la chat, audio silenzioso,
> notifiche no-op, dialer no-op): primo smoke test end-to-end. I plugin veri (Gemma, just_audio,
> notifiche, `tel:`) si cablano nei piani successivi.

---

## Emulatore vs Pixel fisico — quando usare cosa

| Scenario | Consiglio |
|---|---|
| Iterazione UI/navigazione, hot reload veloce | **Emulatore** (comodo, sempre disponibile). |
| **Gemma on-device** (inferenza LLM reale) | **Pixel 7A fisico**: l'emulatore x86_64 è lento e poco rappresentativo per i modelli on-device; il device reale (Tensor G2) è la prova vera. |
| Notifiche locali, audio in background/lock-screen, `tel:` | **Pixel fisico** (comportamenti di sistema realistici). |

---

## Troubleshooting rapido

| Sintomo | Causa / fix |
|---|---|
| Emulatore lentissimo / "KVM is required" | utente non nel gruppo `kvm`, o manca logout/login dopo il punto 1. |
| `flutter doctor` Android ✗ | manca `flutter config --android-sdk`, o licenze non accettate (punto 4). |
| Pixel `unauthorized` | accetta il prompt sullo schermo del telefono; spunta "consenti sempre". |
| Pixel non compare | cavo "solo ricarica" → usa cavo dati; `adb kill-server && adb start-server`. |
| 1° build Gradle lento | normale: scarica le dipendenze Gradle (rete + qualche minuto). |

## Riferimenti
- Android Studio: https://developer.android.com/studio
- Setup Android per Flutter su Linux: https://flutter.dev/to/linux-android-setup
- Accelerazione emulatore (KVM su Linux): https://developer.android.com/studio/run/emulator-acceleration#vm-linux
