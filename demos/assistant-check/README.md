# Compare two coding assistants on one task

Give each assistant the text in `task.txt` in an empty folder, save its answer as a module, and run the same
test: `ANSWER=their_module pytest -q`. `one_call.py` shows the mistake the test is made to catch,
`all_pages.py` an answer that passes. `sh demo.sh` runs both (Docker, no account).
