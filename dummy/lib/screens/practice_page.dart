import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';
import '../widgets/mic_button.dart';
import 'result_page.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  final ApiService _apiService = ApiService();
  
  bool _isRecording = false;
  bool _isPlaying = false;
  String? _audioPath;
  String? _currentWord;
  String? _wordImage;
  
  // Practice words with images (using emoji as placeholders)
  final List<Map<String, String>> _practiceWords = [
    {'word': 'apple', 'image': '🍎'},
    {'word': 'banana', 'image': '🍌'},
    {'word': 'cat', 'image': '🐱'},
    {'word': 'dog', 'image': '🐶'},
    {'word': 'elephant', 'image': '🐘'},
    {'word': 'flower', 'image': '🌸'},
    {'word': 'guitar', 'image': '🎸'},
    {'word': 'house', 'image': '🏠'},
  ];

  @override
  void initState() {
    super.initState();
    _loadRandomWord();
  }

  void _loadRandomWord() {
    final random = _practiceWords.toList()..shuffle();
    setState(() {
      _currentWord = random.first['word'];
      _wordImage = random.first['image'];
    });
  }

  Future<void> _playTTS() async {
    if (_currentWord == null) return;
    
    try {
      setState(() => _isPlaying = true);
      
      // Get TTS audio from backend
      final audioPath = await _apiService.getWordAudio(word: _currentWord!);
      
      // Play audio
      await _player.play(DeviceFileSource(audioPath));
      await _player.onPlayerComplete.first;
      
      setState(() => _isPlaying = false);
    } catch (e) {
      setState(() => _isPlaying = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error playing audio: $e')),
        );
      }
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final appDir = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final path = '${appDir.path}/recording_$timestamp.m4a';
        
        await _recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            sampleRate: 16000,
            numChannels: 1,
          ),
          path: path,
        );
        
        setState(() {
          _isRecording = true;
          _audioPath = path;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission denied')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting recording: $e')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _audioPath = path ?? _audioPath;
      });
      
      if (_audioPath != null && _currentWord != null) {
        await _processAudio();
      }
    } catch (e) {
      setState(() => _isRecording = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error stopping recording: $e')),
        );
      }
    }
  }

  Future<void> _processAudio() async {
    if (_audioPath == null || _currentWord == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final result = await _apiService.processAudio(
        audioPath: _audioPath!,
        expectedWord: _currentWord!,
      );

      if (mounted) {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultPage(
              result: result,
              word: _currentWord!,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing audio: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice'),
        backgroundColor: const Color(0xFF4A90E2),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Word Display Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Image/Emoji
                      Text(
                        _wordImage ?? '📝',
                        style: const TextStyle(fontSize: 80),
                      ),
                      const SizedBox(height: 20),
                      // Word Text
                      Text(
                        _currentWord?.toUpperCase() ?? '',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1976D2),
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                // TTS Play Button
                ElevatedButton.icon(
                  onPressed: _isPlaying ? null : _playTTS,
                  icon: _isPlaying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.volume_up),
                  label: Text(_isPlaying ? 'Playing...' : 'Listen to Word'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF66BB6A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const Spacer(),
                // Mic Button
                MicButton(
                  isRecording: _isRecording,
                  onStart: _startRecording,
                  onStop: _stopRecording,
                ),
                const SizedBox(height: 40),
                // Next Word Button
                TextButton(
                  onPressed: _loadRandomWord,
                  child: const Text('Try Another Word'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

