import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_button.dart';
import '../../domain/models/user_profile.dart';
import '../../l10n/app_localizations.dart';
import 'ai_provider.dart';
import 'crisis_detector.dart';
import 'emergency.dart';
import 'gemma_model_controller.dart';
import 'llm_engine.dart';
import 'phone_dialer.dart';
import 'pii_redactor.dart';
import 'user_context.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<ChatTurn> _turns = [];
  bool _crisis = false;
  bool _generating = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _generating) return;
    // Senza modello pronto non si genera (niente più risposta fissa fuorviante).
    if (ref.read(gemmaModelControllerProvider).status != LlmModelStatus.ready) {
      return;
    }
    _input.clear();

    // GUARDRAIL: prima di tutto, sul testo originale.
    if (isCrisisText(text)) {
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _turns.add(ChatTurn(ChatRole.system, l10n.chatCrisis));
        _crisis = true;
      });
      return; // NON chiamare l'AI.
    }

    // Storia = SOLO i turni precedenti (redatti), senza il messaggio corrente.
    final safeHistory = [
      for (final t in _turns) ChatTurn(t.role, redactPii(t.text)),
    ];
    setState(() {
      _turns.add(ChatTurn(ChatRole.user, text)); // mostra l'originale
      _generating = true;
    });
    final safeMessage = redactPii(text);
    // Lingua dell'app: Eliza DEVE rispondere in questa lingua (vedi direttiva in
    // buildUserContext). Catturata prima dell'await (no context dopo async gap).
    final languageCode = Localizations.localeOf(context).languageCode;
    // Contesto utente (lingua + nome/pronome/occupazione/compleanno).
    // Best-effort sul profilo: la direttiva di lingua è comunque sempre presente.
    UserProfile profile;
    try {
      profile = await ref.read(profileRepositoryProvider).loadOrCreateGuest();
    } catch (_) {
      profile = UserProfile.guest();
    }
    final userContext =
        buildUserContext(profile, now: DateTime.now(), languageCode: languageCode);
    try {
      final reply = await ref
          .read(aiProviderProvider)
          .reply(safeMessage, safeHistory, userContext: userContext);
      if (!mounted) return;
      setState(() {
        _turns.add(ChatTurn(ChatRole.eliza, reply.text));
        // Fail-safe: crisi emersa nell'output del modello → mostra le risorse.
        if (reply.crisis) _crisis = true;
      });
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  /// Banner mostrato quando il modello AI non è pronto: invita a scaricarlo
  /// (o mostra il progresso del download), così la chat non risponde a vuoto.
  Widget _modelBanner(
      BuildContext context, AppLocalizations l10n, GemmaModelState model) {
    final scheme = Theme.of(context).colorScheme;
    final downloading = model.status == LlmModelStatus.downloading;
    return Container(
      width: double.infinity,
      color: scheme.secondaryContainer,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.download_outlined, color: scheme.onSecondaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.chatModelNeeded,
                    style: TextStyle(color: scheme.onSecondaryContainer)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (downloading) ...[
            LinearProgressIndicator(value: model.progress),
            const SizedBox(height: 6),
            Text(l10n.settingsModelDownloading((model.progress * 100).round()),
                style: TextStyle(color: scheme.onSecondaryContainer)),
          ] else
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                icon: const Icon(Icons.download),
                label: Text(l10n.settingsDownloadModel),
                onPressed: () =>
                    ref.read(gemmaModelControllerProvider.notifier).download(),
              ),
            ),
          const SizedBox(height: 4),
          Text(l10n.settingsDownloadSize,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSecondaryContainer)),
        ],
      ),
    );
  }

  /// Apre il date picker e salva la data di nascita sul profilo (per chi ha già
  /// fatto l'onboarding senza inserirla); il gate si aggiorna via invalidate.
  Future<void> _setBirthDate(UserProfile profile) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;
    await ref
        .read(profileRepositoryProvider)
        .save(profile.copyWith(birthDate: picked));
    ref.invalidate(currentProfileProvider);
  }

  /// Schermata sostitutiva quando l'utente non è maggiorenne (o età ignota):
  /// la chat con Eliza è riservata ai 18+.
  Widget _ageGate(
      BuildContext context, AppLocalizations l10n, UserProfile profile) {
    final t = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final hasDob = profile.birthDate != null;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 56, color: AppColors.terracotta),
            const SizedBox(height: 16),
            Text(l10n.chatAdultOnlyTitle,
                textAlign: TextAlign.center,
                style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Text(hasDob ? l10n.chatAdultOnlyBody : l10n.chatAgeUnknownBody,
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: muted, height: 1.4)),
            if (!hasDob) ...[
              const SizedBox(height: 24),
              GradientButton(
                label: l10n.chatSetBirthDate,
                icon: Icons.cake_outlined,
                onPressed: () => _setBirthDate(profile),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // GATE età: la chat con Eliza è riservata ai maggiorenni (18+).
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!profile.isAdultOn(DateTime.now())) {
      return _ageGate(context, l10n, profile);
    }
    final model = ref.watch(gemmaModelControllerProvider);
    final modelReady = model.status == LlmModelStatus.ready;
    return Column(
      children: [
        if (!modelReady) _modelBanner(context, l10n, model),
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(12),
            children: [
              for (final t in _turns) _MessageBubble(turn: t),
              if (_generating) const _TypingIndicator(),
              if (_crisis) ...[
                const SizedBox(height: 8),
                EmergencySupport(
                  onCall: (phone) => ref.read(phoneDialerProvider).dial(phone),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    enabled: modelReady && !_generating,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: l10n.chatHint,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(color: Color(0xFFE7E1DB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide:
                            const BorderSide(color: AppColors.ctaStart, width: 1.5),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(color: Color(0xFFEFEAE4)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _SendButton(
                  enabled: modelReady && !_generating,
                  tooltip: l10n.chatSend,
                  onTap: _send,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bolla di un messaggio: utente a destra (colore primario), Eliza a sinistra
/// (superficie), messaggi di sistema centrati e discreti.
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.turn});
  final ChatTurn turn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (turn.role == ChatRole.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 24),
        child: Text(
          turn.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    final isUser = turn.role == ChatRole.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        decoration: BoxDecoration(
          gradient: isUser ? AppColors.ctaGradient : null,
          color: isUser ? null : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: isUser
                  ? AppColors.ctaEnd.withValues(alpha: 0.22)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          turn.text,
          style: TextStyle(
            color: isUser ? Colors.white : AppColors.textDark,
            height: 1.35,
          ),
        ),
      ),
    );
  }
}

/// Bottone d'invio circolare a gradiente (testo bianco), come da mockup.
class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.enabled,
    required this.tooltip,
    required this.onTap,
  });
  final bool enabled;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: enabled ? AppColors.ctaGradient : null,
        color: enabled ? null : const Color(0xFFE0DAD3),
        shape: BoxShape.circle,
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.ctaEnd.withValues(alpha: 0.30),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: IconButton(
        icon: const Icon(Icons.send),
        color: Colors.white,
        disabledColor: Colors.white,
        tooltip: tooltip,
        onPressed: enabled ? onTap : null,
      ),
    );
  }
}

/// Indicatore "Eliza sta scrivendo…" mostrato durante la generazione.
class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: scheme.primary),
            ),
            const SizedBox(width: 10),
            Text(AppLocalizations.of(context)!.chatTyping),
          ],
        ),
      ),
    );
  }
}
