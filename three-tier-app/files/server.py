"""Minimal HTTP backend starter asset using only Python standard library."""

from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
import socket


def check_db_tcp(host: str, port: int, timeout: float = 2.0) -> tuple[bool, str]:
    """Attempt a TCP connection to PostgreSQL to verify pod-to-pod reachability."""
    try:
        with socket.create_connection((host, port), timeout=timeout):
            return True, "reachable"
    except OSError as exc:
        return False, str(exc)


class BackendHandler(BaseHTTPRequestHandler):
    """Handles /health probes and /api status requests."""

    def _send_json(self, status_code: int, payload: dict) -> None:
        body = json.dumps(payload, indent=2).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        if self.path == "/health":
            self._send_json(200, {"status": "healthy"})
            return

        if self.path == "/" or self.path.startswith("/api"):
            db_host = os.environ.get("DB_HOST", "localhost")
            db_port = int(os.environ.get("DB_PORT", "5432"))
            db_name = os.environ.get("DB_NAME", "")
            db_user = os.environ.get("DB_USER", "")
            has_password = bool(os.environ.get("DB_PASSWORD"))
            reachable, detail = check_db_tcp(db_host, db_port)

            self._send_json(
                200,
                {
                    "service": "backend",
                    "pod": socket.gethostname(),
                    "path": self.path,
                    "database": {
                        "host": db_host,
                        "port": db_port,
                        "name": db_name,
                        "user": db_user,
                        "passwordConfigured": has_password,
                        "tcpReachable": reachable,
                        "detail": detail,
                    },
                },
            )
            return

        self._send_json(404, {"error": "not found", "path": self.path})

    def log_message(self, format: str, *args) -> None:
        print(f"[backend] {self.address_string()} - {format % args}", flush=True)


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8080"))
    server = ThreadingHTTPServer(("0.0.0.0", port), BackendHandler)
    print(f"Backend listening on 0.0.0.0:{port}", flush=True)
    server.serve_forever()
