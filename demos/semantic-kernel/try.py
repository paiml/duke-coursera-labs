"""Run app.py against a stand-in on this machine. It plays the model; no model runs here."""

import asyncio
import json
import os
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

from app import main


def reply(message, finish):
    return {
        "id": "chat_1",
        "object": "chat.completion",
        "created": 0,
        "model": "gpt-6-luna",
        "choices": [{"index": 0, "message": message, "finish_reason": finish}],
    }


class StandIn(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        roles = [m["role"] for m in body["messages"]]
        tools = [t["function"]["name"] for t in body.get("tools", [])]
        print("  POST", self.path, "messages:", roles)
        if roles[-1] == "tool":
            count = body["messages"][-1]["content"]
            text = f"Stand-in: {count} lamps."
            out = reply({"role": "assistant", "content": text}, "stop")
        elif "How many" in body["messages"][-1]["content"].__str__():
            print("  tools offered:", tools, "reasoning_effort:", body.get("reasoning_effort"))
            call = {"name": tools[0], "arguments": '{"item": "lamp"}'}
            call = {"id": "call_1", "type": "function", "function": call}
            out = reply({"role": "assistant", "content": None, "tool_calls": [call]}, "tool_calls")
        else:
            text = "Stand-in: no model wrote a slogan."
            out = reply({"role": "assistant", "content": text}, "stop")
        data = json.dumps(out).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


server = HTTPServer(("127.0.0.1", 0), StandIn)
threading.Thread(target=server.serve_forever, daemon=True).start()
os.environ["AZURE_OPENAI_ENDPOINT"] = f"http://127.0.0.1:{server.server_port}"
os.environ["AZURE_OPENAI_API_KEY"] = "not-a-key"
os.environ["AZURE_OPENAI_DEPLOYMENT"] = "gpt-6-luna"
asyncio.run(main())
server.shutdown()
