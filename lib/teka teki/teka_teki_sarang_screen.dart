import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:landaya/theme.dart';

class TekaTekiSarangScreen extends StatefulWidget {
  const TekaTekiSarangScreen({Key? key}) : super(key: key);

  @override
  State<TekaTekiSarangScreen> createState() => _TekaTekiSarangScreenState();
}

class _TekaTekiSarangScreenState extends State<TekaTekiSarangScreen> {
  // --- VARIABEL GAME ---
  int score = 0;
  int stage = 1;
  int currentQuestion = 1;
  bool isFirstStart = true;
  int checkpointStage = 1;
  int checkpointScore = 0;

  // Variabel Grid Pola
  int gridSize = 3;
  int totalTiles = 9;
  int activeCount = 3;
  int flashDuration = 1500;

  List<int> activeTiles = [];
  List<int> tappedTiles = [];
  int wrongTile = -1;

  String gameState = 'ready';
  Timer? patternTimer;
  final Random random = Random();

  // --- AUDIO SETUP ---
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final List<String> _wrongSounds = ['wrong1.mp3', 'wrong2.mp3', 'wrong3.mp3'];

  @override
  void initState() {
    super.initState();
    _loadCheckpoint();
  }

  @override
  void dispose() {
    patternTimer?.cancel();
    _sfxPlayer.dispose();
    super.dispose();
  }

  void _playSound(String fileName) async {
    final prefs = await SharedPreferences.getInstance();
    bool isSoundEnabled = prefs.getBool('sound_enabled') ?? true;
    
    if (isSoundEnabled) {
      await _sfxPlayer.play(AssetSource('sounds/$fileName'));
    }
  }

  // --- LOGIKA CHECKPOINT ---
  Future<void> _loadCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      checkpointStage = prefs.getInt('teka_teki_checkpoint') ?? 1;
      checkpointScore = prefs.getInt('teka_teki_score') ?? 0;
      stage = checkpointStage;
      score = checkpointScore;
    });
  }

  Future<bool> _updateCheckpoint(int passedStage, int currentScore) async {
    if (passedStage % 2 == 0 &&
        passedStage < 10 &&
        passedStage > checkpointStage) {
      final prefs = await SharedPreferences.getInstance();
      checkpointStage = passedStage;
      checkpointScore = currentScore;
      await prefs.setInt('teka_teki_checkpoint', checkpointStage);
      await prefs.setInt('teka_teki_score', checkpointScore);
      return true;
    }
    return false;
  }

  // --- LOGIKA GAME ---
  void startGame() {
    setState(() {
      score = checkpointScore;
      stage = checkpointStage;
      currentQuestion = 1;
      isFirstStart = false;
    });
    _prepareRound();
  }

  void _prepareRound() async {
    if (currentQuestion > 5) {
      bool gotCheckpoint = await _updateCheckpoint(stage, score);

      if (gotCheckpoint && mounted) {
        _playSound('win.mp3');
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: const Color.fromARGB(255, 252, 236, 185),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.flag_circle,
                      color: AppTheme.forestGold,
                      size: 80,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "CHECKPOINT!",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.darkBrown,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Yey! Kamu berhasil menyelesaikan checkpoint.\n\nKamu akan otomatis kembali ke Stage $checkpointStage jika kalah nanti.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.forestGreen,
                      ),
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton(
                      style: AppTheme.lightTheme.elevatedButtonTheme.style
                          ?.copyWith(
                            backgroundColor: MaterialStateProperty.all(
                              AppTheme.warmOrange,
                            ),
                            padding: MaterialStateProperty.all(
                              const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 15,
                              ),
                            ),
                          ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "LANJUTKAN",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }

      setState(() {
        stage++;
        currentQuestion = 1;
      });
    }

    if (stage > 10) {
      setState(() {
        gameState = 'win';
      });
      _playSound('win.mp3');
      return;
    }

    // --- LOGIKA KECEPATAN FASE ---
    int speedPenalty = (currentQuestion <= 2)
        ? (currentQuestion * 100)
        : (currentQuestion * 200);

    if (stage <= 3) {
      gridSize = 3;
      totalTiles = 9;
      activeCount = 3 + (stage - 1);
      flashDuration = max(400, 1500 - speedPenalty);
    } else if (stage <= 6) {
      gridSize = 4;
      totalTiles = 16;
      activeCount = 4 + (stage - 3);
      flashDuration = 500; // <--- Sesuai request: Di-lock jadi 500ms
    } else {
      gridSize = 5;
      totalTiles = 25;
      activeCount = 6 + (stage - 6);
      flashDuration = max(
        350,
        800 - speedPenalty,
      ); // Lebih gila lagi untuk stage tinggi

      if (stage == 10) {
        flashDuration = 250; // Super kilat
      }
    }

    activeTiles.clear();
    tappedTiles.clear();
    wrongTile = -1;

    Set<int> uniqueTiles = {};
    while (uniqueTiles.length < activeCount) {
      uniqueTiles.add(random.nextInt(totalTiles));
    }
    activeTiles = uniqueTiles.toList();

    setState(() {
      gameState = 'ready';
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      setState(() {
        gameState = 'showing_pattern';
      });
      _playSound('flash.mp3');

      patternTimer = Timer(Duration(milliseconds: flashDuration), () {
        if (mounted) {
          setState(() {
            gameState = 'playing';
          });
        }
      });
    });
  }

  void _onTileTapped(int index) {
    if (gameState != 'playing') return;
    if (tappedTiles.contains(index)) return;

    if (activeTiles.contains(index)) {
      setState(() {
        tappedTiles.add(index);
        score += 5;
      });

      if (tappedTiles.length == activeTiles.length) {
        _playSound('correct.mp3');

        setState(() {
          score += (stage * 20);
          gameState = 'round_clear';
        });

        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted) {
            setState(() {
              currentQuestion++;
            });
            _prepareRound();
          }
        });
      }
    } else {
      String randomWrong = _wrongSounds[random.nextInt(_wrongSounds.length)];
      _playSound(randomWrong);

      setState(() {
        wrongTile = index;
        gameState = 'gameover';
        isFirstStart = true;
        stage = checkpointStage;
      });
    }
  }

  // --- TAMPILAN UI ---
  @override
  Widget build(BuildContext context) {
    // LOGIKA MELEBARKAN SARANG:
    // Stage 1-3 (Grid 3x3) padding 40 supaya kotak
    // Stage 4-6 (Grid 4x4) padding 20 supaya agak melebar
    // Stage 7-10 (Grid 5x5) padding 5 supaya melebar mentok ke pinggir layar!
    double paddingSarang = gridSize == 3 ? 40.0 : (gridSize == 4 ? 20.0 : 5.0);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: const Color.fromARGB(255, 252, 236, 185)),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // --- HEADER ---
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15.0,
                    vertical: 10.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          color: AppTheme.darkBrown,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: stage == 10
                                ? AppTheme.raspberryRed
                                : AppTheme.darkBrown,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          stage == 10
                              ? 'NIGHTMARE - S$currentQuestion'
                              : 'Stage $stage - S$currentQuestion',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: stage == 10
                                ? AppTheme.raspberryRed
                                : AppTheme.darkBrown,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.polishedBronze,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Text(
                          'Skor: $score',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // --- TEKS INSTRUKSI ---
                _buildInstructionText(),

                const SizedBox(height: 20),

                // --- AREA SARANG (GRID) ---
                Expanded(
                  flex: 6,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: paddingSarang,
                      ), // <-- PENGGUNAAN PADDING DINAMIS
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: AnimatedContainer(
                          duration: const Duration(
                            milliseconds: 300,
                          ), // Animasi sarang pas membesar
                          padding: EdgeInsets.all(
                            gridSize == 5 ? 10 : 15,
                          ), // Kalau 5x5 padding dalemnya dikurangin jg
                          decoration: BoxDecoration(
                            color: AppTheme.darkBrown.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: AppTheme.polishedBronze,
                              width: 6,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black45,
                                blurRadius: 15,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: totalTiles,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: gridSize,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                            itemBuilder: (context, index) {
                              return _buildNestHole(index);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // --- AREA TOMBOL BAWAH ---
                Expanded(
                  flex: 3,
                  child: Center(
                    child: gameState == 'gameover' || gameState == 'win'
                        ? _buildResultArea()
                        : (gameState == 'ready' && isFirstStart)
                        ? _buildStartButton()
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER ---
  Widget _buildInstructionText() {
    String text = "";
    if (gameState == 'ready') text = stage == 10 ? "HATI-HATI!" : "Perhatikan!";
    if (gameState == 'showing_pattern') text = "Ingat Pola Ini!";
    if (gameState == 'playing')
      text = "Giliranmu! (${tappedTiles.length}/$activeCount)";
    if (gameState == 'round_clear') text = "Bagus Sekali!";
    if (gameState == 'win') text = "SARANG MASTER!";
    if (gameState == 'gameover') text = "Ranjau! Salah Tekan!";

    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..color = Colors.white,
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: gameState == 'gameover'
                ? AppTheme.raspberryRed
                : gameState == 'round_clear'
                ? AppTheme.forestGreen
                : AppTheme.darkBrown,
          ),
        ),
      ],
    );
  }

  Widget _buildNestHole(int index) {
    Color holeColor = AppTheme.forestGreen; // Default
    Widget? icon;

    if (gameState == 'showing_pattern') {
      if (activeTiles.contains(index)) {
        holeColor = AppTheme.forestGold; // Pola menyala pas ditunjukin
        icon = const Icon(Icons.star_rounded, color: Colors.white, size: 30);
      }
    } else if (gameState == 'playing' ||
        gameState == 'gameover' ||
        gameState == 'round_clear') {
      if (tappedTiles.contains(index)) {
        if (gameState == 'round_clear') {
          holeColor = AppTheme.forestGold;
          icon = const Icon(
            Icons.check_circle_rounded,
            color: Colors.white,
            size: 30,
          );
        } else {
          holeColor = AppTheme.polishedBronze;
          icon = null;
        }
      } else if (wrongTile == index) {
        holeColor = AppTheme.raspberryRed;
        icon = const Icon(Icons.close_rounded, color: Colors.white, size: 30);
      } else if (gameState == 'gameover' && activeTiles.contains(index)) {
        holeColor = AppTheme.forestGold.withOpacity(0.5);
      }
    }

    return GestureDetector(
      onTap: () => _onTileTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: holeColor,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(2, 4),
            ),
          ],
          border: Border.all(color: Colors.white24, width: 2),
        ),
        child: Center(child: icon),
      ),
    );
  }

  Widget _buildStartButton() {
    return ElevatedButton(
      style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
        backgroundColor: MaterialStateProperty.all(AppTheme.warmOrange),
        padding: MaterialStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        ),
      ),
      onPressed: startGame,
      child: Text(
        'MULAI STAGE $checkpointStage',
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildResultArea() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton(
          style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
            backgroundColor: MaterialStateProperty.all(
              gameState == 'win' ? AppTheme.forestGreen : AppTheme.raspberryRed,
            ),
            padding: MaterialStateProperty.all(
              const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            ),
          ),
          onPressed: () {
            setState(() {
              isFirstStart = true;
            });
            startGame();
          },
          child: Text(
            gameState == 'win'
                ? 'MAIN LAGI MASTER'
                : 'ULANG STAGE $checkpointStage',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
