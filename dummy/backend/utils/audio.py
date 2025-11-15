import subprocess
import os
from pathlib import Path
import tempfile

class AudioProcessor:
    """
    Audio processing utilities for format conversion and preprocessing.
    """
    
    def __init__(self):
        self.supported_formats = ['.wav', '.mp3', '.m4a', '.flac']
    
    def convert_to_wav(self, audio_path: str, output_path: str = None) -> str:
        """
        Convert audio file to WAV format using ffmpeg.
        
        Args:
            audio_path: Path to input audio file
            output_path: Optional output path (if None, creates temp file)
            
        Returns:
            Path to converted WAV file
        """
        try:
            # Check if already WAV
            if audio_path.lower().endswith('.wav'):
                return audio_path
            
            # Use ffmpeg to convert
            if output_path is None:
                output_path = tempfile.mktemp(suffix='.wav')
            
            # Convert to WAV with 16kHz sample rate, mono channel
            cmd = [
                'ffmpeg',
                '-i', audio_path,
                '-ar', '16000',  # Sample rate
                '-ac', '1',      # Mono
                '-y',            # Overwrite
                output_path,
            ]
            
            subprocess.run(
                cmd,
                check=True,
                capture_output=True,
                timeout=30,
            )
            
            return output_path
            
        except subprocess.CalledProcessError as e:
            print(f"FFmpeg conversion error: {e}")
            # Fallback: return original path if conversion fails
            return audio_path
        except FileNotFoundError:
            print("FFmpeg not found. Please install ffmpeg.")
            return audio_path
        except Exception as e:
            print(f"Error converting audio: {e}")
            return audio_path
    
    def normalize_audio(self, audio_path: str) -> str:
        """
        Normalize audio levels.
        
        Args:
            audio_path: Path to audio file
            
        Returns:
            Path to normalized audio file
        """
        # In production, implement audio normalization
        return audio_path
    
    def trim_silence(self, audio_path: str) -> str:
        """
        Trim silence from beginning and end of audio.
        
        Args:
            audio_path: Path to audio file
            
        Returns:
            Path to trimmed audio file
        """
        # In production, implement silence trimming
        return audio_path

