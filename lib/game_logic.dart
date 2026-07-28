import 'dart:math';

const boardSize = 4;

/// The classic 16-cube "New Boggle" dice set, so the board never ends up
/// with an unplayable glut of rare letters like Q, X, or Z.
const _dice = [
  'AAEEGN', 'ELRTTY', 'AOOTTW', 'ABBJOO', 'EHRTVW', 'CIMOTU',
  'DISTTY', 'EIOSST', 'DELRVY', 'ACHOPS', 'HIMNQU', 'EEINSU',
  'EEGHNW', 'AFFKPS', 'HLNNRZ', 'DEILRX',
];

List<List<String>> generateBoard(Random rng) {
  final shuffledDice = [..._dice]..shuffle(rng);
  final letters = [
    for (final die in shuffledDice) die[rng.nextInt(die.length)],
  ];
  return List.generate(boardSize, (r) => letters.sublist(r * boardSize, (r + 1) * boardSize));
}

int scoreForWord(String word) => switch (word.length) {
      0 || 1 || 2 => 0,
      3 || 4 => 1,
      5 => 2,
      6 => 3,
      7 => 5,
      _ => 11,
    };

bool _onBoard(int r, int c) => r >= 0 && r < boardSize && c >= 0 && c < boardSize;

/// Checks whether [word] can be traced through adjacent (8-directional),
/// non-repeating cells on [grid]. Used as a standalone, unit-testable
/// correctness check for the path-tracing logic — the interactive UI also
/// enforces adjacency directly as the player taps cells.
bool wordExistsOnBoard(List<List<String>> grid, String word) {
  final upper = word.toUpperCase();
  if (upper.isEmpty) return false;

  bool dfs(int r, int c, int index, Set<(int, int)> visited) {
    if (grid[r][c] != upper[index]) return false;
    final pos = (r, c);
    if (visited.contains(pos)) return false;
    if (index == upper.length - 1) return true;
    final nextVisited = {...visited, pos};
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = r + dr;
        final nc = c + dc;
        if (_onBoard(nr, nc) && dfs(nr, nc, index + 1, nextVisited)) return true;
      }
    }
    return false;
  }

  for (var r = 0; r < boardSize; r++) {
    for (var c = 0; c < boardSize; c++) {
      if (dfs(r, c, 0, {})) return true;
    }
  }
  return false;
}
