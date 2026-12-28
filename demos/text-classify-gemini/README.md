# Text classification with Gemini: fixed labels and a measured result

`classify.py` asks Gemini for one of three labels and accepts nothing else. `evaluate.py` measures a
classifier on `messages.csv`; without a key it measures a simple keyword rule, the score to beat.

    sh demo.sh
    GEMINI_API_KEY=... .venv/bin/python evaluate.py --gemini    # not run by the tests
