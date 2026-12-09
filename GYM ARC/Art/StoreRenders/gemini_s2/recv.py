import http.server, urllib.parse, os
class H(http.server.BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header('Access-Control-Allow-Origin','*'); self.send_header('Access-Control-Allow-Methods','POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers','*'); self.send_header('Access-Control-Allow-Private-Network','true')
    def do_OPTIONS(self): self.send_response(204); self._cors(); self.end_headers()
    def do_POST(self):
        q=urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query); name=os.path.basename(q.get('name',['x'])[0])
        data=self.rfile.read(int(self.headers['Content-Length']))
        open('g_'+name+'.jpg','wb').write(data); print('saved',name,len(data),flush=True)
        self.send_response(200); self._cors(); self.end_headers(); self.wfile.write(b'ok')
http.server.HTTPServer(('127.0.0.1',8766),H).serve_forever()
