import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';

void main() {
  group('WorkoutScheduleEntry', () {
    test('toJson/fromJson round-trips every field', () {
      final entry = WorkoutScheduleEntry(
        id: 7,
        date: DateTime(2026, 10, 21),
        hour: 18,
        minute: 45,
        title: 'Upper Body Workout',
        done: true,
      );

      final parsed = WorkoutScheduleEntry.fromJson(entry.toJson());

      expect(parsed.id, 7);
      expect(parsed.date, DateTime(2026, 10, 21));
      expect(parsed.hour, 18);
      expect(parsed.minute, 45);
      expect(parsed.title, 'Upper Body Workout');
      expect(parsed.done, isTrue);
    });

    test('copyWith(done) changes only the done flag', () {
      final entry = WorkoutScheduleEntry(
        id: 3,
        date: DateTime(2026, 10, 21),
        hour: 9,
        minute: 30,
        title: 'Ab Workout',
      );

      final completed = entry.copyWith(done: true);

      expect(completed.done, isTrue);
      expect(completed.id, 3);
      expect(completed.date, DateTime(2026, 10, 21));
      expect(completed.hour, 9);
      expect(completed.minute, 30);
      expect(completed.title, 'Ab Workout');
      expect(entry.done, isFalse);
    });

    test('a row stored before W6 loads with null metrics', () {
      final parsed = WorkoutScheduleEntry.fromJson(<String, dynamic>{
        'id': 4,
        'date': '2026-10-21T00:00:00.000',
        'hour': 7,
        'minute': 15,
        'title': 'Legacy Ride',
        'done': true,
      });

      expect(parsed.id, 4);
      expect(parsed.date, DateTime(2026, 10, 21));
      expect(parsed.hour, 7);
      expect(parsed.minute, 15);
      expect(parsed.title, 'Legacy Ride');
      expect(parsed.done, isTrue);
      expect(parsed.caloriesKcal, isNull);
      expect(parsed.durationMinutes, isNull);
    });

    test('round-trips stored metrics and omits them when absent', () {
      final entry = WorkoutScheduleEntry(
        id: 9,
        date: DateTime(2026, 10, 21),
        hour: 7,
        minute: 15,
        title: 'Ride',
        caloriesKcal: 210,
        durationMinutes: 32,
      );

      final json = entry.toJson();
      expect(json['caloriesKcal'], 210);
      expect(json['durationMinutes'], 32);

      final parsed = WorkoutScheduleEntry.fromJson(json);
      expect(parsed.caloriesKcal, 210);
      expect(parsed.durationMinutes, 32);

      final bare = WorkoutScheduleEntry(
        id: 10,
        date: DateTime(2026, 10, 21),
        hour: 7,
        minute: 15,
        title: 'Bare',
      ).toJson();
      expect(bare.containsKey('caloriesKcal'), isFalse);
      expect(bare.containsKey('durationMinutes'), isFalse);
    });

    test('exercise detail fields round-trip and omit when absent', () {
      final entry = WorkoutScheduleEntry(
        id: 12,
        date: DateTime(2026, 10, 21),
        hour: 7,
        minute: 15,
        title: 'Ride',
        exercises: const [
          WorkoutExerciseEntry(name: 'Squats', detail: '20x'),
        ],
        equipment: const ['Barbell'],
        difficulty: 'Beginner',
      );

      final json = entry.toJson();
      expect(json['exercises'], isNotEmpty);
      expect(json['equipment'], ['Barbell']);
      expect(json['difficulty'], 'Beginner');

      final parsed = WorkoutScheduleEntry.fromJson(json);
      expect(parsed.exercises, hasLength(1));
      expect(parsed.exercises.single.name, 'Squats');
      expect(parsed.exercises.single.detail, '20x');
      expect(parsed.equipment, ['Barbell']);
      expect(parsed.difficulty, 'Beginner');

      final bare = WorkoutScheduleEntry.fromJson(<String, dynamic>{
        'id': 13,
        'date': '2026-10-21T00:00:00.000',
        'hour': 7,
        'minute': 15,
        'title': 'Bare',
        'exercises': 'not-a-list',
        'equipment': 42,
      });
      expect(bare.exercises, isEmpty);
      expect(bare.equipment, isEmpty);
      expect(bare.difficulty, isNull);

      final bareJson = WorkoutScheduleEntry(
        id: 14,
        date: DateTime(2026, 10, 21),
        hour: 7,
        minute: 15,
        title: 'Bare',
      ).toJson();
      expect(bareJson.containsKey('exercises'), isFalse);
      expect(bareJson.containsKey('equipment'), isFalse);
      expect(bareJson.containsKey('difficulty'), isFalse);
    });

    test('copyWith(done) keeps recorded metrics', () {
      final entry = WorkoutScheduleEntry(
        id: 11,
        date: DateTime(2026, 10, 21),
        hour: 7,
        minute: 15,
        title: 'Ride',
        caloriesKcal: 210,
        durationMinutes: 32,
      );

      final completed = entry.copyWith(done: true);

      expect(completed.done, isTrue);
      expect(completed.caloriesKcal, 210);
      expect(completed.durationMinutes, 32);
    });
  });
}
