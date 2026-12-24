#!/usr/bin/python3 -I
"""Serves dist/ to another computer on this network: serve.py ADDRESS PORT. Only its three files, nothing else."""
import http.server, os, shutil, sys
D = os.path.dirname(os.path.abspath(__file__)) + '/dist'
class Files(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        n = self.path.split('?')[0].lstrip('/')
        if n not in ('install.sh', 'bedrock-dotfiles.tar.zst', 'wallpapers.tar'): self.send_error(404); return
        if n == 'install.sh':   # (told where it came from, so it gets the rest from there)
            b = open(f'{D}/{n}').read().replace('@BASE@', 'http://%s:%d' % self.server.server_address).encode()
            self.send_response(200); self.send_header('Content-Type', 'text/plain; charset=utf-8'); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b); return
        with open(f'{D}/{n}', 'rb') as f:
            self.send_response(200); self.send_header('Content-Type', 'application/octet-stream'); self.send_header('Content-Length', str(os.fstat(f.fileno()).st_size)); self.end_headers()
            try: shutil.copyfileobj(f, self.wfile, 1 << 20)
            except ConnectionError: pass
http.server.ThreadingHTTPServer((sys.argv[1], int(sys.argv[2])), Files).serve_forever()
