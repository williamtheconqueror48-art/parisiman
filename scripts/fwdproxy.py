#!/usr/bin/env python3
"""CONNECT-tunneling forward proxy for headless-Chromium screenshots of
public HTTPS sites through the sandbox egress proxy. Reads upstream
from $https_proxy, injects Proxy-Authorization, relays bytes."""
import base64
import os
import select
import socket
import threading
from urllib.parse import urlparse

UP = urlparse(os.environ.get("https_proxy") or os.environ.get("HTTPS_PROXY") or "")
AUTH = ""
if UP.username:
    cred = f"{UP.username}:{UP.password or ''}".encode()
    AUTH = "Proxy-Authorization: Basic " + base64.b64encode(cred).decode() + "\r\n"


def relay(a, b):
    try:
        while True:
            r, _, _ = select.select([a, b], [], [], 30)
            if not r:
                break
            for s in r:
                data = s.recv(65536)
                if not data:
                    return
                (b if s is a else a).sendall(data)
    except OSError:
        pass
    finally:
        for s in (a, b):
            try:
                s.close()
            except OSError:
                pass


def handle(client):
    try:
        req = b""
        while b"\r\n\r\n" not in req:
            chunk = client.recv(4096)
            if not chunk:
                return
            req += chunk
        first = req.split(b"\r\n")[0].decode("latin1")
        method, target = first.split(" ")[0], first.split(" ")[1]
        upstream = socket.create_connection((UP.hostname, UP.port or 3128), timeout=30)
        if method == "CONNECT":
            upstream.sendall(f"CONNECT {target} HTTP/1.1\r\nHost: {target}\r\n{AUTH}\r\n".encode())
            resp = b""
            while b"\r\n\r\n" not in resp:
                chunk = upstream.recv(4096)
                if not resp and not chunk:
                    return
                resp += chunk
                if b"\r\n\r\n" in resp:
                    break
            if b" 200" not in resp.split(b"\r\n")[0]:
                client.sendall(resp)
                return
            client.sendall(b"HTTP/1.1 200 Connection Established\r\n\r\n")
            rest = resp.split(b"\r\n\r\n", 1)[1]
            if rest:
                client.sendall(rest)
        else:
            head, _, body = req.partition(b"\r\n\r\n")
            upstream.sendall(head + b"\r\n" + AUTH.encode() + b"\r\n" + body)
        relay(client, upstream)
    except OSError:
        try:
            client.close()
        except OSError:
            pass


def main():
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", 8888))
    srv.listen(64)
    print("fwdproxy on 127.0.0.1:8888 ->", UP.hostname, UP.port, flush=True)
    while True:
        c, _ = srv.accept()
        threading.Thread(target=handle, args=(c,), daemon=True).start()


if __name__ == "__main__":
    main()
