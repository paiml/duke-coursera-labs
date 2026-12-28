# A code review with open tools

    sh demo.sh

Ruff and Bandit find two faults in `app.py`: a shell command built from a string, and a file that is never
closed. The demo shows the first fault doing harm, then `fixed.py` passing, its tests with coverage, and how
often the files of a real project changed between two releases. `review.yml` runs the review on each push; it
is not run by `demo.sh`. It needs Docker only.
