"""Ask the running app for one summary, the way another program would."""
import sys

from gradio_client import Client

TEXT = """A container holds a program together with the libraries it needs. The same image runs on
a laptop, on a test server and in production, so a fault can be found before users see it. A registry
stores the images that a team has built, and every image has a tag that names its version. A deployment
pulls the newest image, starts it next to the old containers and moves the traffic over step by step."""

client = Client(sys.argv[1], verbose=False)
print(client.predict(" ".join(TEXT.split()), api_name="/summarize").strip())
