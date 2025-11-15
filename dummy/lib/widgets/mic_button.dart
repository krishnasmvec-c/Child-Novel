import 'package:flutter/material.dart';

class MicButton extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onStart;
  final VoidCallback onStop;

  const MicButton({
    super.key,
    required this.isRecording,
    required this.onStart,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isRecording ? onStop : onStart,
      onLongPress: onStart,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: isRecording ? Colors.red : const Color(0xFF4A90E2),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isRecording ? Colors.red : const Color(0xFF4A90E2))
                  .withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Icon(
          isRecording ? Icons.stop : Icons.mic,
          color: Colors.white,
          size: 50,
        ),
      ),
    );
  }
}

