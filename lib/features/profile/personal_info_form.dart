import 'package:flutter/material.dart';

import '../../domain/models/user_profile.dart';
import '../../l10n/app_localizations.dart';

/// Dati personali raccolti dal form (tutti opzionali).
class PersonalInfoData {
  const PersonalInfoData({
    this.firstName,
    this.lastName,
    this.birthDate,
    this.pronoun = Pronoun.nonSpecificato,
    this.occupation,
  });
  final String? firstName;
  final String? lastName;
  final DateTime? birthDate;
  final Pronoun pronoun;
  final String? occupation;
}

String _pronounLabel(AppLocalizations l10n, Pronoun p) => switch (p) {
      Pronoun.lui => l10n.pronounLui,
      Pronoun.lei => l10n.pronounLei,
      Pronoun.neutro => l10n.pronounNeutro,
      Pronoun.nonSpecificato => l10n.pronounUnspecified,
    };

/// Form dei dati personali, riusato dal wizard di onboarding e dalla pagina Profilo.
/// Notifica il genitore a ogni modifica via [onChanged]; il genitore decide quando salvare.
class PersonalInfoForm extends StatefulWidget {
  const PersonalInfoForm({super.key, this.initial, required this.onChanged});
  final UserProfile? initial;
  final ValueChanged<PersonalInfoData> onChanged;

  @override
  State<PersonalInfoForm> createState() => _PersonalInfoFormState();
}

class _PersonalInfoFormState extends State<PersonalInfoForm> {
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _occupation;
  late Pronoun _pronoun;
  DateTime? _birthDate;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _first = TextEditingController(text: p?.firstName ?? '')..addListener(_emit);
    _last = TextEditingController(text: p?.lastName ?? '')..addListener(_emit);
    _occupation = TextEditingController(text: p?.occupation ?? '')..addListener(_emit);
    _pronoun = p?.pronoun ?? Pronoun.nonSpecificato;
    _birthDate = p?.birthDate;
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _occupation.dispose();
    super.dispose();
  }

  void _emit() {
    widget.onChanged(PersonalInfoData(
      firstName: _first.text,
      lastName: _last.text,
      birthDate: _birthDate,
      pronoun: _pronoun,
      occupation: _occupation.text,
    ));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
      _emit();
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _first,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.profileFirstName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _last,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.profileLastName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.cake_outlined),
          label: Text(_birthDate == null
              ? l10n.profilePickDate
              : '${l10n.profileBirthDate}: ${_fmtDate(_birthDate!)}'),
          onPressed: _pickDate,
        ),
        const SizedBox(height: 16),
        Text(l10n.profilePronoun, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final p in Pronoun.values)
              ChoiceChip(
                label: Text(_pronounLabel(l10n, p)),
                selected: _pronoun == p,
                onSelected: (_) {
                  setState(() => _pronoun = p);
                  _emit();
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _occupation,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.profileOccupation,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
