import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:landaya/theme.dart';

class JejakHutanScreen extends StatefulWidget {
  const JejakHutanScreen({Key? key}) : super(key: key);

  @override
  State<JejakHutanScreen> createState() => _JejakHutanScreenState();
}

class _JejakHutanScreenState extends State<JejakHutanScreen> {
  // --- VARIABEL GAME ---
  int score = 0;
  int stage = 1;
  int currentQuestion = 1;
  bool isFirstStart = true;
  int checkpointStage = 1;
  int checkpointScore = 0;

  int maxLives = 3;
  int currentLives = 3;

  int gridSize = 3;
  int pathLength = 3;
  int flashDuration = 600; // Kecepatan munculnya jejak

  List<int> correctPath = []; 
  List<int> playerPath = [];  
  int wrongTapIndex = -1;

  String gameState = 'ready'; 
  Timer? pathTimer;
  final Random random = Random();

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final List<String> _wrongSounds = ['wrong1.mp3', 'wrong2.mp3', 'wrong3.mp3'];

  @override
  void initState() {
    super.initState();
    _loadCheckpoint();
  }

  @override
  void dispose() {
    pathTimer?.cancel();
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
      checkpointStage = prefs.getInt('jejak_hutan_checkpoint') ?? 1;
      checkpointScore = prefs.getInt('jejak_hutan_score') ?? 0;
      stage = checkpointStage;
      score = checkpointScore;
    });
  }

  Future<bool> _updateCheckpoint(int passedStage, int currentScore) async {
    if (passedStage % 2 == 0 && passedStage < 10 && passedStage > checkpointStage) {
      final prefs = await SharedPreferences.getInstance();
      checkpointStage = passedStage;
      checkpointScore = currentScore;
      await prefs.setInt('jejak_hutan_checkpoint', checkpointStage);
      await prefs.setInt('jejak_hutan_score', checkpointScore);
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
      currentLives = maxLives;
    });
    _prepareRound();
  }

  void _prepareRound() async {
    if (currentQuestion > 5) { 
      bool gotCheckpoint = await _updateCheckpoint(stage, score);
      if (gotCheckpoint && mounted) {
        _playSound('win.mp3');
        await _showCheckpointDialog();
      }
      setState(() { stage++; currentQuestion = 1; });
    }

    if (stage > 10) {
      setState(() { gameState = 'win'; });
      _playSound('win.mp3');
      return;
    }

    // --- PENGATURAN TINGKAT KESULITAN & KECEPATAN ---
    if (stage <= 3) {
      gridSize = 3;
      pathLength = 3 + (stage - 1) + (currentQuestion ~/ 2); 
      flashDuration = 600; 
      if (stage == 3) flashDuration = 450; 
    } else if (stage <= 6) {
      gridSize = 4;
      pathLength = 5 + (stage - 4) + (currentQuestion ~/ 2); 
      flashDuration = 350; 
      if (stage >= 5) flashDuration = 250; 
    } else {
      gridSize = 5;
      pathLength = 7 + (stage - 7) + (currentQuestion ~/ 2); 
      flashDuration = 200; 
      if (stage == 10) flashDuration = 100; 
    }

    _generateValidPath();

    setState(() {
      playerPath.clear();
      wrongTapIndex = -1;
      gameState = 'ready';
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) _showPathSequence();
    });
  }

  void _generateValidPath() {
    correctPath.clear();
    int totalTiles = gridSize * gridSize;
    
    int currentIndex = random.nextInt(totalTiles);
    correctPath.add(currentIndex);

    for (int i = 1; i < pathLength; i++) {
      List<int> validNeighbors = _getValidNeighbors(currentIndex, gridSize);
      validNeighbors.removeWhere((n) => correctPath.contains(n));

      if (validNeighbors.isEmpty) {
        _generateValidPath();
        return;
      }

      currentIndex = validNeighbors[random.nextInt(validNeighbors.length)];
      correctPath.add(currentIndex);
    }
  }

  List<int> _getValidNeighbors(int index, int grid) {
    List<int> neighbors = [];
    int row = index ~/ grid;
    int col = index % grid;

    if (row > 0) neighbors.add(index - grid); 
    if (row < grid - 1) neighbors.add(index + grid); 
    if (col > 0) neighbors.add(index - 1); 
    if (col < grid - 1) neighbors.add(index + 1); 

    return neighbors;
  }

  void _showPathSequence() {
    setState(() { gameState = 'showing_path'; });
    
    int step = 0;
    pathTimer = Timer.periodic(Duration(milliseconds: flashDuration), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (step < pathLength) {
          _playSound('flash.mp3');
          playerPath.add(correctPath[step]); 
          step++;
        } else {
          timer.cancel();
          playerPath.clear();
          gameState = 'playing';
        }
      });
    });
  }

  void _onTileTapped(int index) {
    if (gameState != 'playing') return;
    if (playerPath.contains(index)) return; 

    int expectedIndex = correctPath[playerPath.length];

    if (index == expectedIndex) {
      _playSound('flash.mp3'); 
      setState(() {
        playerPath.add(index);
        score += 5;
      });

      if (playerPath.length == correctPath.length) {
        _playSound('correct.mp3');
        setState(() {
          score += (stage * 20);
          gameState = 'round_clear';
        });

        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted) {
            setState(() { currentQuestion++; });
            _prepareRound();
          }
        });
      }
    } else {
      String randomWrong = _wrongSounds[random.nextInt(_wrongSounds.length)];
      _playSound(randomWrong);

      setState(() {
        wrongTapIndex = index;
        currentLives--;
        gameState = 'gameover';
      });

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        if (currentLives <= 0) {
          setState(() {
            isFirstStart = true;
            stage = checkpointStage;
          });
        } else {
          _prepareRound();
        }
      });
    }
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
              const Icon(Icons.flag_circle, color: AppTheme.forestGold, size: 80),
              const SizedBox(height: 15),
              const Text("CHECKPOINT!", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppTheme.darkBrown)),
              const SizedBox(height: 10),
              Text("Jejak tersimpan!\nOtomatis aman di Stage $checkpointStage.", textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.forestGreen)),
              const SizedBox(height: 25),
              ElevatedButton(
                style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(backgroundColor: MaterialStateProperty.all(AppTheme.warmOrange)),
                onPressed: () => Navigator.pop(context),
                child: const Text("LANJUTKAN", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- TAMPILAN UI ---
  @override
  Widget build(BuildContext context) {
    double paddingSarang = gridSize == 3 ? 40.0 : (gridSize == 4 ? 20.0 : 5.0);

    return Scaffold(
      backgroundColor: AppTheme.forestGreen,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/bg.png', fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Container(color: AppTheme.forestGreen)),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                
                Visibility(
                  visible: gameState != 'ready' && gameState != 'win',
                  maintainSize: true, 
                  maintainAnimation: true,
                  maintainState: true,
                  child: _buildLives(),
                ),
                
                const SizedBox(height: 5),
                _buildInstructionText(),
                const SizedBox(height: 15),

                Expanded(
                  flex: 6,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: paddingSarang),
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: Container(
                          padding: EdgeInsets.all(gridSize == 5 ? 10 : 15),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(25), 
                            border: Border.all(color: Colors.brown.shade800, width: 8), 
                            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 15, offset: Offset(0, 10))],
                            
                            // --- PERUBAHAN BACKGROUND MENGGUNAKAN GAMBAR ---
                            image: DecorationImage(
                              image: const AssetImage('assets/images/bg.png'),
                              fit: BoxFit.cover,
                              // Agar gambar background tidak menutupi visibilitas titik/jejak:
                              colorFilter: ColorFilter.mode(
                                Colors.black.withOpacity(0.55), // Efek gelap 55%
                                BlendMode.darken,
                              ),
                            ),
                          ),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: gridSize * gridSize,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: gridSize,
                              crossAxisSpacing: 12, 
                              mainAxisSpacing: 12,
                            ),
                            itemBuilder: (context, index) {
                              return _buildPathNode(index);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  flex: 3,
                  child: Center(
                    child: (gameState == 'gameover' && currentLives <= 0) || gameState == 'win'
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
          IconButton(icon: const Icon(Icons.arrow_back_ios, color: AppTheme.darkBrown), onPressed: () => Navigator.pop(context)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), borderRadius: BorderRadius.circular(20), border: Border.all(color: stage == 10 ? AppTheme.raspberryRed : AppTheme.darkBrown, width: 2)),
            child: Text(stage == 10 ? 'NIGHTMARE - S$currentQuestion' : 'Stage $stage - S$currentQuestion', style: TextStyle(fontWeight: FontWeight.bold, color: stage == 10 ? AppTheme.raspberryRed : AppTheme.darkBrown)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(color: AppTheme.polishedBronze, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white, width: 2)),
            child: Text('Skor: $score', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
          (index) => Icon(index < currentLives ? Icons.favorite : Icons.favorite_border, color: AppTheme.raspberryRed, size: 32),
        ),
      ),
    );
  }

  Widget _buildInstructionText() {
    String text = "";
    if (gameState == 'ready') text = "Siap-siap!";
    if (gameState == 'showing_path') text = "Ingat Jejaknya!";
    if (gameState == 'playing') text = "Ikuti Jejak! (${playerPath.length}/$pathLength)";
    if (gameState == 'round_clear') text = "Bagus Sekali!";
    if (gameState == 'win') text = "PENJELAJAH HUTAN!";
    if (gameState == 'gameover') text = currentLives <= 0 ? "Nyawa Habis!" : "Ouch! Salah Jalan!";

    return Stack(
      alignment: Alignment.center,
      children: [
        Text(text, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = 6..color = Colors.white)),
        Text(text, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: gameState == 'gameover' || gameState == 'showing_path' ? AppTheme.raspberryRed : AppTheme.darkBrown)),
      ],
    );
  }

  Widget _buildPathNode(int index) {
    // Karena backgroundnya udah gambar bertekstur, kita bikin titik default-nya lebih keliatan
    Color nodeColor = Colors.white.withOpacity(0.15); 
    Widget? icon;
    
    bool isStartNode = correctPath.isNotEmpty && index == correctPath.first;
    bool isEndNode = correctPath.isNotEmpty && index == correctPath.last;

    if (gameState == 'showing_path') {
      if (playerPath.contains(index)) { 
        nodeColor = Color(0xff588157); 
        if (isStartNode) icon = const Icon(Icons.play_arrow_rounded, color: Colors.white);
        if (isEndNode && playerPath.length == pathLength) icon = const Icon(Icons.flag_rounded, color: Colors.white);
      }
    } 
    else if (gameState == 'playing' || gameState == 'round_clear' || gameState == 'gameover') {
      if (playerPath.contains(index)) {
        nodeColor = Color(0xffbc4749); 
        int stepNum = playerPath.indexOf(index) + 1;
        icon = Text(stepNum.toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22));
      }
      
      if (wrongTapIndex == index) {
        nodeColor = AppTheme.raspberryRed;
        icon = const Icon(Icons.close_rounded, color: Colors.white, size: 30);
      }

      if (gameState == 'gameover' && correctPath.contains(index) && !playerPath.contains(index)) {
         nodeColor = AppTheme.warmOrange.withOpacity(0.3);
      }
    }

    return GestureDetector(
      onTap: () => _onTileTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: nodeColor,
          borderRadius: BorderRadius.circular(15), 
          boxShadow: nodeColor != Colors.white.withOpacity(0.15) 
              ? const [BoxShadow(color: Colors.black38, blurRadius: 3, offset: Offset(2, 3))] 
              : null, 
          border: Border.all(color: Colors.white30, width: 2),
        ),
        child: Center(child: icon),
      ),
    );
  }

  Widget _buildStartButton() {
    return ElevatedButton(
      style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
        backgroundColor: MaterialStateProperty.all(AppTheme.warmOrange),
        padding: MaterialStateProperty.all(const EdgeInsets.symmetric(horizontal: 50, vertical: 20)),
      ),
      onPressed: startGame,
      child: Text('MULAI STAGE $checkpointStage', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildResultArea() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton(
          style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
            backgroundColor: MaterialStateProperty.all(gameState == 'win' ? AppTheme.forestGreen : AppTheme.raspberryRed),
            padding: MaterialStateProperty.all(const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
          ),
          onPressed: () {
            setState(() { isFirstStart = true; });
            startGame();
          },
          child: Text(
            gameState == 'win' ? 'MAIN LAGI MASTER' : 'ULANG STAGE $checkpointStage',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}