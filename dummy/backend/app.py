from fastapi import FastAPI, File, UploadFile, Form, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
import os
import tempfile
from pathlib import Path

from whisper_model import WhisperModel
from liess import LIESSScorer
from tts_vits import VITSTTS
from utils.audio import AudioProcessor
from utils.alignment import PhonemeAligner

app = FastAPI(title="Speech Practice API")

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify your Flutter app's origin
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize models
whisper_model = WhisperModel()
liess_scorer = LIESSScorer()
tts_engine = VITSTTS()
audio_processor = AudioProcessor()
aligner = PhonemeAligner()

# Create static directory for audio files
static_dir = Path("static/audio")
static_dir.mkdir(parents=True, exist_ok=True)
app.mount("/static", StaticFiles(directory="static"), name="static")


@app.get("/")
async def root():
    return {"message": "Speech Practice API is running"}


@app.get("/tts/{word}")
async def get_tts(word: str, speed: float = 1.0, voice: str = "happy"):
    """
    Generate TTS audio for a word.
    
    Args:
        word: Word to synthesize
        speed: Speech speed (0.5-2.0)
        voice: Voice type (happy, neutral, slow_learner)
    """
    try:
        # Adjust pitch based on voice type
        pitch_map = {
            "happy": 1.2,
            "neutral": 1.0,
            "slow_learner": 1.1,
        }
        pitch = pitch_map.get(voice, 1.0)
        
        # Generate TTS audio
        audio_filename = f"word_{word}_{os.urandom(4).hex()}.wav"
        audio_path = static_dir / audio_filename
        
        tts_engine.synthesize(
            word,
            output_path=str(audio_path),
            speed=speed,
            pitch=pitch,
        )
        
        return FileResponse(
            path=str(audio_path),
            media_type="audio/wav",
            filename=audio_filename,
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating TTS: {str(e)}")


@app.post("/process_audio")
async def process_audio(
    audio: UploadFile = File(...),
    expected_word: str = Form(...),
):
    """
    Process audio recording and return analysis results.
    """
    try:
        # Save uploaded audio to temporary file
        with tempfile.NamedTemporaryFile(delete=False, suffix=".wav") as tmp_file:
            content = await audio.read()
            tmp_file.write(content)
            tmp_audio_path = tmp_file.name

        # Convert to WAV if needed
        wav_path = audio_processor.convert_to_wav(tmp_audio_path)

        # Step 1: Whisper STT
        recognized_text, phonemes = whisper_model.transcribe(wav_path)

        # Step 2: Phoneme alignment
        expected_phonemes = aligner.get_phonemes(expected_word)
        aligned_phonemes = aligner.align(expected_phonemes, phonemes)

        # Step 3: LIESS scoring
        score_result = liess_scorer.score(
            wav_path,
            expected_word,
            recognized_text,
            aligned_phonemes,
        )

        # Step 4: Generate feedback text
        feedback_text = generate_feedback(
            score_result["accuracy"],
            recognized_text,
            expected_word,
            score_result["phoneme_scores"],
        )

        # Step 5: Generate TTS feedback audio
        tts_audio_path = tts_engine.synthesize(
            feedback_text,
            output_path=str(static_dir / f"feedback_{os.urandom(8).hex()}.wav"),
        )

        # Clean up temporary files
        os.unlink(tmp_audio_path)
        if wav_path != tmp_audio_path:
            os.unlink(wav_path)

        # Return results
        return {
            "recognized_text": recognized_text,
            "accuracy": score_result["accuracy"],
            "phoneme_scores": score_result["phoneme_scores"],
            "errors": score_result["errors"],
            "feedback_text": feedback_text,
            "tts_audio_url": f"/static/audio/{Path(tts_audio_path).name}",
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error processing audio: {str(e)}")


def generate_feedback(
    accuracy: float,
    recognized_text: str,
    expected_word: str,
    phoneme_scores: dict,
) -> str:
    """Generate human-readable feedback text."""
    if accuracy >= 90:
        return f"Excellent! You said '{recognized_text}' correctly. Great pronunciation!"
    elif accuracy >= 80:
        return f"Good job! You said '{recognized_text}'. Try to match '{expected_word}' more closely."
    elif accuracy >= 60:
        return f"You said '{recognized_text}', but the target word is '{expected_word}'. Keep practicing!"
    else:
        weak_phonemes = [
            ph for ph, score in phoneme_scores.items() if score < 60
        ]
        if weak_phonemes:
            return f"Try again! Focus on these sounds: {', '.join(weak_phonemes[:3])}."
        return f"Keep practicing! The word is '{expected_word}'. You can do it!"


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)

