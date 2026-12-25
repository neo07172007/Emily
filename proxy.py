#!/usr/bin/env python3
"""Token-protected proxy in front of ComfyUI.

ComfyUI itself has no authentication. This proxy listens on 8189 and only
forwards requests that carry the token from .comfy-token, either as an
'X-Comfy-Token' header or a '?token=' query parameter. Make port 8189
public in Codespaces for the Space page; keep 8188 private.
"""
import http.client
import os
import pathlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

TOKEN = os.environ.get("COMFY_TOKEN") or pathlib.Path(
    pathlib.Path(__file__).parent / ".comfy-token").read_text().strip()
UPSTREAM = ("127.0.0.1", 8188)
ALLOWED_PREFIXES = ("/prompt", "/history", "/view", "/system_stats", "/queue")


class Handler(BaseHTTPRequestHandler):
    def _authorized(self):
        if self.headers.get("X-Comfy-Token") == TOKEN:
            return True
        qs = parse_qs(urlparse(self.path).query)
        return qs.get("token", [None])[0] == TOKEN

    def _handle(self, method):
        path = urlparse(self.path).path
        if path == "/health":
            body = b'{"ok": true}'
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        if not self._authorized():
            self.send_error(401, "Missing or wrong token")
            return
        if not path.startswith(ALLOWED_PREFIXES):
            self.send_error(403, "Path not allowed through proxy")
            return
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else None
        conn = http.client.HTTPConnection(*UPSTREAM, timeout=120)
        headers = {k: v for k, v in self.headers.items()
                   if k.lower() not in ("host", "x-comfy-token", "content-length")}
        if body:
            headers["Content-Length"] = str(len(body))
        # Strip the token from the query before forwarding
        clean = self.path.replace(f"token={TOKEN}", "").rstrip("?&")
        conn.request(method, clean, body=body, headers=headers)
        resp = conn.getresponse()
        data = resp.read()
        self.send_response(resp.status)
        for k, v in resp.getheaders():
            if k.lower() not in ("transfer-encoding", "content-length", "connection"):
                self.send_header(k, v)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        self._handle("GET")

    def do_POST(self):
        self._handle("POST")

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, X-Comfy-Token")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.end_headers()

    def log_message(self, fmt, *args):
        print(fmt % args, flush=True)


if __name__ == "__main__":
    print("Proxy on http://0.0.0.0:8189 -> ComfyUI 127.0.0.1:8188", flush=True)
    ThreadingHTTPServer(("0.0.0.0", 8189), Handler).serve_forever()
