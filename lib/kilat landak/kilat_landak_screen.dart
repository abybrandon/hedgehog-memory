import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:landaya/theme.dart';
import 'package:landaya/kilat%20landak/kilat_bank_soal_screen.dart';

class KilatLandakScreen extends StatefulWidget {
  const KilatLandakScreen({Key? key}) : super(key: key);

  @override
  State<KilatLandakScreen> createState() => _KilatLandakScreenState();
}

class _KilatLandakScreenState extends State<KilatLandakScreen> {
  // --- VARIABEL GAME ---
  int score = 0;
  int stage = 1;
  int currentQuestion = 1;
  int flashDuration = 1000;
  bool isFirstStart = true;

  // Variabel untuk Checkpoint
  int checkpointStage = 1;
  int checkpointScore = 0; // <--- Variabel baru untuk simpan skor amannya

  String targetText = '';
  List<String> options = [];

  String gameState = 'ready';
  Timer? flashTimer;
  final Random random = Random();

  // --- AUDIO PLAYER SETUP ---
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final List<String> _wrongSounds = ['wrong1.mp3', 'wrong2.mp3', 'wrong3.mp3'];

  @override
  void initState() {
    super.initState();
    _loadCheckpoint();
  }

  @override
  void dispose() {
    flashTimer?.cancel();
    _sfxPlayer.dispose();
    super.dispose();
  }

  // --- FUNGSI PLAY SOUND ---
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
      checkpointStage = prefs.getInt('kilat_checkpoint') ?? 1;
      checkpointScore =
          prefs.getInt('kilat_checkpoint_score') ?? 0; // <--- Load skor amannya
      stage = checkpointStage;
      score =
          checkpointScore; // Pas awal buka, skornya langsung sesuai checkpoint
    });
  }

  Future<void> _updateCheckpoint(
    int currentPassedStage,
    int currentScore,
  ) async {
    // Aturan Checkpoint: Stage genap (2, 4, 6, 8, 10) adalah save point.
    if (currentPassedStage % 2 == 0 && currentPassedStage > checkpointStage) {
      final prefs = await SharedPreferences.getInstance();
      checkpointStage = currentPassedStage;
      checkpointScore = currentScore; // <--- Simpan juga skornya saat ini
      await prefs.setInt('kilat_checkpoint', checkpointStage);
      await prefs.setInt('kilat_checkpoint_score', checkpointScore);
    }
  }

  // --- LOGIKA GAME ---
  void startGame() {
    setState(() {
      // BUKAN DI-RESET KE 0 LAGI, TAPI KEMBALI KE SKOR CHECKPOINT!
      score = checkpointScore;
      stage = checkpointStage;
      currentQuestion = 1;
      gameState = 'ready';
      isFirstStart = false;
    });
    nextRound();
  }

  void nextRound() {
    if (currentQuestion > 5) {
      _updateCheckpoint(
        stage,
        score,
      ); // <--- Kirim skor saat ini untuk disimpan kalau lewat checkpoint
      stage++;
      currentQuestion = 1;
    }

    if (stage > 10) {
      setState(() {
        gameState = 'win';
      });
      _playSound('win.mp3');
      return;
    }

    List<String> currentBank = [];
    if (stage == 1) {
      currentBank =
          KilatBankSoal.stage1[random.nextInt(KilatBankSoal.stage1.length)];
      flashDuration = max(150, 400 - (currentQuestion * 50));
    } else if (stage == 2) {
      currentBank =
          KilatBankSoal.stage2[random.nextInt(KilatBankSoal.stage2.length)];
      flashDuration = max(200, 600 - (currentQuestion * 80));
    } else if (stage == 3) {
      currentBank =
          KilatBankSoal.stage3[random.nextInt(KilatBankSoal.stage3.length)];
      flashDuration = max(300, 800 - (currentQuestion * 100));
    } else if (stage == 4) {
      currentBank =
          KilatBankSoal.stage4[random.nextInt(KilatBankSoal.stage4.length)];
      flashDuration = max(500, 1200 - (currentQuestion * 150));
    } else if (stage == 5) {
      currentBank =
          KilatBankSoal.stage5[random.nextInt(KilatBankSoal.stage5.length)];
      flashDuration = max(600, 1400 - (currentQuestion * 150));
    } else if (stage == 6) {
      currentBank =
          KilatBankSoal.stage6[random.nextInt(KilatBankSoal.stage6.length)];
      flashDuration = max(800, 2000 - (currentQuestion * 200));
    } else if (stage == 7) {
      currentBank =
          KilatBankSoal.stage7[random.nextInt(KilatBankSoal.stage7.length)];
      flashDuration = max(600, 1500 - (currentQuestion * 150));
    } else if (stage == 8) {
      currentBank =
          KilatBankSoal.stage8[random.nextInt(KilatBankSoal.stage8.length)];
      flashDuration = max(700, 1600 - (currentQuestion * 150));
    } else if (stage == 9) {
      currentBank =
          KilatBankSoal.stage9[random.nextInt(KilatBankSoal.stage9.length)];
      flashDuration = max(800, 1800 - (currentQuestion * 150));
    } else if (stage == 10) {
      currentBank =
          KilatBankSoal.stage10[random.nextInt(KilatBankSoal.stage10.length)];
      flashDuration = max(400, 1000 - (currentQuestion * 100));
    }

    targetText = currentBank[random.nextInt(4)];
    options = List.from(currentBank);
    options.shuffle();

    setState(() {
      gameState = 'ready';
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        gameState = 'flashing';
      });

      _playSound('flash.mp3');

      flashTimer = Timer(Duration(milliseconds: flashDuration), () {
        if (mounted) {
          setState(() {
            gameState = 'guessing';
          });
        }
      });
    });
  }

  void checkAnswer(String selectedText) {
    if (gameState != 'guessing') return;

    if (selectedText == targetText) {
      _playSound('correct.mp3');

      setState(() {
        score += (stage * 10);
        currentQuestion++;
        gameState = 'ready';
      });
      nextRound();
    } else {
      String randomWrongSound =
          _wrongSounds[random.nextInt(_wrongSounds.length)];
      _playSound(randomWrongSound);

      setState(() {
        gameState = 'gameover';
        isFirstStart = true;
        stage = checkpointStage;
        // Kita JANGAN ubah nilai 'score' disini.
        // Nanti 'score' otomatis kembali jadi 'checkpointScore' saat user klik tombol 'Ulang Stage' yang memanggil fungsi startGame().
      });
    }
  }

  // --- TAMPILAN UI ---
  @override
  Widget build(BuildContext context) {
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

                const SizedBox(height: 20),

                // --- AREA MAIN ---
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildInstructionText(),
                        const SizedBox(height: 10),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                                return ScaleTransition(
                                  scale: animation,
                                  child: child,
                                );
                              },
                          child: _buildGameArea(),
                        ),
                      ],
                    ),
                  ),
                ),

                // --- AREA TOMBOL JAWABAN ---
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15.0,
                      vertical: 10.0,
                    ),
                    child: gameState == 'guessing'
                        ? _buildAnswerArea()
                        : gameState == 'gameover' || gameState == 'win'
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
    if (gameState == 'ready') text = stage == 10 ? "HATI-HATI!" : "Fokuss!";
    if (gameState == 'flashing') text = "Ingat baik-baik!";
    if (gameState == 'guessing') text = "Tebak yang mana?";
    if (gameState == 'win') text = "KAMU DEWA MEMORI!";
    if (gameState == 'gameover') text = "Yahh, Salah!";

    return Stack(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5
              ..color = Colors.white,
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: stage == 10 && gameState == 'ready'
                ? AppTheme.raspberryRed
                : AppTheme.darkBrown,
          ),
        ),
      ],
    );
  }

  Widget _buildGameArea() {
    if (gameState == 'flashing') {
      return Container(
        key: const ValueKey('flashing'),
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: stage == 10 ? AppTheme.glassBlack : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: stage == 10
                ? AppTheme.raspberryRed
                : AppTheme.polishedBronze,
            width: 5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              targetText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: stage == 10 ? 'Courier' : 'ComicSans',
                fontSize: stage == 1
                    ? 80
                    : stage == 2
                    ? 38
                    : stage == 3
                    ? 30
                    : stage == 5
                    ? 28
                    : stage == 10
                    ? 35
                    : 20,
                fontWeight: FontWeight.w900,
                color: stage == 10 ? Colors.white : AppTheme.darkBrown,
              ),
            ),
          ),
        ),
      );
    } else {
      return Container(
        key: const ValueKey('hidden'),
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          color: AppTheme.darkBrown,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: const Center(
          child: Icon(Icons.help_outline, size: 80, color: Colors.white),
        ),
      );
    }
  }

  Widget _buildAnswerArea() {
    if (stage <= 2 || stage == 7 || stage == 8 || stage == 10) {
      return GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.3,
        children: options.map((text) {
          return ElevatedButton(
            style: AppTheme.lightTheme.elevatedButtonTheme.style,
            onPressed: () => checkAnswer(text),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: stage == 10 ? 'Courier' : 'ComicSans',
                  fontSize: stage == 10 ? 28 : 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          );
        }).toList(),
      );
    } else {
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: options.map((text) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ElevatedButton(
                style: AppTheme.lightTheme.elevatedButtonTheme.style,
                onPressed: () => checkAnswer(text),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    }
  }

  Widget _buildStartButton() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton(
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
        ),
      ],
    );
  }

  Widget _buildResultArea() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            gameState == 'win'
                ? 'LEVEL DEWA!\nKamu berhasil melewati Nightmare Mode!'
                : 'Jawaban yang benar:\n$targetText',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.darkBrown,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),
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
                ? 'MAIN LAGI SULTAN'
                : 'ULANG STAGE $checkpointStage',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
