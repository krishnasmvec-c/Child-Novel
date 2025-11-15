import whisper
import numpy as np
from typing import Tuple, List
import os

class WhisperModel:
    """
    Whisper Speech-to-Text model wrapper.
    Uses the 'small' model for CPU-optimized performance.
    """
    
    def __init__(self, model_size: str = "small"):
        """
        Initialize Whisper model.
        
        Args:
            model_size: Model size ('tiny', 'base', 'small', 'medium', 'large')
        """
        print(f"Loading Whisper model: {model_size}")
        self.model = whisper.load_model(model_size)
        print("Whisper model loaded successfully")
    
    def transcribe(self, audio_path: str) -> Tuple[str, List[str]]:
        """
        Transcribe audio file to text and extract phonemes.
        
        Args:
            audio_path: Path to audio file
            
        Returns:
            Tuple of (recognized_text, phonemes_list)
        """
        try:
            # Transcribe audio
            result = self.model.transcribe(
                audio_path,
                language="en",
                task="transcribe",
                fp16=False,  # CPU mode
            )
            
            recognized_text = result["text"].strip().lower()
            
            # Extract phonemes from segments
            # Note: Whisper doesn't directly provide phonemes, so we'll use
            # a simple phoneme approximation based on the recognized text
            phonemes = self._text_to_phonemes(recognized_text)
            
            return recognized_text, phonemes
            
        except Exception as e:
            print(f"Error in Whisper transcription: {e}")
            return "", []
    
    def _text_to_phonemes(self, text: str) -> List[str]:
        """
        Convert text to phoneme list using simple mapping.
        In production, use a proper phoneme converter like espeak or CMUdict.
        """
        # Simple phoneme mapping (simplified for demo)
        # In production, use espeak-ng or CMU Pronouncing Dictionary
        phoneme_map = {
            'a': ['AE'], 'e': ['EH'], 'i': ['IH'], 'o': ['AA'], 'u': ['UH'],
            'b': ['B'], 'c': ['K'], 'd': ['D'], 'f': ['F'], 'g': ['G'],
            'h': ['HH'], 'j': ['JH'], 'k': ['K'], 'l': ['L'], 'm': ['M'],
            'n': ['N'], 'p': ['P'], 'q': ['K'], 'r': ['R'], 's': ['S'],
            't': ['T'], 'v': ['V'], 'w': ['W'], 'x': ['K', 'S'], 'y': ['Y'], 'z': ['Z'],
        }
        
        phonemes = []
        for char in text.lower():
            if char.isalpha() and char in phoneme_map:
                phonemes.extend(phoneme_map[char])
        
        return phonemes

