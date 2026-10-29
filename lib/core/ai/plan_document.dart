/// Thrown when an AI reply does not match the plan response contract.
class InvalidPlanResponseException implements Exception {
  const InvalidPlanResponseException(this.message);

  final String message;

  @override
  String toString() => 'InvalidPlanResponseException: $message';
}

class PlanDocument {
  const PlanDocument({required this.title, required this.description});

  final String title;
  final String description;
}

/// Parses the Title/Description response contract shared by every plan.
///
/// [fallbackTitle] is used when the reply carries a Description line but no
/// Title line, so the caller supplies its own localized default.
PlanDocument parsePlanDocument(
  String response, {
  required String fallbackTitle,
  int maxResponseLength = 20000,
}) {
  if (response.trim().length > maxResponseLength) {
    throw const InvalidPlanResponseException('Response is too long.');
  }
  final cleaned = response.replaceAll(RegExp(r'[*#]'), '').trim();
  if (cleaned.isEmpty) {
    throw const InvalidPlanResponseException('Response is empty.');
  }
  if (looksLikeRefusal(cleaned)) {
    throw const InvalidPlanResponseException('Model refused the request.');
  }

  final titleMatch = RegExp(
    r'^\s*Title\s*:\s*(.+)$',
    multiLine: true,
    caseSensitive: false,
  ).firstMatch(cleaned);
  final descriptionMatch = RegExp(
    r'^\s*Description\s*:\s*(.*)$',
    multiLine: true,
    caseSensitive: false,
  ).firstMatch(cleaned);

  final explicitTitle = titleMatch?.group(1)?.trim() ?? '';
  final String title;
  if (explicitTitle.isNotEmpty) {
    title = explicitTitle;
  } else if (descriptionMatch != null) {
    title = fallbackTitle;
  } else {
    title = cleaned
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty);
  }

  final String description;
  if (descriptionMatch != null) {
    final firstLine = descriptionMatch.group(1)!.trim();
    final rest = cleaned.substring(descriptionMatch.end).trim();
    description = [firstLine, if (rest.isNotEmpty) rest]
        .where((part) => part.isNotEmpty)
        .join('\n')
        .trim();
  } else if (titleMatch != null) {
    description = cleaned.replaceFirst(titleMatch.group(0)!, '').trim();
  } else {
    description = cleaned;
  }
  if (description.isEmpty) {
    throw const InvalidPlanResponseException('Response has no plan body.');
  }

  return PlanDocument(title: title, description: description);
}

/// Whether [text] reads like a refusal instead of a plan.
bool looksLikeRefusal(String text) {
  final lower = text.toLowerCase();
  const markers = <String>[
    "i'm sorry",
    'i am sorry',
    "i can't",
    'i cannot',
    'i can not',
    'as an ai',
    "can't help",
    'cannot help',
    'unable to assist',
    'unable to help',
  ];
  return markers.any(lower.contains);
}
