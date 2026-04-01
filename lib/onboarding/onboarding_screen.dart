import 'package:flutter/material.dart';
import 'package:landaya/dashboard/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:landaya/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Daftar path gambar onboarding kamu
  final List<String> onboardingImages = [
    'assets/images/1.png',
    'assets/images/2.png',
    'assets/images/3.png',
    'assets/images/4.png',
  ];

  // Fungsi krusial: Menyimpan status bahwa user udah lewat onboarding
  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);

    if (!mounted) return;
    
    // Pindah ke HomeScreen dan jangan biarkan user bisa "back" ke onboarding
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  void _nextPage() {
    if (_currentPage < onboardingImages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding(); // Kalau udah di halaman terakhir, gas ke Home!
    }
  }

  void _skip() {
    _completeOnboarding(); // Skip langsung masuk ke Home
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.forestGreen,
      body: Stack(
        children: [
          
          // --- 1. SLIDER GAMBAR FULLSCREEN ---
          PageView.builder(
            controller: _pageController,
            onPageChanged: (value) {
              setState(() {
                _currentPage = value;
              });
            },
            itemCount: onboardingImages.length,
            itemBuilder: (context, index) {
              return Image.asset(
                onboardingImages[index],
                fit: BoxFit.contain, // Biar pas fullscreen nyesuain HP apapun
                width: double.infinity,
                height: double.infinity,
              );
            },
          ),

          // --- 2. GRADIENT BAWAH (Biar tombol tetep kebaca walau gambarnya terang) ---
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 150,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // --- 3. AREA TOMBOL-TOMBOL (Mengambang di atas gambar) ---
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tombol SKIP di pojok kanan atas
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: TextButton(
                      onPressed: _skip,
                      child: Text(
                        _currentPage == onboardingImages.length - 1 ? "" : "LEWATI",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          shadows: [Shadow(color: Colors.black54, blurRadius: 4)], // Biar kebaca
                        ),
                      ),
                    ),
                  ),
                ),

                // Area Indikator Titik & Tombol Lanjut di bagian bawah
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Indikator Titik-Titik (Dots)
                      Row(
                        children: List.generate(
                          onboardingImages.length,
                          (index) => _buildDot(index),
                        ),
                      ),
                      
                      // Tombol Lanjut / Mulai Main
                      ElevatedButton(
                        style: AppTheme.lightTheme.elevatedButtonTheme.style?.copyWith(
                          backgroundColor: MaterialStateProperty.all(
                            _currentPage == onboardingImages.length - 1 
                                ? AppTheme.forestGreen // Warna beda pas halaman terakhir
                                : AppTheme.warmOrange,
                          ),
                          padding: MaterialStateProperty.all(
                            const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          ),
                          elevation: MaterialStateProperty.all(5),
                        ),
                        onPressed: _nextPage,
                        child: Text(
                          _currentPage == onboardingImages.length - 1 ? "MULAI MAIN" : "LANJUT",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Desain Titik (Dot) yang memanjang pas aktif
  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 10,
      width: _currentPage == index ? 25 : 10, // Kalo aktif dia jadi pil/lonjong
      decoration: BoxDecoration(
        color: _currentPage == index ? AppTheme.forestGold : Colors.white54,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 2)],
      ),
    );
  }
}