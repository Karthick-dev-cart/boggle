import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:boggle/game_logic.dart';
import 'package:boggle/main.dart';

void main() {
  final testGrid = [
    ['C', 'A', 'T', 'S'],
    ['O', 'R', 'E', 'E'],
    ['D', 'O', 'G', 'S'],
    ['X', 'X', 'X', 'X'],
  ];

  test('wordExistsOnBoard finds a word along a straight adjacent path', () {
    expect(wordExistsOnBoard(testGrid, 'CAT'), isTrue);
    expect(wordExistsOnBoard(testGrid, 'CATS'), isTrue);
    expect(wordExistsOnBoard(testGrid, 'DOG'), isTrue);
  });

  test('wordExistsOnBoard rejects a word not spellable on the board', () {
    expect(wordExistsOnBoard(testGrid, 'ZEBRA'), isFalse);
    expect(wordExistsOnBoard(testGrid, 'SNAKE'), isFalse);
  });

  test('wordExistsOnBoard cannot reuse the same cell twice', () {
    // "COCO" would need the C at (0,0) twice; no second C exists.
    expect(wordExistsOnBoard(testGrid, 'COCO'), isFalse);
  });

  test('scoreForWord follows standard Boggle length scoring', () {
    expect(scoreForWord('CAT'), equals(1));
    expect(scoreForWord('CATS'), equals(1));
    expect(scoreForWord('HOUSE'), equals(2));
    expect(scoreForWord('PLANET'), equals(3));
    expect(scoreForWord('MONKEYS'), equals(5));
    expect(scoreForWord('ELEPHANT'), equals(11));
  });

  test('generateBoard produces a full 4x4 grid of single uppercase letters', () {
    final board = generateBoard(Random(1));
    expect(board.length, equals(boardSize));
    for (final row in board) {
      expect(row.length, equals(boardSize));
      for (final letter in row) {
        expect(letter.length, equals(1));
        expect(letter, equals(letter.toUpperCase()));
      }
    }
  });

  testWidgets('Shows the intro with a Start button', (WidgetTester tester) async {
    await tester.pumpWidget(const BoggleApp());
    await tester.pumpAndSettle();

    expect(find.text('Start'), findsOneWidget);
  });
}
