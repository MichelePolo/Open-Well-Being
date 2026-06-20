# Setup ambiente Flutter (Linux)

> Obiettivo: avere `flutter` e `dart` funzionanti per **eseguire i test** del Piano 01.
> Per questa milestone (data layer + unit test) **basta il Flutter SDK** — non servono
> Android SDK, emulatori o toolchain desktop. Quelli serviranno più avanti (build/run su device).

## 1. Dipendenze di sistema

Strumenti minimi richiesti dallo SDK: `git`, `curl`, `unzip`, `xz-utils`, `zip`, una shell `bash`.

**Debian/Ubuntu:**
```bash
sudo apt-get update
sudo apt-get install -y git curl unzip xz-utils zip libglu1-mesa
```

**Fedora:**
```bash
sudo dnf install -y git curl unzip xz zip
```

**Arch:**
```bash
sudo pacman -S --needed git curl unzip xz zip
```

## 2. Installa il Flutter SDK (canale stable)

Metodo consigliato (clone git, indipendente dalla distro). Lo installiamo in `~/development`:

```bash
mkdir -p ~/development
git clone https://github.com/flutter/flutter.git -b stable ~/development/flutter
```

## 3. Aggiungi Flutter al PATH

Aggiungi questa riga al tuo profilo shell (`~/.bashrc` se usi bash, `~/.zshrc` se usi zsh):

```bash
export PATH="$PATH:$HOME/development/flutter/bin"
```

Poi ricarica la shell:
```bash
source ~/.bashrc   # oppure: source ~/.zshrc
```

> `dart` arriva incluso con Flutter (`~/development/flutter/bin/dart`): non serve installarlo a parte.

## 4. Primo avvio e verifica

Il primo comando scarica il Dart SDK incluso e prepara gli strumenti:

```bash
flutter --version
```

Atteso: stampa versione di Flutter (es. `Flutter 3.2x.x … • Dart 3.x.x`).

Diagnostica completa (alcune voci risulteranno mancanti — va bene, vedi sotto):
```bash
flutter doctor
```

## 5. Cosa è OK che manchi (per ora)

Per **eseguire i test** ci interessa solo:
- ✅ `[✓] Flutter` (Channel stable)

Possono comparire ❌ / ⚠️ per:
- **Android toolchain** — serve solo per buildare/eseguire su Android (più avanti).
- **Linux toolchain** (clang/cmake/ninja/GTK) — serve solo per la build desktop Linux.
- **Chrome / Android Studio / VS Code** — opzionali.

Nessuno di questi blocca `flutter test`.

## 6. Verifica che il toolchain esegua i test

Prova rapida su un progetto temporaneo (fuori dal repo), poi cancellalo:
```bash
cd /tmp
flutter create _owb_probe >/dev/null && cd _owb_probe && flutter test
cd /tmp && rm -rf _owb_probe
```
Atteso: `All tests passed!` sul test di default.

## 7. Pronto

Quando `flutter --version` e `flutter test` (sezione 6) funzionano, l'ambiente è pronto.
Torna in sessione e dimmi **"Flutter pronto"**: riprenderò l'esecuzione del Piano 01
(worktree isolato → Task 1: scaffolding → TDD task per task).

---

### Note utili
- **Aggiornare Flutter in futuro:** `flutter upgrade`.
- **Spazio disco:** il primo `flutter` scarica ~1 GB tra SDK Dart e artefatti.
- **Proxy/rete:** se sei dietro proxy aziendale, imposta `HTTP_PROXY`/`HTTPS_PROXY` prima del clone.
- **Quando passeremo a build su Android** (milestone successive): serviranno JDK 17 + Android
  command-line tools / Android Studio, poi `flutter doctor --android-licenses`. Te lo guiderò allora.
