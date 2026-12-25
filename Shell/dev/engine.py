"""A pretend search engine: whatever the shell asks of the internet, this answers. Nothing leaves the PC."""
import json
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlsplit

from PySide6.QtCore import QUrl
from PySide6.QtNetwork import QNetworkAccessManager, QNetworkProxy, QNetworkRequest
from PySide6.QtQml import QQmlNetworkAccessManagerFactory

asked: list[str] = []            # every address that was asked for
mood = {"answer": "normal"}      # or "slow", "broken", "refused"


class Answers(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        words = next((v[0] for k, v in parse_qs(urlsplit(self.path).query).items() if k in ("q", "query")), "")
        if mood["answer"] == "slow":
            time.sleep(0.6)
        self.send_response(429 if mood["answer"] == "refused" else 200)
        self.end_headers()
        text = "<html>are you a robot" if mood["answer"] == "broken" else json.dumps([words, [words, *(f"{words} {more}" for more in ("store", "near me", "café & bar", "how to", "2026", "reviews", "app"))]], ensure_ascii=False)
        self.wfile.write(text.encode())

    def log_message(self, *args) -> None:
        pass


class Manager(QNetworkAccessManager):
    def createRequest(self, operation, request, data):
        address = request.url()
        if address.scheme() in ("http", "https"):
            asked.append(address.toString(QUrl.ComponentFormattingOption.FullyEncoded))
            request = QNetworkRequest(QUrl(f"http://127.0.0.1:{server.server_port}/?" + address.query(QUrl.ComponentFormattingOption.FullyEncoded)))
        return super().createRequest(operation, request, data)


class Factory(QQmlNetworkAccessManagerFactory):
    def create(self, parent):
        manager = Manager(parent)
        manager.setProxy(QNetworkProxy(QNetworkProxy.ProxyType.NoProxy))
        kept.append(manager)
        return manager


kept: list = []                  # Python would clean them up while Qt still uses them
server = ThreadingHTTPServer(("127.0.0.1", 0), Answers)
threading.Thread(target=server.serve_forever, daemon=True).start()
factory = Factory()
