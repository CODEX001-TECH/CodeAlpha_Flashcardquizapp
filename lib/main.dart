import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import './providers/flashcard_provider.dart';
import './widgets/flashcard_widget.dart';
import './screens/add_edit_flashcard_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase init error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => FlashcardProvider(),
      child: MaterialApp(
        title: 'Flashcard Quiz',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.deepPurple,
          scaffoldBackgroundColor: const Color(0xFF0F0F1E),
          textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _nextCard(int total) {
    setState(() {
      _currentIndex = (_currentIndex + 1) % total;
    });
  }

  void _previousCard(int total) {
    setState(() {
      _currentIndex = (_currentIndex - 1 + total) % total;
    });
  }

  // Get a dynamic color based on the current index
  Color _getDynamicColor() {
    final List<Color> accentColors = [
      Colors.deepPurple,
      Colors.blueAccent,
      Colors.pinkAccent,
      Colors.orangeAccent,
      Colors.tealAccent,
      Colors.redAccent,
    ];
    return accentColors[_currentIndex % accentColors.length];
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FlashcardProvider>(context);
    final flashcards = provider.flashcards;
    final dynamicColor = _getDynamicColor();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0A0A12),
        ),
        child: Stack(
          children: [
            // Background decorative elements
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dynamicColor.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blueAccent.withOpacity(0.05),
                ),
              ),
            ),
            
            // Main Content
            SafeArea(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent))
                  : SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            children: [
                              // Progress Tracker
                              if (flashcards.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                  child: Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: LinearProgressIndicator(
                                          value: (flashcards.isEmpty) ? 0 : (_currentIndex + 1) / flashcards.length,
                                          backgroundColor: Colors.white.withOpacity(0.05),
                                          valueColor: AlwaysStoppedAnimation<Color>(dynamicColor),
                                          minHeight: 4,
                                        ),
                                      ),
                                      if (provider.isFetchingCloud)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Text(
                                            'Connecting to Global Database...',
                                            style: GoogleFonts.outfit(
                                              fontSize: 10,
                                              color: dynamicColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ).animate().fadeIn().shimmer(),
                                    ],
                                  ),
                                ).animate().fadeIn().scaleX(),

                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          provider.activeCategory != null ? '${provider.activeCategory} Quiz' : 'Flashcard Quiz',
                                          style: GoogleFonts.outfit(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          'Keep studying, you got this!',
                                          style: GoogleFonts.outfit(
                                            fontSize: 14,
                                            color: Colors.white.withOpacity(0.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        // Explore Decks Button
                                        PopupMenuButton<String>(
                                          onSelected: (topic) {
                                            provider.generateDeck(topic);
                                            setState(() => _currentIndex = 0);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text(topic == 'All' ? 'Showing All Flashcards!' : '$topic Deck Loaded!'),
                                                duration: const Duration(seconds: 1),
                                                behavior: SnackBarBehavior.floating,
                                              ),
                                            );
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(value: 'All', child: Text('Show All Decks (Mixed)')),
                                            const PopupMenuDivider(),
                                            const PopupMenuItem(value: 'Flutter', child: Text('Flutter Basics')),
                                            const PopupMenuItem(value: 'Science', child: Text('Science & Nature')),
                                            const PopupMenuItem(value: 'Geography', child: Text('Geography & Travel')),
                                            const PopupMenuItem(value: 'History', child: Text('History & Culture')),
                                            const PopupMenuItem(value: 'Space', child: Text('Space Exploration')),
                                            const PopupMenuItem(value: 'Psychology', child: Text('Human Psychology')),
                                            const PopupMenuItem(value: 'Technology', child: Text('Technology & AI')),
                                            const PopupMenuItem(value: 'Food', child: Text('Food & Cuisine')),
                                            const PopupMenuItem(value: 'Mythology', child: Text('World Mythology')),
                                            const PopupMenuItem(value: 'Business', child: Text('Business & Finance')),
                                          ],
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.explore_outlined, color: Colors.white, size: 20),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Shuffle Button
                                        IconButton(
                                          onPressed: () {
                                            provider.shuffleFlashcards();
                                            setState(() => _currentIndex = 0);
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Deck Shuffled!'),
                                                duration: Duration(seconds: 1),
                                                behavior: SnackBarBehavior.floating,
                                              ),
                                            );
                                          },
                                          icon: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.shuffle, color: Colors.white, size: 20),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(builder: (_) => const AddEditFlashcardScreen()),
                                            );
                                          },
                                          icon: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.add, color: Colors.white, size: 20),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              if (flashcards.isEmpty)
                                Center(
                                  child: Text(
                                    'No flashcards yet. Add some!',
                                    style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.5)),
                                  ),
                                )
                              else ...[
                                // Animated Card Entry
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  child: FlashcardWidget(
                                    key: ValueKey(flashcards[_currentIndex].id),
                                    flashcard: flashcards[_currentIndex],
                                  ).animate(key: ValueKey('card_$_currentIndex'))
                                   .fadeIn(duration: 400.ms)
                                   .moveX(begin: 100, end: 0, curve: Curves.easeOutBack)
                                   .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
                                ),
                                
                                const SizedBox(height: 20),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 40),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _buildNavButton(
                                        icon: Icons.arrow_back_ios_new,
                                        label: 'Prev',
                                        onPressed: () => _previousCard(flashcards.length),
                                      ),
                                      Text(
                                        '${_currentIndex + 1} / ${flashcards.length}',
                                        style: GoogleFonts.outfit(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white.withOpacity(0.8),
                                        ),
                                      ),
                                      _buildNavButton(
                                        icon: Icons.arrow_forward_ios,
                                        label: 'Next',
                                        onPressed: () => _nextCard(flashcards.length),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => AddEditFlashcardScreen(
                                              flashcard: flashcards[_currentIndex],
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.edit_outlined, size: 20),
                                      label: const Text('Edit'),
                                      style: TextButton.styleFrom(foregroundColor: Colors.blueAccent),
                                    ),
                                    const SizedBox(width: 20),
                                    TextButton.icon(
                                      onPressed: () {
                                        Provider.of<FlashcardProvider>(context, listen: false)
                                            .deleteFlashcard(flashcards[_currentIndex].id);
                                        setState(() {
                                          if (_currentIndex >= flashcards.length - 1 && _currentIndex > 0) {
                                            _currentIndex--;
                                          }
                                        });
                                      },
                                      icon: const Icon(Icons.delete_outline, size: 20),
                                      label: const Text('Delete'),
                                      style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                                    ),
                                  ],
                                ),
                              ],
                              const Spacer(),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavButton({required IconData icon, required String label, required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            if (label == 'Prev') ...[
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (label == 'Next') ...[
              const SizedBox(width: 8),
              Icon(icon, color: Colors.white, size: 16),
            ],
          ],
        ),
      ),
    );
  }
}
