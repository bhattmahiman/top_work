import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_settings.dart';
import 'settings_screen.dart';

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  bool internetAvailable = true;
  bool isLoading = false;
  bool _showingOfflineCopy = false;

  List<String> tasks = [];

  // In-memory cache
  List<String> _cachedTasks = [];

  final List<String> sampleTasks = [
    'Maths - Trigonometry - 45 min',
    'Science - Physics - 60 min',
    'English - Grammar - 30 min',
    'Computer - Programming - 45 min',
    'History - Ancient India - 40 min',
    'Gujarati - Literature - 30 min',
  ];

  Future<void> fetchTasks() async {
    if (!internetAvailable) {
      setState(() {
        if (_cachedTasks.isNotEmpty) {
          tasks = List.from(_cachedTasks);
          _showingOfflineCopy = true;
        } else {
          tasks.clear();
          _showingOfflineCopy = false;
        }
      });

      if (_cachedTasks.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No internet and no saved data')),
        );
      }

      return;
    }

    setState(() {
      isLoading = true;
      tasks.clear();
      _showingOfflineCopy = false;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      tasks = List.from(sampleTasks);
      _cachedTasks = List.from(sampleTasks);
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen to global login state
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Hi, ${settings.studentName.isEmpty ? 'Student' : settings.studentName}',
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // Internet Switch
            SwitchListTile(
              title: const Text('Internet available'),
              value: internetAvailable,
              onChanged: (value) {
                setState(() {
                  internetAvailable = value;
                });
              },
            ),

            const SizedBox(height: 10),

            // Login Check
            if (!settings.loggedIn)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Please log in',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              )
            else
              // Fetch Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : fetchTasks,
                  child: const Text('Fetch my tasks'),
                ),
              ),

            const SizedBox(height: 15),

            // Loading Indicator
            if (isLoading && settings.loggedIn)
              const CircularProgressIndicator(),

            // Offline Banner
            if (!isLoading && _showingOfflineCopy)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Offline: showing last copy',
                  style: TextStyle(
                    color: Colors.deepOrange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Task List
            if (!isLoading && settings.loggedIn)
              Expanded(
                child: tasks.isEmpty
                    ? const Center(child: Text('No tasks available'))
                    : ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text('${index + 1}'),
                              ),
                              title: Text(tasks[index]),
                            ),
                          );
                        },
                      ),
              ),

            if (!settings.loggedIn)
              const Expanded(
                child: Center(
                  child: Text(
                    'Login to access your study tasks',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
