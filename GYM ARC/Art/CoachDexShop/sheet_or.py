"""Coach Dex shop sheets via OpenRouter (Gemini image). Owner key from env; max 2 calls per run."""
import base64, json, os, sys, urllib.request
URL = "https://openrouter.ai/api/v1/chat/completions"
def data_url(p):
    return "data:image/png;base64," + base64.b64encode(open(p, "rb").read()).decode()
def run(name, prompt, refs, model="google/gemini-2.5-flash-image"):
    content = [{"type": "text", "text": prompt}] + [{"type": "image_url", "image_url": {"url": data_url(r)}} for r in refs]
    body = {"model": model, "modalities": ["image", "text"], "messages": [{"role": "user", "content": content}]}
    req = urllib.request.Request(URL, data=json.dumps(body).encode(), method="POST", headers={
        "Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"], "Content-Type": "application/json", "X-Title": "GYM ARC shop sheet"})
    res = json.loads(urllib.request.urlopen(req, timeout=300).read())
    msg = res["choices"][0]["message"]
    n = 0
    for img in msg.get("images") or []:
        open(f"{name}.png", "wb").write(base64.b64decode(img["image_url"]["url"].split(",", 1)[1])); n += 1
    open(f"{name}.txt", "w", encoding="utf-8").write(prompt + "\n\n---\n" + str(msg.get("content")) + "\nusage: " + json.dumps(res.get("usage")))
    print(name, "images:", n, "usage:", res.get("usage"))
if __name__ == "__main__":
    job = json.load(open(sys.argv[1], encoding="utf-8"))
    run(job["name"], job["prompt"], job.get("refs", []), job.get("model", "google/gemini-2.5-flash-image"))
