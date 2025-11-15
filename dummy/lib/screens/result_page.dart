import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../services/api_service.dart';
import '../widgets/score_display.dart';
import '../widgets/phoneme_list.dart';
import 'practice_page.dart';

class ResultPage extends StatefulWidget {
  final Map<String, dynamic> result;
  final String word;

  const ResultPage({
    super.key,
    required this.result,
    required this.word,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final AudioPlayer _player = AudioPlayer();
  final ApiService _apiService = ApiService();
  bool _isPlayingFeedback = false;
  String? _feedbackAudioPath;

  @override
  void initState() {
    super.initState();
    _saveAttempt();
    _loadFeedbackAudio();
  }

  Future<void> _saveAttempt() async {
    final firebaseService = Provider.of<FirebaseService>(context, listen: false);
    final attempt = PracticeAttempt(
      word: widget.word,
      accuracy: (widget.result['accuracy'] ?? 0.0).toDouble(),
      timestamp: DateTime.now(),
      phonemeScores: Map<String, double>.from(
        widget.result['phoneme_scores'] ?? {},
      ),
      errors: List<String>.from(widget.result['errors'] ?? []),
    );
    await firebaseService.savePracticeAttempt(attempt);
  }

  Future<void> _loadFeedbackAudio() async {
    final ttsUrl = widget.result['tts_audio_url'] as String?;
    if (ttsUrl != null && ttsUrl.isNotEmpty) {
      try {
        _feedbackAudioPath = await _apiService.downloadAudio(ttsUrl);
      } catch (e) {
        // Handle error silently
      }
    }
  }

  Future<void> _playFeedbackAudio() async {
    if (_feedbackAudioPath == null) return;

    setState(() => _isPlayingFeedback = true);
    try {
      await _player.play(DeviceFileSource(_feedbackAudioPath!));
      await _player.onPlayerComplete.first;
    } catch (e) {
      // Handle error
    } finally {
      setState(() => _isPlayingFeedback = false);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accuracy = (widget.result['accuracy'] ?? 0.0).toDouble();
    final recognizedText = widget.result['recognized_text'] ?? '';
    final feedbackText = widget.result['feedback_text'] ?? '';
    final phonemeScores = Map<String, double>.from(
      widget.result['phoneme_scores'] ?? {},
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Score Display
                ScoreDisplay(accuracy: accuracy),
                const SizedBox(height: 30),
                // Recognized Text Card
                _buildInfoCard(
                  context,
                  title: 'You Said',
                  content: recognizedText.isNotEmpty
                      ? recognizedText
                      : 'Could not recognize',
                  icon: Icons.mic,
                  color: const Color(0xFF4A90E2),
                ),
                const SizedBox(height: 20),
                // Expected Word Card
                _buildInfoCard(
                  context,
                  title: 'Expected',
                  content: widget.word,
                  icon: Icons.check_circle,
                  color: const Color(0xFF66BB6A),
                ),
                const SizedBox(height: 30),
                // Phoneme Scores
                if (phonemeScores.isNotEmpty)
                  PhonemeList(phonemeScores: phonemeScores),
                const SizedBox(height: 30),
                // Feedback Card
                if (feedbackText.isNotEmpty)
                  _buildFeedbackCard(context, feedbackText),
                const SizedBox(height: 30),
                // Action Buttons
                ElevatedButton.icon(
                  onPressed: _isPlayingFeedback ? null : _playFeedbackAudio,
                  icon: _isPlayingFeedback
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.volume_up),
                  label: const Text('Listen to Feedback'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9800),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PracticePage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Practice Again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF424242),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackCard(BuildContext context, String feedback) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.feedback, color: Color(0xFFFF9800)),
              const SizedBox(width: 8),
              Text(
                'Feedback',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF424242),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            feedback,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF424242),
                ),
          ),
        ],
      ),
    );
  }
}

