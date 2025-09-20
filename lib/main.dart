import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _setTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
    _saveTheme(isDark);
  }

  void _resetTheme() {
    setState(() {
      _themeMode = ThemeMode.light;
    });
    _saveTheme(false);
  }

  Future<void> _saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isDarkMode", isDark);
  }

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool("isDarkMode") ?? false;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Flutter Assignment",
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      home: HomePage(
        isDarkMode: _themeMode == ThemeMode.dark,
        setTheme: _setTheme,
        resetTheme: _resetTheme,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) setTheme;
  final VoidCallback resetTheme;

  const HomePage({
    super.key,
    required this.isDarkMode,
    required this.setTheme,
    required this.resetTheme,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  int _counter = 0;
  bool _isFirstImage = false; // Start with image2.jpeg

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Setup animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation =
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    // Load saved state
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = prefs.getInt("counter") ?? 0;
      _isFirstImage = prefs.getBool("isFirstImage") ?? false;
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("counter", _counter);
    await prefs.setBool("isFirstImage", _isFirstImage);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    _saveState();
  }

  void _toggleImage() {
    setState(() {
      _isFirstImage = !_isFirstImage;
    });
    _controller.forward(from: 0); // restart fade animation
    _saveState();
  }

  Future<void> _reset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Reset"),
        content: const Text(
            "Are you sure you want to reset? This will clear all saved data."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Reset"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      setState(() {
        _counter = 0;
        _isFirstImage = false; // reset to image2.jpeg
      });
      widget.resetTheme();
      _controller.forward(from: 0); // restart animation
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Counter
              const Text('You have pressed increment this many times:'),
              Text(
                '$_counter',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),

              // Increment button
              ElevatedButton(
                onPressed: _incrementCounter,
                child: const Text("Increment"),
              ),
              const SizedBox(height: 30),

              // FadeTransition Image
              FadeTransition(
                opacity: _animation,
                child: Image.asset(
                  _isFirstImage ? "assets/image1.jpg" : "assets/image2.jpeg",
                  height: 200,
                ),
              ),
              const SizedBox(height: 20),

              // Toggle image button
              ElevatedButton(
                onPressed: _toggleImage,
                child: const Text("Toggle Image"),
              ),
              const SizedBox(height: 30),

              // Theme toggle switch
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Light"),
                  Switch(
                    value: widget.isDarkMode,
                    onChanged: widget.setTheme,
                  ),
                  const Text("Dark"),
                ],
              ),
              const SizedBox(height: 30),

              // Reset button
              ElevatedButton(
                onPressed: _reset,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Reset"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
