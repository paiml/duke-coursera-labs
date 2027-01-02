"""A tiny web service: it says hello and which version is running."""
import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

VERSION = os.environ.get("VERSION", "1")


class Hello(BaseHTTPRequestHandler):
    """One answer for every path; /health is left out of the log."""

    def do_GET(self):  # pylint: disable=invalid-name
        """Answer a GET request with a small JSON text."""
        body = json.dumps({"message": "hello from a container", "version": VERSION}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body + b"")
        if self.path != "/health":
            print(f"request: {self.command} {self.path}", flush=True)

    def log_message(self, *args):
        """The line printed above is the whole log."""


if __name__ == "__main__":
    print(f"listening on port 8080, version {VERSION}", flush=True)
    ThreadingHTTPServer(("0.0.0.0", 8080), Hello).serve_forever()
