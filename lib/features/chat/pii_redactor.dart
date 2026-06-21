final RegExp _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+');
// sequenze telefoniche: cifra iniziale (eventuale +), poi ≥6 tra cifre/spazi/().- , cifra finale
final RegExp _phone = RegExp(r'\+?\d[\d\s().-]{5,}\d');

/// Rimuove PII di contatto (email, telefoni) dal testo PRIMA dell'invio all'LLM.
/// Conservativo: NON tenta di rilevare nomi propri (mitigati dal system prompt
/// che vieta a Livie di chiedere PII). Il testo mostrato all'utente resta l'originale.
String redactPii(String input) =>
    input.replaceAll(_email, '[email]').replaceAll(_phone, '[telefono]');
