from typing import List, Tuple

class PhonemeAligner:
    """
    Phoneme alignment utility for matching expected and recognized phonemes.
    """
    
    def __init__(self):
        # Phoneme similarity matrix (simplified)
        self.similarity_map = {
            ('AE', 'EH'): 0.7,
            ('IH', 'IY'): 0.8,
            ('AA', 'AO'): 0.7,
            ('UH', 'UW'): 0.7,
            ('S', 'Z'): 0.6,
            ('F', 'V'): 0.6,
            ('P', 'B'): 0.6,
            ('T', 'D'): 0.6,
            ('K', 'G'): 0.6,
        }
    
    def get_phonemes(self, word: str) -> List[str]:
        """
        Convert word to phoneme list.
        Simplified phoneme mapping for demo.
        In production, use espeak-ng or CMU Pronouncing Dictionary.
        
        Args:
            word: Input word
            
        Returns:
            List of phonemes
        """
        # Simple phoneme mapping
        phoneme_map = {
            'a': 'AE', 'e': 'EH', 'i': 'IH', 'o': 'AA', 'u': 'UH',
            'b': 'B', 'c': 'K', 'd': 'D', 'f': 'F', 'g': 'G',
            'h': 'HH', 'j': 'JH', 'k': 'K', 'l': 'L', 'm': 'M',
            'n': 'N', 'p': 'P', 'q': 'K', 'r': 'R', 's': 'S',
            't': 'T', 'v': 'V', 'w': 'W', 'x': 'KS', 'y': 'Y', 'z': 'Z',
        }
        
        phonemes = []
        for char in word.lower():
            if char.isalpha() and char in phoneme_map:
                phonemes.append(phoneme_map[char])
        
        return phonemes if phonemes else ['UNK']
    
    def align(
        self,
        expected_phonemes: List[str],
        recognized_phonemes: List[str],
    ) -> List[Tuple[str, str]]:
        """
        Align expected and recognized phonemes using dynamic programming.
        
        Args:
            expected_phonemes: List of expected phonemes
            recognized_phonemes: List of recognized phonemes
            
        Returns:
            List of (expected, recognized) phoneme pairs
        """
        if not expected_phonemes:
            return [(ph, ph) for ph in recognized_phonemes]
        
        if not recognized_phonemes:
            return [(ph, '') for ph in expected_phonemes]
        
        # Use dynamic programming for alignment
        n = len(expected_phonemes)
        m = len(recognized_phonemes)
        
        # DP table: dp[i][j] = best alignment score for expected[:i] and recognized[:j]
        dp = [[0.0] * (m + 1) for _ in range(n + 1)]
        path = [[None] * (m + 1) for _ in range(n + 1)]
        
        # Initialize
        for i in range(1, n + 1):
            dp[i][0] = dp[i - 1][0] - 1.0
            path[i][0] = (i - 1, 0)
        for j in range(1, m + 1):
            dp[0][j] = dp[0][j - 1] - 1.0
            path[0][j] = (0, j - 1)
        
        # Fill DP table
        for i in range(1, n + 1):
            for j in range(1, m + 1):
                exp_ph = expected_phonemes[i - 1]
                rec_ph = recognized_phonemes[j - 1]
                
                # Match score
                match_score = 1.0 if exp_ph == rec_ph else self._similarity(exp_ph, rec_ph)
                
                # Three options: match, insert, delete
                match = dp[i - 1][j - 1] + match_score
                insert = dp[i][j - 1] - 0.5
                delete = dp[i - 1][j] - 0.5
                
                if match >= insert and match >= delete:
                    dp[i][j] = match
                    path[i][j] = (i - 1, j - 1)
                elif insert >= delete:
                    dp[i][j] = insert
                    path[i][j] = (i, j - 1)
                else:
                    dp[i][j] = delete
                    path[i][j] = (i - 1, j)
        
        # Backtrack to get alignment
        alignment = []
        i, j = n, m
        while i > 0 or j > 0:
            if path[i][j] is None:
                break
            
            prev_i, prev_j = path[i][j]
            
            if prev_i < i and prev_j < j:
                # Match
                alignment.append((
                    expected_phonemes[i - 1],
                    recognized_phonemes[j - 1],
                ))
            elif prev_i < i:
                # Delete (expected phoneme not recognized)
                alignment.append((expected_phonemes[i - 1], ''))
            else:
                # Insert (extra recognized phoneme)
                alignment.append(('', recognized_phonemes[j - 1]))
            
            i, j = prev_i, prev_j
        
        alignment.reverse()
        return alignment
    
    def _similarity(self, ph1: str, ph2: str) -> float:
        """Calculate similarity between two phonemes."""
        if ph1 == ph2:
            return 1.0
        
        # Check similarity map
        key1 = (ph1, ph2)
        key2 = (ph2, ph1)
        
        if key1 in self.similarity_map:
            return self.similarity_map[key1]
        if key2 in self.similarity_map:
            return self.similarity_map[key2]
        
        # Character-based similarity
        common = set(ph1) & set(ph2)
        total = set(ph1) | set(ph2)
        
        if len(total) == 0:
            return 0.0
        
        return len(common) / len(total)

