"""Run chat.py against a stand-in on this machine, to see what it sends. No model runs here."""

import json
import os
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

from chat import ask

ANSWER = "Stand-in reply: no model ran."


class StandIn(BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = json.loads(self.rfile.read(length))
        print("POST", self.path)
        print(json.dumps(body, indent=2, sort_keys=True))
        message = {
            "type": "message",
            "id": "msg_1",
            "role": "assistant",
            "status": "completed",
            "content": [{"type": "output_text", "text": ANSWER, "annotations": []}],
        }
        reply = json.dumps(
            {"id": "resp_1", "object": "response", "status": "completed", "output": [message]}
        ).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(reply)))
        self.end_headers()
        self.wfile.write(reply)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    server = HTTPServer(("127.0.0.1", 0), StandIn)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    try:
        os.environ["AZURE_OPENAI_ENDPOINT"] = f"http://127.0.0.1:{server.server_port}"
        os.environ["AZURE_OPENAI_API_KEY"] = "not-a-key"
        os.environ["AZURE_OPENAI_DEPLOYMENT"] = "gpt-6-luna"
        print("answer:", ask("What is a model deployment?"))
    finally:
        server.shutdown()
        server.server_close()
