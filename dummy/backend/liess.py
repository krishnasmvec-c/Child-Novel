import librosa
import numpy as np
from sklearn.metrics.pairwise import cosine_similarity
from typing import Dict, List, Tuple
import os

class LIESSScorer:
    """
    LIESS (Linguistic Integrated Error Scoring System)
    Uses MFCC features and cosine similarity for pronunciation scoring.
    """
    
    def __init__(self, n_mfcc: int = 13):
        """
        Initialize LIESS scorer.
        
        Args:
            n_mfcc: Number of MFCC coefficients to extract
        """
        self.n_mfcc = n_mfcc
        self.reference_templates = {}  # Cache for reference audio templates
    
    def score(
        self,
        audio_path: str,
        expected_word: str,
        recognized_text: str,
        aligned_phonemes: List[Tuple[str, str]],
    ) -> Dict:
        """
        Score pronunciation using LIESS method.
        
        Args:
            audio_path: Path to user's audio recording
            expected_word: Expected word
            recognized_text: Recognized text from Whisper
            aligned_phonemes: List of (expected, recognized) phoneme pairs
            
        Returns:
            Dictionary with accuracy, phoneme_scores, and errors
        """
        try:
            # Extract MFCC features from user audio
            user_mfcc = self._extract_mfcc(audio_path)
            
            # Calculate overall accuracy based on text similarity
            text_similarity = self._calculate_text_similarity(
                expected_word,
                recognized_text,
            )
            
            # Calculate phoneme-level scores
            phoneme_scores = {}
            errors = []
            
            for expected_ph, recognized_ph in aligned_phonemes:
                if expected_ph == recognized_ph:
                    phoneme_scores[expected_ph] = 100.0
                else:
                    # Calculate similarity score for mismatched phonemes
                    similarity = self._phoneme_similarity(expected_ph, recognized_ph)
                    phoneme_scores[expected_ph] = similarity * 100.0
                    
                    if similarity < 0.7:
                        errors.append(f"{expected_ph} -> {recognized_ph}")
            
            # Overall accuracy combines text similarity and phoneme accuracy
            if phoneme_scores:
                avg_phoneme_score = np.mean(list(phoneme_scores.values()))
                overall_accuracy = (text_similarity * 0.6 + avg_phoneme_score / 100 * 0.4) * 100
            else:
                overall_accuracy = text_similarity * 100
            
            return {
                "accuracy": float(overall_accuracy),
                "phoneme_scores": phoneme_scores,
                "errors": errors,
            }
            
        except Exception as e:
            print(f"Error in LIESS scoring: {e}")
            return {
                "accuracy": 0.0,
                "phoneme_scores": {},
                "errors": [],
            }
    
    def _extract_mfcc(self, audio_path: str, sr: int = 16000) -> np.ndarray:
        """
        Extract MFCC features from audio file.
        
        Args:
            audio_path: Path to audio file
            sr: Sample rate
            
        Returns:
            MFCC feature matrix
        """
        try:
            y, sr = librosa.load(audio_path, sr=sr, duration=5.0)
            mfcc = librosa.feature.mfcc(
                y=y,
                sr=sr,
                n_mfcc=self.n_mfcc,
                n_fft=2048,
                hop_length=512,
            )
            # Return mean MFCC across time
            return np.mean(mfcc, axis=1)
        except Exception as e:
            print(f"Error extracting MFCC: {e}")
            return np.zeros(self.n_mfcc)
    
    def _calculate_text_similarity(self, expected: str, recognized: str) -> float:
        """
        Calculate similarity between expected and recognized text.
        Uses Levenshtein distance normalized to [0, 1].
        """
        expected = expected.lower().strip()
        recognized = recognized.lower().strip()
        
        if expected == recognized:
            return 1.0
        
        # Simple character-level similarity
        max_len = max(len(expected), len(recognized))
        if max_len == 0:
            return 0.0
        
        # Calculate Levenshtein distance
        distance = self._levenshtein_distance(expected, recognized)
        similarity = 1.0 - (distance / max_len)
        
        return max(0.0, similarity)
    
    def _levenshtein_distance(self, s1: str, s2: str) -> int:
        """Calculate Levenshtein distance between two strings."""
        if len(s1) < len(s2):
            return self._levenshtein_distance(s2, s1)
        
        if len(s2) == 0:
            return len(s1)
        
        previous_row = range(len(s2) + 1)
        for i, c1 in enumerate(s1):
            current_row = [i + 1]
            for j, c2 in enumerate(s2):
                insertions = previous_row[j + 1] + 1
                deletions = current_row[j] + 1
                substitutions = previous_row[j] + (c1 != c2)
                current_row.append(min(insertions, deletions, substitutions))
            previous_row = current_row
        
        return previous_row[-1]
    
    def _phoneme_similarity(self, ph1: str, ph2: str) -> float:
        """
        Calculate similarity between two phonemes.
        Simple character-based similarity for now.
        """
        if ph1 == ph2:
            return 1.0
        
        # Check if phonemes share common characters
        common_chars = set(ph1) & set(ph2)
        total_chars = set(ph1) | set(ph2)
        
        if len(total_chars) == 0:
            return 0.0
        
        return len(common_chars) / len(total_chars)

