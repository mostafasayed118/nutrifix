import 'package:fitness_workout_app_1/core/ai/plan_document.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _invalid(String message) => throwsA(
      isA<InvalidPlanResponseException>()
          .having((error) => error.message, 'message', message),
    );

void main() {
  const fallback = 'Generated Plan';

  test('strips markdown markers and titles from the first non-empty line', () {
    final document = parsePlanDocument(
      '*Day 1*\n# Warm up\n- Squats 3x10',
      fallbackTitle: fallback,
    );

    expect(document.description, 'Day 1\n Warm up\n- Squats 3x10');
    expect(document.title, 'Day 1');
  });

  test('uses an explicit Title line and drops its scaffolding', () {
    final document = parsePlanDocument(
      'Title: Push Pull\nDescription: Day 1: bench 3x10.',
      fallbackTitle: fallback,
    );

    expect(document.title, 'Push Pull');
    expect(document.description, 'Day 1: bench 3x10.');
  });

  test('falls back to the caller title when only a Description is given', () {
    final document = parsePlanDocument(
      'Description: Day 1: bench 3x10.',
      fallbackTitle: fallback,
    );

    expect(document.title, fallback);
    expect(document.description, 'Day 1: bench 3x10.');
  });

  test('keeps the body below a Title line that has no Description', () {
    final document = parsePlanDocument(
      'Title: Push Pull\nSquats 3x10',
      fallbackTitle: fallback,
    );

    expect(document.title, 'Push Pull');
    expect(document.description, 'Squats 3x10');
  });

  test('rejects an empty reply', () {
    expect(
      () => parsePlanDocument('   \n  ', fallbackTitle: fallback),
      _invalid('Response is empty.'),
    );
  });

  test('rejects an oversized reply', () {
    expect(
      () => parsePlanDocument('x' * 20001, fallbackTitle: fallback),
      _invalid('Response is too long.'),
    );
  });

  test('rejects a reply over a caller-supplied length limit', () {
    expect(
      () => parsePlanDocument(
        'x' * 10,
        fallbackTitle: fallback,
        maxResponseLength: 5,
      ),
      _invalid('Response is too long.'),
    );
  });

  test('rejects a refusal instead of returning it', () {
    expect(
      () => parsePlanDocument(
        'As an AI I cannot create that plan.',
        fallbackTitle: fallback,
      ),
      _invalid('Model refused the request.'),
    );
  });

  test('rejects a reply with no plan body', () {
    expect(
      () => parsePlanDocument('Title: Push Pull', fallbackTitle: fallback),
      _invalid('Response has no plan body.'),
    );
  });

  test('looksLikeRefusal spots every refusal marker', () {
    const refusals = <String>[
      "I'm sorry, I can't help with that.",
      'I am sorry, but no.',
      'I cannot create that plan.',
      'I can not create that plan.',
      'As an AI I am unable to assist.',
      "I can't help with that request.",
      'I cannot help with that.',
      'I am unable to help.',
    ];

    for (final refusal in refusals) {
      expect(looksLikeRefusal(refusal), isTrue, reason: refusal);
    }
    expect(looksLikeRefusal('Title: Push Pull\nDay 1: bench 3x10.'), isFalse);
  });
}
