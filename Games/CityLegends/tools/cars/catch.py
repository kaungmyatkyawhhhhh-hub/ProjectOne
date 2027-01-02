"""catch.py: one file out of Studio. python tools/cars/catch.py <out file> [port]; in Studio's Edit:
game:GetService("HttpService"):PostAsync("http://127.0.0.1:8761/x", text)   (waits at most 90 s for one post, this PC only)"""
import sys, http.server
out, port = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 8761
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        d = self.rfile.read(int(self.headers['Content-Length'])); open(out, 'wb').write(d); self.send_response(200); self.end_headers(); self.wfile.write(b'ok'); print(len(d), 'bytes', out)
    def log_message(self, *a): pass
s = http.server.HTTPServer(('127.0.0.1', port), H); s.timeout = 90; s.handle_request()
