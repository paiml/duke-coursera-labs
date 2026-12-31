"""Stands in for API Gateway on your machine: a request becomes an event, the answer goes back."""

from http.server import BaseHTTPRequestHandler, HTTPServer

from lambda_function import lambda_handler


class Gateway(BaseHTTPRequestHandler):
    def do_GET(self):
        request = {"http": {"method": "GET", "path": self.path}}
        event = {"version": "2.0", "rawPath": self.path, "requestContext": request}
        answer = lambda_handler(event, None)
        self.send_response(answer["statusCode"])
        for name, value in answer["headers"].items():
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(answer["body"].encode())

    def log_message(self, *args):
        pass


HTTPServer(("127.0.0.1", 8000), Gateway).serve_forever()
