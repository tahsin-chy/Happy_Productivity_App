
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'models/task_model.dart';
import 'pages/welcome_page.dart';
import 'services/api_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';


Future<void> main() async {
  // Initialize Flutter before using Firebase.
  WidgetsFlutterBinding.ensureInitialized();

  // Connect the app to Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Start the Happy Productivity app.
  runApp(const HappyProductivityApp());
}

// ============================================================
// REUSABLE ANIMATION WIDGETS
// ============================================================

class EntranceAnimation extends StatefulWidget {
  const EntranceAnimation({
    super.key,
    required this.child,
    this.delay = 0,
    this.duration = const Duration(milliseconds: 650),
  });

  final Widget child;
  final int delay;
  final Duration duration;

  @override
  State<EntranceAnimation> createState() => _EntranceAnimationState();
}

class _EntranceAnimationState extends State<EntranceAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

class AnimatedPress extends StatefulWidget {
  const AnimatedPress({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<AnimatedPress> createState() => _AnimatedPressState();
}

class _AnimatedPressState extends State<AnimatedPress> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => setState(() => pressed = true),
      onTapUp: (_) => setState(() => pressed = false),
      onTapCancel: () => setState(() => pressed = false),
      child: AnimatedScale(
        scale: pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ============================================================
// GET CURRENT LOCATION
// ============================================================

Future<Position> getCurrentLocation() async {
  try {
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception(
        'Location services are disabled. Please enable location services.',
      );
    }

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception(
        'Location permission was denied. Please allow location access.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission is permanently denied. '
        'Change the location permission in your browser settings.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    ).timeout(const Duration(seconds: 20));

    debugPrint('Latitude: ${position.latitude}');
    debugPrint('Longitude: ${position.longitude}');

    return position;
  } on TimeoutException {
    throw Exception(
      'Location request timed out. Check your internet connection '
      'and browser location permission, then try again.',
    );
  } catch (error) {
    debugPrint('Location error: $error');

    if (error is Exception) {
      rethrow;
    }

    throw Exception(
      'Unable to access your location. Check your browser permission.',
    );
  }
}

// ============================================================
// YOUTUBE VIDEO URL HELPER
// ============================================================

String? extractYouTubeVideoId(String url) {
  try {
    final uri = Uri.parse(url.trim());
    final host = uri.host.toLowerCase();

    if (host != 'youtube.com' &&
        host != 'www.youtube.com' &&
        host != 'm.youtube.com' &&
        host != 'youtu.be' &&
        host != 'www.youtu.be' &&
        host != 'youtube-nocookie.com' &&
        host != 'www.youtube-nocookie.com' &&
        host != 'music.youtube.com') {
      return null;
    }

    String? videoId;

    if (host.contains('youtu.be')) {
      if (uri.pathSegments.isNotEmpty) {
        videoId = uri.pathSegments.first;
      }
    } else if (uri.path == '/watch') {
      videoId = uri.queryParameters['v'];
    } else if (uri.pathSegments.isNotEmpty) {
      final segments = uri.pathSegments;

      if (segments.length >= 2 &&
          (segments[0] == 'shorts' ||
              segments[0] == 'embed' ||
              segments[0] == 'live')) {
        videoId = segments[1];
      }
    }

    if (videoId == null ||
        !RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId)) {
      return null;
    }

    return videoId;
  } catch (_) {
    return null;
  }
}

// ============================================================
// EMBEDDED YOUTUBE VIDEO WIDGET
// ============================================================

class EmbeddedYoutubeVideo extends StatefulWidget {
  const EmbeddedYoutubeVideo({
    super.key,
    required this.videoId,
  });

  final String videoId;

  @override
  State<EmbeddedYoutubeVideo> createState() =>
      _EmbeddedYoutubeVideoState();
}

class _EmbeddedYoutubeVideoState extends State<EmbeddedYoutubeVideo> {
  late final YoutubePlayerController controller;

  @override
  void initState() {
    super.initState();

    controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        strictRelatedVideos: true,
        enableCaption: true,
        privacyEnhancedMode: true,
      ),
    );
  }

  @override
  void dispose() {
    controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(
                  Icons.play_circle_outline,
                  color: Color(0xFF7C3AED),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Embedded Video',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          YoutubePlayer(
            controller: controller,
            aspectRatio: 16 / 9,
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Watch your learning or task video directly inside the app.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SPLASH SCREEN
// ============================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 4), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const WelcomeScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Image.asset(
          'assets/images/white_starting_page.png',
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }
}

// ============================================================
// MAIN APP
// ============================================================

class HappyProductivityApp extends StatelessWidget {
  const HappyProductivityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Happy Productivity',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
        ),
        scaffoldBackgroundColor: const Color(0xFFFDFBFF),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const SplashScreen(),
      routes: {
        '/home': (_) => const MainShell(),
      },
    );
  }
}

// ============================================================
// MAIN SHELL
// ============================================================

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}


class _MainShellState extends State<MainShell> {
  int index = 0;

  final ApiService apiService = ApiService();

  final Map<String, int> dailyRatings = {};

  bool isLoading = false;

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  // Existing demo tasks are preserved.
  List<Task> tasks = [
    Task(
      name: 'Read book',
      time: const TimeOfDay(hour: 8, minute: 0),
      duration: 60,
      priority: 'High',
      resource: 'https://example.com/book',
    ),
    Task(
      name: 'Journal',
      time: const TimeOfDay(hour: 21, minute: 0),
      duration: 30,
      priority: 'Medium',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load tasks from the backend when the app opens.
  Future<void> _loadTasks() async {
    setState(() {
      isLoading = true;
    });

    try {
      final fetchedTasks = await apiService.getTasks();

      if (!mounted) return;

      if (fetchedTasks.isEmpty) {
        // If Firestore is empty, save the existing demo tasks once.
        final demoTasks = List<Task>.from(tasks);
        final savedTasks = <Task>[];

        for (final task in demoTasks) {
          final savedTask = await apiService.createTask(task);
          savedTasks.add(savedTask);
        }

        if (!mounted) return;

        setState(() {
          tasks = savedTasks;
        });
      } else {
        setState(() {
          tasks = fetchedTasks;
        });
      }
    } catch (error) {
      debugPrint('Task loading error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load tasks: $error'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayTasks = tasks.where(
      (task) => DateUtils.isSameDay(task.date, DateTime.now()),
    ).toList();

    final pages = [
      DashboardPage(
        tasks: todayTasks,
        onToggle: _toggleTask,
      ),
      RoutinePage(
        tasks: tasks,
        onToggle: _toggleTask,
        onAdd: _addTask,
      ),
      const JournalPage(),
      MoodPage(
        productivityRating: dailyRatings[_dateKey(DateTime.now())],
        onRatingChanged: (rating) {
          setState(() {
            dailyRatings[_dateKey(DateTime.now())] = rating;
          });
        },
      ),
      const MapsPage(),
      const CommunityPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Happy Productivity',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'AI Support',
            onPressed: _showAiSupport,
            icon: const Icon(Icons.auto_awesome),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: _showProfile,
            icon: const Icon(Icons.person_outline),
          ),
        ],
        bottom: isLoading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: Stack(
        children: List.generate(pages.length, (i) {
          final isSelected = index == i;

          return Positioned.fill(
            child: IgnorePointer(
              ignoring: !isSelected,
              child: AnimatedOpacity(
                opacity: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                child: AnimatedSlide(
                  offset: isSelected
                      ? Offset.zero
                      : const Offset(0.04, 0),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                  child: pages[i],
                ),
              ),
            ),
          );
        }),
      ),
      floatingActionButton: index == 1
          ? AnimatedPress(
              child: FloatingActionButton.extended(
                onPressed: _addTask,
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          setState(() {
            index = value;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: 'Routine',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.mood_outlined),
            selectedIcon: Icon(Icons.mood),
            label: 'Mood',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Maps',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Community',
          ),
        ],
      ),
    );
  }

  // Update task completion in both the app and backend.
  Future<void> _toggleTask(Task task) async {
    final previousValue = task.completed;

    setState(() {
      task.completed = !previousValue;
    });

    try {
      if (task.id == null) {
        throw Exception('Task ID is missing.');
      }

      await apiService.updateTask(task);
    } catch (error) {
      debugPrint('Task update error: $error');

      if (!mounted) return;

      // Restore the previous value if backend update fails.
      setState(() {
        task.completed = previousValue;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update task: $error'),
        ),
      );
    }
  }

  // Create a task in the backend before adding it to the UI.
  Future<void> _addTask() async {
    final task = await showDialog<Task>(
      context: context,
      builder: (_) => const AddTaskDialog(),
    );

    if (!mounted || task == null) return;

    try {
      final savedTask = await apiService.createTask(task);

      if (!mounted) return;

      setState(() {
        tasks.add(savedTask);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task saved successfully!'),
        ),
      );
    } catch (error) {
      debugPrint('Task creation error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save task: $error'),
        ),
      );
    }
  }

  void _showAiSupport() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AiSupportSheet(),
    );
  }

  void _showProfile() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Profile'),
        content: const Text(
          'Authentication, OTP verification and JWT '
          'will be connected during the backend phase.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}


// ============================================================
// DASHBOARD PAGE
// ============================================================

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.tasks,
    required this.onToggle,
  });

  final List<Task> tasks;
  final ValueChanged<Task> onToggle;

  @override
  Widget build(BuildContext context) {
    final completed = tasks.where((task) => task.completed).length;
    final progress = tasks.isEmpty ? 0.0 : completed / tasks.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const EntranceAnimation(
          delay: 0,
          child: _GreetingCard(),
        ),
        const SizedBox(height: 16),
        EntranceAnimation(
          delay: 120,
          child: Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Tasks',
                  value: '${tasks.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  title: 'Done',
                  value: '$completed',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  title: 'Progress',
                  value: '${(progress * 100).round()}%',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        EntranceAnimation(
          delay: 240,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today’s progress',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 9,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const EntranceAnimation(
          delay: 320,
          child: Text(
            'Today’s tasks',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (tasks.isEmpty)
          const EmptyState(
            icon: Icons.event_available,
            text: 'No tasks scheduled for today.',
          )
        else
          ...tasks.map(
            (task) => TaskTile(
              task: task,
              onToggle: () => onToggle(task),
            ),
          ),
        const SizedBox(height: 12),
        EntranceAnimation(
          delay: 400,
          child: AnimatedPress(
            child: FilledButton.icon(
              onPressed: () {
                final nextTasks = tasks
                    .where((task) => !task.completed)
                    .toList();

                if (nextTasks.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FocusPage(
                        task: nextTasks.first,
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Next Task'),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// DAILY PRODUCTIVITY STAR RATING
// ============================================================

class ProductivityRatingCard extends StatelessWidget {
  const ProductivityRatingCard({
    super.key,
    required this.rating,
    required this.onRatingChanged,
  });

  final int? rating;
  final ValueChanged<int> onRatingChanged;

  String get ratingMessage {
    switch (rating) {
      case 1:
        return 'Very unproductive';
      case 2:
        return 'Slightly productive';
      case 3:
        return 'Moderately productive';
      case 4:
        return 'Very productive';
      case 5:
        return 'Extremely productive';
      default:
        return 'How productive was your day?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.star_outline,
                  color: Color(0xFF7C3AED),
                  size: 26,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Rate Your Daily Productivity',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Take a moment to reflect on your day. '
              'Every effort counts!',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 14),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: List.generate(5, (index) {
                  final starNumber = index + 1;
                  final isSelected =
                      rating != null && starNumber <= rating!;

                  return AnimatedPress(
                    child: IconButton(
                      onPressed: () {
                        onRatingChanged(starNumber);
                      },
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: Icon(
                          isSelected ? Icons.star : Icons.star_border,
                          key: ValueKey(isSelected),
                          color: isSelected ? Colors.amber : Colors.grey,
                          size: 36,
                        ),
                      ),
                      tooltip:
                          '$starNumber star${starNumber == 1 ? '' : 's'}',
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                rating == null
                    ? ratingMessage
                    : '$rating/5 - $ratingMessage',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7C3AED),
                ),
              ),
            ),
            if (rating != null) ...[
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'You can change your rating anytime today.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DAILY MOTIVATIONAL QUOTE
// ============================================================

class _GreetingCard extends StatefulWidget {
  const _GreetingCard();

  @override
  State<_GreetingCard> createState() => _GreetingCardState();
}

class _GreetingCardState extends State<_GreetingCard> {
  bool _isVisible = true;
  Timer? _hideTimer;

  static const List<String> _quotes = [
    'Small steps count.',
    'Success is not final, failure is not fatal.',
    'Focus starts with elimination, improves with concentration, and compounds with continuation.',
    'ADHD is not a disorder of knowing what to do, it\'s a disorder of doing what you know — at the right times and places.',
    'You do not have to be perfect. You just have to begin.',
    'Progress is better than perfection.',
    'One task at a time is enough.',
    'Your pace is valid. Keep moving forward.',
    'A little progress each day adds up to big results.',
    'Start where you are. Use what you have. Do what you can.',
    'You are allowed to take breaks and start again.',
    'Done is better than perfect.',
    'Your future self will thank you for starting today.',
    'Focus on what you can control.',
    'Every small effort is a step forward.',
    'You can do hard things, one step at a time.',
    'Rest is part of productivity, not the opposite of it.',
    'You are making progress even when it feels slow.',
    'Do not compare your beginning with someone else\'s middle.',
    'A fresh start can begin at any moment.',
    'Your habits shape your future.',
    'Consistency matters more than intensity.',
    'You do not need motivation to take the first small step.',
    'Celebrate the little things you accomplish.',
    'Be patient with yourself. Growth takes time.',
    'A difficult day does not mean a difficult life.',
    'Make space for focus and room for rest.',
    'You are more than your productivity.',
    'Keep showing up for yourself.',
    'Tomorrow is another opportunity to grow.',
  ];

  String get _todayQuote {
    final day = DateTime.now().day;
    final quoteIndex = (day - 1).clamp(0, 29);
    return _quotes[quoteIndex];
  }

  @override
  void initState() {
    super.initState();

    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isVisible = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0, -0.15),
          end: Offset.zero,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slideAnimation,
            child: child,
          ),
        );
      },
      child: _isVisible
          ? Card(
              key: const ValueKey('daily_quote'),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      child: Icon(
                        Icons.wb_sunny_outlined,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        _todayQuote,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink(
              key: ValueKey('empty_quote'),
            ),
    );
  }
}

// ============================================================
// ROUTINE PAGE
// ============================================================

class RoutinePage extends StatefulWidget {
  const RoutinePage({
    super.key,
    required this.tasks,
    required this.onAdd,
    required this.onToggle,
  });

  final List<Task> tasks;
  final VoidCallback onAdd;
  final ValueChanged<Task> onToggle;

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  static const int tasksPerPage = 5;
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final totalTasks = widget.tasks.length;

    final totalPages = totalTasks == 0
        ? 1
        : (totalTasks / tasksPerPage).ceil();

    final safePage = currentPage.clamp(0, totalPages - 1);
    final startIndex = safePage * tasksPerPage;

    final endIndex = (startIndex + tasksPerPage)
        .clamp(0, totalTasks)
        .toInt();

    final pageTasks = widget.tasks.sublist(startIndex, endIndex);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const EntranceAnimation(
          child: Text(
            'Routine & Tasks',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text('Create a simple daily plan.'),
        const SizedBox(height: 18),
        if (pageTasks.isEmpty)
          const EmptyState(
            icon: Icons.schedule,
            text: 'Your routine is empty. Add your first task.',
          )
        else
          ...pageTasks.map(
            (task) => TaskTile(
              task: task,
              onToggle: () => widget.onToggle(task),
            ),
          ),
        if (totalTasks > 0) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AnimatedPress(
                child: OutlinedButton.icon(
                  onPressed: safePage > 0
                      ? () {
                          setState(() {
                            currentPage = safePage - 1;
                          });
                        }
                      : null,
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('Previous'),
                ),
              ),
              Text(
                'Page ${safePage + 1} of $totalPages',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              AnimatedPress(
                child: OutlinedButton.icon(
                  onPressed: safePage < totalPages - 1
                      ? () {
                          setState(() {
                            currentPage = safePage + 1;
                          });
                        }
                      : null,
                  icon: const Icon(Icons.chevron_right),
                  label: const Text('Next'),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 70),
      ],
    );
  }
}

// ============================================================
// TASK TILE - TASK NAME ALIGNED TO THE LEFT
// ============================================================

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
  });

  final Task task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return EntranceAnimation(
      duration: const Duration(milliseconds: 450),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: task.completed
              ? Colors.green.withValues(alpha: 0.08)
              : Theme.of(context).cardColor,
        ),
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: task.completed,
                  onChanged: (_) => onToggle(),
                ),
                const SizedBox(width: 8),

                // Expanded makes the task information use
                // the available space and keeps it left-aligned.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            task.name,
                            key: ValueKey(task.completed),
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              decoration: task.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.completed
                                  ? Colors.green
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${task.date.day.toString().padLeft(2, '0')}/'
                        '${task.date.month.toString().padLeft(2, '0')}/'
                        '${task.date.year} • '
                        '${task.time.format(context)} • '
                        '${task.duration} min • ${task.priority}'
                        '${task.resource == null ? '' : ' • Resource attached'}',
                        textAlign: TextAlign.left,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 4),

                IconButton(
                  tooltip: 'Start Focus Mode',
                  icon: const Icon(Icons.play_circle_outline),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FocusPage(task: task),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ADD TASK DIALOG
// ============================================================

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final nameController = TextEditingController();
  final durationController = TextEditingController(text: '30');
  final resourceController = TextEditingController();

  TimeOfDay time = TimeOfDay.now();
  DateTime selectedDate = DateTime.now();
  String priority = 'Medium';

  @override
  void dispose() {
    nameController.dispose();
    durationController.dispose();
    resourceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Task'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Task name',
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start time'),
              subtitle: Text(time.format(context)),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final selected = await showTimePicker(
                  context: context,
                  initialTime: time,
                );

                if (selected != null) {
                  setState(() {
                    time = selected;
                  });
                }
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Task date'),
              subtitle: Text(
                '${selectedDate.day.toString().padLeft(2, '0')}/'
                '${selectedDate.month.toString().padLeft(2, '0')}/'
                '${selectedDate.year}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  helpText: 'Select task date',
                );

                if (pickedDate != null) {
                  setState(() {
                    selectedDate = pickedDate;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: priority,
              decoration: const InputDecoration(
                labelText: 'Priority',
              ),
              items: ['Low', 'Medium', 'High']
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  priority = value ?? 'Medium';
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: resourceController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Resource URL (optional)',
                hintText: 'Paste a YouTube video or website link',
                helperText: 'YouTube links will play inside Focus Mode.',
                prefixIcon: Icon(Icons.link),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        AnimatedPress(
          child: FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final duration = int.tryParse(
                durationController.text.trim(),
              );

              if (name.isEmpty || duration == null || duration <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Enter a task name and a valid duration.',
                    ),
                  ),
                );
                return;
              }

              Navigator.pop(
                context,
                Task(
                  name: name,
                  time: time,
                  duration: duration,
                  priority: priority,
                  date: selectedDate,
                  resource: resourceController.text.trim().isEmpty
                      ? null
                      : resourceController.text.trim(),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// FOCUS PAGE WITH EMBEDDED VIDEO
// ============================================================

class FocusPage extends StatefulWidget {
  const FocusPage({super.key, required this.task});

  final Task task;

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  late int remaining;

  bool running = false;
  bool alarmRinging = false;

  Timer? timer;

  final AudioPlayer alarmPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    remaining = widget.task.duration * 60;
  }

  @override
  void dispose() {
    timer?.cancel();
    alarmPlayer.dispose();
    super.dispose();
  }

  Future<void> startAlarm() async {
    if (!mounted) return;

    setState(() {
      alarmRinging = true;
    });

    try {
      await alarmPlayer.setReleaseMode(ReleaseMode.loop);
      await alarmPlayer.play(AssetSource('sounds/alarm.mp3'));
    } catch (error) {
      debugPrint('Could not play alarm: $error');
    }
  }

  Future<void> stopAlarm() async {
    await alarmPlayer.stop();

    if (!mounted) return;

    setState(() {
      alarmRinging = false;
    });
  }

  void toggleTimer() {
    if (running) {
      timer?.cancel();

      setState(() {
        running = false;
      });

      return;
    }

    if (remaining <= 0) return;

    setState(() {
      running = true;
    });

    timer = Timer.periodic(
      const Duration(seconds: 1),
      (timerInstance) {
        if (!mounted) {
          timerInstance.cancel();
          return;
        }

        if (remaining <= 1) {
          timerInstance.cancel();

          setState(() {
            remaining = 0;
            running = false;
          });

          startAlarm();
        } else {
          setState(() {
            remaining--;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;

    final videoId = widget.task.resource == null
        ? null
        : extractYouTubeVideoId(widget.task.resource!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Mode'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 12),
          const Icon(Icons.center_focus_strong, size: 64),
          const SizedBox(height: 20),
          Text(
            widget.task.name,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: child,
                );
              },
              child: Text(
                '${minutes.toString().padLeft(2, '0')}:'
                '${seconds.toString().padLeft(2, '0')}',
                key: ValueKey(remaining),
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (videoId != null)
            EmbeddedYoutubeVideo(videoId: videoId)
          else if (widget.task.resource != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Attached resource'),
                subtitle: Text(widget.task.resource!),
              ),
            ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              AnimatedPress(
                child: FilledButton.icon(
                  onPressed: alarmRinging ? null : toggleTimer,
                  icon: Icon(
                    running ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(running ? 'Pause' : 'Start'),
                ),
              ),
              AnimatedPress(
                child: OutlinedButton(
                  onPressed: () {
                    timer?.cancel();
                    Navigator.pop(context);
                  },
                  child: const Text('Complete'),
                ),
              ),
              if (alarmRinging)
                AnimatedPress(
                  child: FilledButton.icon(
                    onPressed: stopAlarm,
                    icon: const Icon(Icons.alarm_off),
                    label: const Text('Stop Alarm'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// JOURNAL PAGE
// ============================================================

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const EntranceAnimation(
          child: Text(
            'Daily Journal',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: controller,
          minLines: 10,
          maxLines: 16,
          decoration: const InputDecoration(
            hintText: 'Write what happened today...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        AnimatedPress(
          child: FilledButton.icon(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Journal saved locally for this demo.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.save),
            label: const Text('Save Journal'),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// MOOD PAGE WITH FLOATING EMOJI ANIMATION
// ============================================================

class MoodPage extends StatefulWidget {
  const MoodPage({
    super.key,
    required this.productivityRating,
    required this.onRatingChanged,
  });

  final int? productivityRating;
  final ValueChanged<int> onRatingChanged;

  @override
  State<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends State<MoodPage> {
  double mood = 5;
  double energy = 5;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const EntranceAnimation(
          child: Text(
            'Mood & Energy',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Take a moment to check in with yourself.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        const EntranceAnimation(
          delay: 100,
          child: FloatingMoodAnimation(),
        ),
        const SizedBox(height: 18),
        _SliderCard(
          title: 'Mood',
          icon: Icons.mood,
          value: mood,
          onChanged: (value) {
            setState(() {
              mood = value;
            });
          },
        ),
        const SizedBox(height: 12),
        _SliderCard(
          title: 'Energy',
          icon: Icons.bolt,
          value: energy,
          onChanged: (value) {
            setState(() {
              energy = value;
            });
          },
        ),
        const SizedBox(height: 18),
        EntranceAnimation(
          delay: 150,
          child: ProductivityRatingCard(
            rating: widget.productivityRating,
            onRatingChanged: widget.onRatingChanged,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.insights),
            title: const Text('Today'),
            subtitle: Text(
              'Mood ${mood.round()}/10 • '
              'Energy ${energy.round()}/10',
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// THREE FLOATING EMOJIS
// ============================================================

class FloatingMoodAnimation extends StatefulWidget {
  const FloatingMoodAnimation({super.key});

  @override
  State<FloatingMoodAnimation> createState() =>
      _FloatingMoodAnimationState();
}

class _FloatingMoodAnimationState extends State<FloatingMoodAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  int _emojiSetIndex = 0;

  static const List<List<String>> _emojiSets = [
    ['😊', '😌', '🥰'],
    ['😎', '🤩', '😍'],
    ['😴', '🧘‍♀️', '🌈'],
    ['😁', '💪', '✨'],
    ['😢', '🤗', '🌻'],
    ['😇', '🥳', '💖'],
  ];

  static const List<List<Color>> _backgroundThemes = [
    [
      Color(0xFFFFF1D6),
      Color(0xFFFCE7F3),
    ],
    [
      Color(0xFFE0E7FF),
      Color(0xFFF3E8FF),
    ],
    [
      Color(0xFFE0F2FE),
      Color(0xFFEDE9FE),
    ],
    [
      Color(0xFFDCFCE7),
      Color(0xFFFEF3C7),
    ],
    [
      Color(0xFFFCE7F3),
      Color(0xFFE0F2FE),
    ],
    [
      Color(0xFFFDF2F8),
      Color(0xFFFEF9C3),
    ],
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  void _changeEmojiSet() {
    setState(() {
      _emojiSetIndex =
          (_emojiSetIndex + 1) % _emojiSets.length;
    });
  }

  Widget _buildFloatingEmoji({
    required String emoji,
    required double phase,
    required double size,
  }) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle =
            (_controller.value * 2 * math.pi) + phase;

        final verticalMovement = math.sin(angle) * 12;
        final rotation = math.sin(angle) * 0.10;
        final scale = 1 + (math.sin(angle + 1) * 0.04);

        return Transform.translate(
          offset: Offset(0, verticalMovement),
          child: Transform.rotate(
            angle: rotation,
            child: Transform.scale(
              scale: scale,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: animation,
                      child: child,
                    ),
                  );
                },
                child: Text(
                  emoji,
                  key: ValueKey(emoji),
                  style: TextStyle(
                    fontSize: size,
                    shadows: const [
                      Shadow(
                        color: Color(0x33000000),
                        blurRadius: 10,
                        offset: Offset(2, 5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emojis = _emojiSets[_emojiSetIndex];
    final background = _backgroundThemes[_emojiSetIndex];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _changeEmojiSet,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: background,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: 24,
              left: 35,
              child: Text(
                '✨',
                style: TextStyle(fontSize: 19),
              ),
            ),
            const Positioned(
              top: 42,
              right: 38,
              child: Text(
                '⭐',
                style: TextStyle(fontSize: 17),
              ),
            ),
            const Positioned(
              bottom: 48,
              left: 65,
              child: Text(
                '✦',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
            ),
            const Positioned(
              bottom: 48,
              right: 65,
              child: Text(
                '✧',
                style: TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned(
              left: 28,
              top: 65,
              child: _buildFloatingEmoji(
                emoji: emojis[0],
                phase: 0,
                size: 53,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 38,
              child: Center(
                child: _buildFloatingEmoji(
                  emoji: emojis[1],
                  phase: 2,
                  size: 76,
                ),
              ),
            ),
            Positioned(
              right: 28,
              top: 65,
              child: _buildFloatingEmoji(
                emoji: emojis[2],
                phase: 4,
                size: 53,
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 13,
              child: Text(
                'Tap the emojis to see more ✨',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF77718A),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SLIDER CARD
// ============================================================

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return EntranceAnimation(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(icon),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$title: ${value.round()}/10',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Slider(
                value: value,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MAPS PAGE - OPENSTREETMAP + CURRENT LOCATION
// ============================================================

class MapsPage extends StatefulWidget {
  const MapsPage({super.key});

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage> {
  Position? currentPosition;
  bool isLoading = false;
  String? locationError;

  final MapController mapController = MapController();

  static const LatLng defaultMapCenter = LatLng(
    23.6850,
    90.3563,
  );

  Future<void> _findMyLocation() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      locationError = null;
    });

    try {
      final position = await getCurrentLocation();

      if (!mounted) return;

      setState(() {
        currentPosition = position;
        locationError = null;
      });

      mapController.move(
        LatLng(
          position.latitude,
          position.longitude,
        ),
        15,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your location has been found!'),
        ),
      );
    } catch (error) {
      debugPrint('Map location error: $error');

      if (!mounted) return;

      final message = error.toString().replaceFirst(
            'Exception: ',
            '',
          );

      setState(() {
        locationError = message;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = currentPosition;

    final mapCenter = position == null
        ? defaultMapCenter
        : LatLng(
            position.latitude,
            position.longitude,
          );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const EntranceAnimation(
          child: Text(
            'My Maps',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Explore the map and find your current location.',
        ),
        const SizedBox(height: 16),
        AnimatedPress(
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: isLoading ? null : _findMyLocation,
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.my_location),
              label: Text(
                isLoading
                    ? 'Finding Location...'
                    : 'My Current Location',
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 400,
            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: mapCenter,
                initialZoom: position == null ? 6 : 15,
                minZoom: 3,
                maxZoom: 18,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'my_first_adhd_app_dev',
                ),
                if (position != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                          position.latitude,
                          position.longitude,
                        ),
                        width: 60,
                        height: 60,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 48,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (position == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.map_outlined,
                    size: 38,
                    color: Color(0xFF7C3AED),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Explore the map',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'The map is available even without GPS. '
                    'Tap My Current Location to show your '
                    'position on the map.',
                    textAlign: TextAlign.center,
                  ),
                  if (locationError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      locationError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Color(0xFF7C3AED),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Your Current Coordinates',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Latitude: ${position.latitude}'),
                  const SizedBox(height: 6),
                  Text('Longitude: ${position.longitude}'),
                  const SizedBox(height: 6),
                  Text(
                    'Accuracy: ${position.accuracy.toStringAsFixed(1)} meters',
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        const Text(
          'Map data © OpenStreetMap contributors',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// COMMUNITY PAGE
// ============================================================

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final List<Map<String, String>> posts = [
    {
      'category': 'Focus',
      'text': 'What helps you start a difficult task when motivation is low?',
    },
    {
      'category': 'Routine',
      'text': 'I tried a 5-minute start today and it actually helped.',
    },
  ];

  Future<void> _showPostDialog() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Anonymous Post'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Share something...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          AnimatedPress(
            child: FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Post'),
            ),
          ),
        ],
      ),
    );

    controller.dispose();

    if (!mounted || result == null || result.isEmpty) return;

    setState(() {
      posts.insert(0, {
        'category': 'Community',
        'text': result,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const EntranceAnimation(
          child: Text(
            'Anonymous Community',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'A supportive space for routines, focus and experiences.',
        ),
        const SizedBox(height: 16),
        AnimatedPress(
          child: FilledButton.icon(
            onPressed: _showPostDialog,
            icon: const Icon(Icons.add_comment),
            label: const Text('Create Anonymous Post'),
          ),
        ),
        const SizedBox(height: 16),
        ...posts.map(
          (post) => PostCard(
            category: post['category']!,
            text: post['text']!,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// POST CARD
// ============================================================

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.category,
    required this.text,
  });

  final String category;
  final String text;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool liked = false;
  int likes = 12;

  @override
  Widget build(BuildContext context) {
    return EntranceAnimation(
      duration: const Duration(milliseconds: 450),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Chip(
                label: Text('#${widget.category}'),
              ),
              const SizedBox(height: 6),
              Text(
                widget.text,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  AnimatedPress(
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          liked = !liked;
                          likes += liked ? 1 : -1;
                        });
                      },
                      icon: Icon(
                        liked
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: liked ? Colors.red : null,
                      ),
                    ),
                  ),
                  Text('$likes'),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Comments will be added later.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.comment_outlined),
                    label: const Text('Comment'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// AI SUPPORT
// ============================================================

class AiSupportSheet extends StatelessWidget {
  const AiSupportSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 42),
          const SizedBox(height: 10),
          const Text(
            'AI Support',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This screen is ready for LLM API integration. '
            'Later it can support routine suggestions, journal '
            'reflection and basic emotional support.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          AnimatedPress(
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// REUSABLE WIDGETS
// ============================================================

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// STAT CARD
// ============================================================

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(title),
          ],
        ),
      ),
    );
  }
}
