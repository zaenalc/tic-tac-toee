import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF0F172A), // #0f172a
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white, fontFamily: 'Arial'),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E293B)),
      ),
      home: const TicTacToeScreen(),
    );
  }
}

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<String> cells = List.filled(9, '');
  String currentTurn = 'X';
  bool gameOver = false;
  int scoreX = 0;
  int scoreO = 0;
  int scoreD = 0;
  String statusText = 'Ready';
  
  final int winLimit = 5;

  final AudioPlayer winSound = AudioPlayer();
  final AudioPlayer loseSound = AudioPlayer(); // Same functionality needed if we consider local play just as a "win"
  final AudioPlayer drawSound = AudioPlayer();

  @override
  void initState() {
    super.initState();
    // Pre-load audio from URLs
    winSound.setSourceUrl('https://actions.google.com/sounds/v1/cartoon/clang_and_wobble.ogg');
    drawSound.setSourceUrl('https://actions.google.com/sounds/v1/cartoon/pop.ogg');
    statusText = 'Turn: $currentTurn';
  }
  
  @override
  void dispose() {
    winSound.dispose();
    loseSound.dispose();
    drawSound.dispose();
    super.dispose();
  }

  void move(int i) {
    if (gameOver || cells[i].isNotEmpty) return;

    setState(() {
      cells[i] = currentTurn;
      checkWin();
      if (!gameOver) {
        currentTurn = currentTurn == 'X' ? 'O' : 'X';
        statusText = 'Turn: $currentTurn';
      }
    });
  }

  void checkWin() {
    const List<List<int>> p = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Cols
      [0, 4, 8], [2, 4, 6]             // Diagonals
    ];

    for (var c in p) {
      int a = c[0], b = c[1], d = c[2];

      if (cells[a].isNotEmpty &&
          cells[a] == cells[b] &&
          cells[a] == cells[d]) {
        
        setState(() {
          gameOver = true;
          String winner = cells[a];
          
          if (winner == 'X') {
            scoreX++;
          } else {
            scoreO++;
          }

          statusText = "🎉 $winner WIN! 🏆 😄";
          winSound.resume(); // Play sound
        });

        checkMatchWinner();
        if (scoreX < winLimit && scoreO < winLimit) {
          Future.delayed(const Duration(seconds: 1), resetBoard);
        } else {
           Future.delayed(const Duration(milliseconds: 1500), resetMatch);
        }
        return;
      }
    }

    checkDraw();
  }

  void checkDraw() {
    if (!cells.contains('')) {
      setState(() {
        gameOver = true;
        scoreD++;
        statusText = "😐 DRAW!";
        drawSound.resume();
      });
      Future.delayed(const Duration(seconds: 1), resetBoard);
    }
  }

  void checkMatchWinner() {
    if (scoreX >= winLimit || scoreO >= winLimit) {
      String matchWinner = scoreX >= winLimit ? 'X' : 'O';
      setState(() {
        statusText = "🏆 $matchWinner WIN MATCH!";
      });
    }
  }

  void resetBoard() {
    if (scoreX >= winLimit || scoreO >= winLimit) return;
    setState(() {
      cells = List.filled(9, '');
      currentTurn = 'X';
      gameOver = false;
      statusText = 'Turn: $currentTurn';
    });
  }
  
  void resetMatch() {
    setState(() {
      cells = List.filled(9, '');
      currentTurn = 'X';
      gameOver = false;
      scoreX = 0;
      scoreO = 0;
      scoreD = 0;
      statusText = 'Turn: $currentTurn';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              '🎮 Tic Tac Toe',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Scoreboard
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildScoreBox('🟢 X: $scoreX'),
                const SizedBox(width: 10),
                _buildScoreBox('🔵 O: $scoreO'),
                const SizedBox(width: 10),
                _buildScoreBox('⚪ Draw: $scoreD'),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // Status Text
            Text(
              statusText,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
            ),
            
            const SizedBox(height: 30),
            
            // Board
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 350, maxHeight: 350),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => move(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              cells[index],
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: cells[index] == 'X' ? Colors.greenAccent : (cells[index] == 'O' ? Colors.lightBlueAccent : Colors.white),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
