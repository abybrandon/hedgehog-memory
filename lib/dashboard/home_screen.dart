import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Wajib import ini
import 'package:landaya/acak%20buah/acak_buah_screen.dart';
import 'package:landaya/jejak%20hutan/jejak_hutan.dart';
import 'package:landaya/kilat%20landak/kilat_landak_screen.dart';
import 'package:landaya/teka%20teki/teka_teki_sarang_screen.dart';
import 'package:landaya/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isSoundEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSoundSetting();
  }

  // --- LOGIKA LOAD & SAVE SETTING SUARA ---
  Future<void> _loadSoundSetting() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Default true jika belum pernah disetting
      isSoundEnabled = prefs.getBool('sound_enabled') ?? true;
    });
  }

  Future<void> _toggleSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', value);
    setState(() {
      isSoundEnabled = value;
    });
  }

  // --- POPUP SETTING ---
  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        // Menggunakan StatefulBuilder agar Switch di dalam popup bisa berubah real-time
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: const Color.fromARGB(255, 252, 236, 185), // Warna latar game
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.settings_rounded,
                      color: AppTheme.darkBrown,
                      size: 60,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "PENGATURAN",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.darkBrown,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: AppTheme.polishedBronze, width: 2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isSoundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                                color: isSoundEnabled ? AppTheme.forestGreen : AppTheme.raspberryRed,
                                size: 30,
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                "Efek Suara",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkBrown,
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: isSoundEnabled,
                            activeColor: AppTheme.forestGold,
                            activeTrackColor: AppTheme.forestGreen,
                            inactiveThumbColor: AppTheme.raspberryRed,
                            inactiveTrackColor: Colors.red.shade200,
                            onChanged: (value) {
                              setStateDialog(() {
                                isSoundEnabled = value;
                              });
                              _toggleSound(value); // Simpan ke SharedPreferences
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton(
                      style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
                        backgroundColor: MaterialStateProperty.all(AppTheme.warmOrange),
                        padding: MaterialStateProperty.all(
                          const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "TUTUP",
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 252, 236, 185), // Warna krem latar belakang utama
      body: Stack(
        children: [
          // --- LAYER 1: LATAR BELAKANG GAMBAR (bg.png) ---
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg.png',
              fit: BoxFit.cover, // Menyesuaikan gambar agar menutupi seluruh layar
              errorBuilder: (context, error, stackTrace) => Container(),
            ),
          ),

          // --- LAYER 2: KONTEN UTAMA ---
          SafeArea(
            child: Column(
              children: [
                // --- BAGIAN HEADER (Judul, Tombol Setting & Maskot) ---
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // --- Teks HEDGEHOG (Kuning) ---
                            Stack(
                              children: [
                                Text(
                                  "HEDGEHOG",
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                    foreground: Paint()
                                      ..style = PaintingStyle.stroke
                                      ..strokeWidth = 6
                                      ..color = const Color(0xFF6D4C41),
                                  ),
                                ),
                                const Text(
                                  "HEDGEHOG",
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                    color: Color(0xFFFFD54F), // Warna Kuning Emas
                                  ),
                                ),
                              ],
                            ),
                            // --- Teks NANO MEMORY (Putih) ---
                            Stack(
                              children: [
                                Text(
                                  "NANO MEMORY",
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                    foreground: Paint()
                                      ..style = PaintingStyle.stroke
                                      ..strokeWidth = 6
                                      ..color = const Color(0xFF6D4C41),
                                  ),
                                ),
                                const Text(
                                  "NANO MEMORY",
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                    color: Colors.white, // Warna Putih
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Tombol Setting & Gambar Maskot
                      Row(
                        children: [
                            Image.asset(
                            'assets/images/confused.png',
                            fit: BoxFit.cover,
                            width: 90,
                            height: 90,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.pets,
                              size: 60,
                              color: Color(0xFF6D4C41),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.settings_rounded,
                              color: Colors.white,
                              size: 35,
                            ),
                            onPressed: _showSettingsDialog,
                          ),
                        
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // --- TEKS SUB-JUDUL ---
                const Center(
                  child: Text(
                    "PILIH PERMAINAN",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF6D4C41), // Warna coklat tua
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // --- BAGIAN GRID TOMBOL GAME ---
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: GridView.count(
                      crossAxisCount: 2, // 2 kolom
                      crossAxisSpacing: 10, // Jarak horizontal antar tombol
                      mainAxisSpacing: 30, // Jarak vertikal antar tombol
                      childAspectRatio: 0.8, // Mengatur proporsi tinggi dan lebar kotak
                      children: [
                        _buildGameButton(
                          context,
                          number: "1",
                          title: "KILAT\nLANDAK",
                          imagePath: 'assets/images/btn1.png',
                          function: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const KilatLandakScreen(),
                              ),
                            );
                          },
                        ),
                        _buildGameButton(
                          context,
                          number: "2",
                          title: "TEKA-TEKI\nSARANG",
                          imagePath: 'assets/images/btn2.png',
                          function: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TekaTekiSarangScreen(),
                              ),
                            );
                          },
                        ),
                        _buildGameButton(
                          context,
                          number: "3",
                          title: "ACAK BUAH\nHUTAN",
                          imagePath: 'assets/images/btn3.png',
                          function: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AcakBuahScreen(),
                              ),
                            );
                          },
                        ),
                        _buildGameButton(
                          context,
                          number: "4",
                          title: "JEJAK\nHUTAN",
                          imagePath: 'assets/images/btn4.png',
                          function: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const JejakHutanScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- FUNGSI UNTUK MEMBUAT TOMBOL GAME + NOMOR & BINTANG ---
  Widget _buildGameButton(
    BuildContext context, {
    required String number,
    required String title,
    required String imagePath,
    required VoidCallback function,
  }) {
    return GestureDetector(
      onTap: function,
      child: Column(
        children: [
          // Kotak Gambar dengan Badge Angka & Bintang
          Expanded(
            child: Stack(
              clipBehavior: Clip.none, // Agar bintang dan angka bisa menonjol keluar
              children: [
                // Gambar Utama
                Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Text(
                        'Image',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ),

                // --- BADGE NOMOR (Kiri Atas) ---
                Positioned(
                  top: -5,
                  left: -5,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4B400), // Warna oranye/kuning
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),

                // --- BADGE BINTANG (Kanan Atas) ---
                const Positioned(
                  top: -15,
                  right: -15,
                  child: Icon(
                    Icons.auto_awesome, // Ikon bintang kilauan
                    color: Colors.white,
                    size: 36,
                    shadows: [
                      Shadow(
                        color: Colors.amberAccent,
                        blurRadius: 10,
                        offset: Offset(0, 0),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Teks di bawah gambar
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.darkBrown,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}