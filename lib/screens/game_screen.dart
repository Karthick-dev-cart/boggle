import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../game_logic.dart';
import '../services/score_service.dart';
import '../word_bank.dart';

const _sessionSeconds = 90;

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _rng = Random();
  List<List<String>> _grid = [];
  List<(int, int)> _selectedPath = [];
  final Set<String> _foundWords = {};
  int _score = 0;
  int _secondsLeft = _sessionSeconds;
  Timer? _timer;
  bool _started = false;
  bool _gameOver = false;
  int? _best;
  String? _message;

  @override
  void initState() {
    super.initState();
    ScoreService.instance.getBest().then((v) {
      if (mounted) setState(() => _best = v);
    });
  }

  void _startGame() {
    _timer?.cancel();
    setState(() {
      _grid = generateBoard(_rng);
      _selectedPath = [];
      _foundWords.clear();
      _score = 0;
      _secondsLeft = _sessionSeconds;
      _started = true;
      _gameOver = false;
      _message = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) _endGame();
    });
  }

  Future<void> _endGame() async {
    _timer?.cancel();
    setState(() => _gameOver = true);
    final isBest = await ScoreService.instance.saveIfHigher(_score);
    if (mounted && isBest) setState(() => _best = _score);
  }

  String get _currentWord => _selectedPath.map((p) => _grid[p.$1][p.$2]).join();

  void _onTapCell(int r, int c) {
    if (!_started || _gameOver) return;
    final pos = (r, c);
    if (_selectedPath.isEmpty) {
      setState(() => _selectedPath = [pos]);
      return;
    }
    if (_selectedPath.last == pos) {
      setState(() => _selectedPath = _selectedPath.sublist(0, _selectedPath.length - 1));
      return;
    }
    if (_selectedPath.contains(pos)) return;
    final (lr, lc) = _selectedPath.last;
    final adjacent = (r - lr).abs() <= 1 && (c - lc).abs() <= 1;
    if (!adjacent) return;
    setState(() => _selectedPath = [..._selectedPath, pos]);
  }

  void _clearSelection() => setState(() => _selectedPath = []);

  void _submitWord() {
    final word = _currentWord;
    setState(() {
      if (word.length < 3) {
        _message = 'Too short';
      } else if (_foundWords.contains(word)) {
        _message = 'Already found';
      } else if (!wordBank.contains(word)) {
        _message = 'Not in word list';
      } else {
        final points = scoreForWord(word);
        _foundWords.add(word);
        _score += points;
        _message = '$word +$points';
      }
      _selectedPath = [];
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Boggle')),
      body: SafeArea(
        child: !_started ? _buildIntro() : _buildGame(),
      ),
    );
  }

  Widget _buildIntro() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Trace adjacent letters to spell words (3+ letters).\n90 seconds on the clock.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            if (_best != null) Text('Best: $_best', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _startGame, child: const Text('Start')),
          ],
        ),
      ),
    );
  }

  Widget _buildGame() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text('Score: $_score'),
              Text('Time: ${_secondsLeft}s'),
              Text('Best: ${_best ?? 0}'),
            ],
          ),
        ),
        AspectRatio(
          aspectRatio: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: boardSize * boardSize,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: boardSize,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (context, index) {
                final r = index ~/ boardSize;
                final c = index % boardSize;
                return _buildCell(r, c);
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(_currentWord.isEmpty ? ' ' : _currentWord,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(onPressed: _clearSelection, child: const Text('Clear')),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _currentWord.length >= 3 ? _submitWord : null,
              child: const Text('Submit'),
            ),
          ],
        ),
        if (_message != null)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(_message!)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [for (final w in _foundWords) Chip(label: Text(w))],
            ),
          ),
        ),
        if (_gameOver)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                Text('Final score: $_score', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _startGame, child: const Text('Play again')),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCell(int r, int c) {
    final selected = _selectedPath.contains((r, c));
    return GestureDetector(
      onTap: () => _onTapCell(r, c),
      child: Container(
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          _grid[r][c] == 'Q' ? 'Qu' : _grid[r][c],
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
