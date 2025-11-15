import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  double _speakingSpeed = 1.0;
  String _selectedVoice = 'happy';
  final List<String> _voices = ['happy', 'neutral', 'slow_learner'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _speakingSpeed = prefs.getDouble('speaking_speed') ?? 1.0;
      _selectedVoice = prefs.getString('selected_voice') ?? 'happy';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('speaking_speed', _speakingSpeed);
    await prefs.setString('selected_voice', _selectedVoice);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
            tooltip: 'Save Settings',
          ),
        ],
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
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              // Speaking Speed Card
              _buildSettingCard(
                context,
                title: 'Speaking Speed',
                child: Column(
                  children: [
                    Slider(
                      value: _speakingSpeed,
                      min: 0.5,
                      max: 2.0,
                      divisions: 15,
                      label: _speakingSpeed.toStringAsFixed(1),
                      onChanged: (value) {
                        setState(() => _speakingSpeed = value);
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Slow',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '${_speakingSpeed.toStringAsFixed(1)}x',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF4A90E2),
                              ),
                        ),
                        Text(
                          'Fast',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Voice Selection Card
              _buildSettingCard(
                context,
                title: 'Voice Type',
                child: Column(
                  children: _voices.map((voice) {
                    final isSelected = _selectedVoice == voice;
                    return RadioListTile<String>(
                      title: Text(
                        _getVoiceDisplayName(voice),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        _getVoiceDescription(voice),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      value: voice,
                      groupValue: _selectedVoice,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedVoice = value);
                        }
                      },
                      activeColor: const Color(0xFF4A90E2),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 30),
              // Info Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFF4A90E2)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Settings are saved automatically and will be used in your next practice session.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF424242),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingCard(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  String _getVoiceDisplayName(String voice) {
    switch (voice) {
      case 'happy':
        return 'Happy Voice';
      case 'neutral':
        return 'Neutral Voice';
      case 'slow_learner':
        return 'Slow Learner Voice';
      default:
        return voice;
    }
  }

  String _getVoiceDescription(String voice) {
    switch (voice) {
      case 'happy':
        return 'Cheerful and energetic';
      case 'neutral':
        return 'Clear and balanced';
      case 'slow_learner':
        return 'Extra clear and slower pace';
      default:
        return '';
    }
  }
}

