import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:landaya/theme.dart';

class AcakBuahScreen extends StatefulWidget {
  const AcakBuahScreen({Key? key}) : super(key: key);

  @override
  State<AcakBuahScreen> createState() => _AcakBuahScreenState();
}

class _AcakBuahScreenState extends State<AcakBuahScreen> {
  // --- VARIABEL GAME ---
  int score = 0;
  int stage = 1;
  int currentQuestion = 1;
  bool isFirstStart = true;
  int checkpointStage = 1;
  int checkpointScore = 0;

  // Variabel Memori Pasangan
  int maxLives = 3;
  int currentLives = 3;
  int pairsCount = 2;
  int columns = 2;
  int rows = 2;

  List<String> boardCards = [];
  List<bool> flippedCards = [];
  List<bool> matchedCards = [];

  int previousIndex = -1;
  bool isProcessing = false;

  // State: ready, peeking, playing, round_clear, gameover, win
  String gameState = 'ready';
  Timer? peekTimer;
  final Random random = Random();

  // --- SUDAH DIGANTI ---
  // Mengambil gambar dari 1.png sampai 20.png secara otomatis
  final List<String> hedgehogPool = List.generate(
    20,
    (index) => 'assets/acak/${index + 1}.png',
  );

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final List<String> _wrongSounds = ['wrong1.mp3', 'wrong2.mp3', 'wrong3.mp3'];

  @override
  void initState() {
    super.initState();
    _loadCheckpoint();
  }

  @override
  void dispose() {
    peekTimer?.cancel();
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

  Future<void> _loadCheckpoint() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      checkpointStage = prefs.getInt('acak_buah_checkpoint') ?? 1;
      checkpointScore = prefs.getInt('acak_buah_score') ?? 0;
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
      await prefs.setInt('acak_buah_checkpoint', checkpointStage);
      await prefs.setInt('acak_buah_score', checkpointScore);
      return true;
    }
    return false;
  }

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
    if (currentQuestion > 3) {
      bool gotCheckpoint = await _updateCheckpoint(stage, score);
      if (gotCheckpoint && mounted) {
        _playSound('win.mp3');
        await _showCheckpointDialog();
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

    // Penentuan Grid
    if (stage <= 2) {
      columns = 2;
      rows = 3;
      maxLives = 5;
    } else if (stage <= 4) {
      columns = 3;
      rows = 4;
      maxLives = 4;
    } else if (stage <= 7) {
      columns = 4;
      rows = 4;
      maxLives = 4;
    } else {
      columns = 4;
      rows = 5;
      maxLives = 3;
    }

    pairsCount = (columns * rows) ~/ 2;

    // --- SUDAH DIGANTI ---
    // Mengacak list gambar landak setiap kali ronde baru
    hedgehogPool.shuffle();
    boardCards.clear();
    for (int i = 0; i < pairsCount; i++) {
      boardCards.add(hedgehogPool[i]);
      boardCards.add(hedgehogPool[i]);
    }
    boardCards.shuffle();

    // --- LOGIKA PEEKING (NGINTIP) ---
    setState(() {
      flippedCards = List.generate(
        boardCards.length,
        (index) => true,
      ); // Buka semua dulu
      matchedCards = List.generate(boardCards.length, (index) => false);
      currentLives = maxLives;
      gameState = 'peeking';
    });

    // Beri waktu 5 detik buat hapalin
    peekTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          flippedCards = List.generate(
            boardCards.length,
            (index) => false,
          ); // Tutup semua
          gameState = 'playing';
        });
      }
    });
  }

  Future<void> _showCheckpointDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
              ),
              const SizedBox(height: 10),
              Text(
                "Kamu berhasil mengacak-acak buah!\nOtomatis aman di Stage $checkpointStage.",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.forestGreen,
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
                  backgroundColor: MaterialStateProperty.all(
                    AppTheme.warmOrange,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "LANJUTKAN",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onCardTapped(int index) {
    if (gameState != 'playing' ||
        isProcessing ||
        flippedCards[index] ||
        matchedCards[index])
      return;

    _playSound('flash.mp3');
    setState(() {
      flippedCards[index] = true;
    });

    if (previousIndex == -1) {
      previousIndex = index;
    } else {
      isProcessing = true;
      if (boardCards[previousIndex] == boardCards[index]) {
        _playSound('correct.mp3');
        setState(() {
          matchedCards[previousIndex] = true;
          matchedCards[index] = true;
          score += 10;
        });
        _checkWinRound();
      } else {
        String randomWrong = _wrongSounds[random.nextInt(_wrongSounds.length)];
        _playSound(randomWrong);
        setState(() {
          currentLives--;
        });

        if (currentLives <= 0) {
          setState(() {
            gameState = 'gameover';
            isFirstStart = true;
            stage = checkpointStage;
          });
        } else {
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted && gameState == 'playing') {
              setState(() {
                flippedCards[previousIndex] = false;
                flippedCards[index] = false;
                previousIndex = -1;
                isProcessing = false;
              });
            }
          });
          return;
        }
      }
      previousIndex = -1;
      isProcessing = false;
    }
  }

  void _checkWinRound() {
    if (!matchedCards.contains(false)) {
      setState(() {
        score += (stage * 30) + (currentLives * 5);
        gameState = 'round_clear';
      });
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) {
          setState(() {
            currentQuestion++;
          });
          _prepareRound();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.forestGreen,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: AppTheme.forestGreen),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                if (gameState == 'playing' ||
                    gameState == 'peeking' ||
                    gameState == 'round_clear')
                  _buildLives(),
                const SizedBox(height: 5),
                _buildInstructionText(),
                const SizedBox(height: 15),
                Expanded(
                  flex: 7,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15.0),
                    child:
                        (gameState == 'ready' && isFirstStart) ||
                            gameState == 'gameover' ||
                            gameState == 'win'
                        ? const SizedBox.shrink()
                        : _buildDynamicGrid(),
                  ),
                ),
                Expanded(
                  flex: 2,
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppTheme.darkBrown),
            onPressed: () => Navigator.pop(context),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: stage == 10 ? AppTheme.raspberryRed : AppTheme.darkBrown,
                width: 2,
              ),
            ),
            child: Text(
              stage == 10
                  ? 'NIGHTMARE - S$currentQuestion'
                  : 'Stage $stage - S$currentQuestion',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: stage == 10 ? AppTheme.raspberryRed : AppTheme.darkBrown,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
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
    );
  }

  Widget _buildLives() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          maxLives,
          (index) => Icon(
            index < currentLives ? Icons.favorite : Icons.favorite_border,
            color: AppTheme.raspberryRed,
            size: 32,
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionText() {
    String text = "";
    if (gameState == 'ready')
      text = stage == 10 ? "MATA ELANG!" : "Cari Pasangannya!";
    if (gameState == 'peeking') text = "Hapalkan Posisi!";
    if (gameState == 'playing') text = "Awas Salah Pilih!";
    if (gameState == 'round_clear') text = "Sempurna!";
    if (gameState == 'win') text = "PENGUASA HUTAN!";
    if (gameState == 'gameover') text = "Nyawa Habis!";

    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 26,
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
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: gameState == 'gameover' || gameState == 'peeking'
                ? AppTheme.raspberryRed
                : AppTheme.darkBrown,
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicGrid() {
    return Column(
      children: List.generate(
        rows,
        (r) => Expanded(
          child: Row(
            children: List.generate(columns, (c) {
              int index = r * columns + c;
              if (index >= boardCards.length)
                return const Expanded(child: SizedBox.shrink());
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: _buildCard(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(int index) {
    bool isFaceUp = flippedCards[index] || matchedCards[index];
    return GestureDetector(
      onTap: () => _onCardTapped(index),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) =>
            ScaleTransition(
              scale: Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              ),
              child: child,
            ),
        child: isFaceUp ? _buildCardFront(index) : _buildCardBack(index),
      ),
    );
  }

  // --- MODIFIKASI: _buildCardFront ---
  Widget _buildCardFront(int index) {
    bool isMatched = matchedCards[index];
    return Container(
      key: const ValueKey(true),
      decoration: BoxDecoration(
        // Bingkai minimalis, memberikan kesan 'border palingan'
        border: Border.all(
          color: isMatched ? Colors.white : AppTheme.polishedBronze,
          width: 2, // Mengurangi ketebalan border
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 4)),
        ],
      ),
      child: ClipRRect(
        // Mempertahankan rounded corner pada gambar, tapi padding dihapus
        child: Image.asset(
          boardCards[index],
          // Ganti fit agar gambar memenuhi bingkai secara proporsional (cover)
          // Ini mencegah 'kosong disamping nya' dan membuat front langsung image.
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.image_not_supported,
            size: 50,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildCardBack(int index) {
    return Container(
      key: const ValueKey(false),
      decoration: BoxDecoration(
        color: AppTheme.forestGreen,
        // Bingkai belakang tetap dipertahankan
        border: Border.all(color: Colors.white70, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(2, 4)),
        ],
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.forestGreen, AppTheme.darkGreen],
        ),
      ),
      child: const Center(
        // Ikon belakang tetap di tengah, tapi Padding dihapus
        child: Icon(Icons.eco_rounded, color: Colors.white54, size: 80),
      ),
    );
  }

  Widget _buildStartButton() => ElevatedButton(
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

  Widget _buildResultArea() => Column(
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