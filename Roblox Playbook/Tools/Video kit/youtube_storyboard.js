// Watch many YouTube videos cheaply: nothing is played or downloaded to disk, memory stays low.
// Run on any youtube.com page (built-in browser, javascript tool). Pictures are YouTube's own preview
// frames (one per 2-10 s, 320x180 at best), so small text and fast action are missed: say so in the report.
//   await __ys.find("roblox NAME gameplay")          -> [[id, title, views, length, age, channel], ...]
//   await __ys.load("VIDEOID")                       -> title, views, date, seconds, likes text, description, sheet count
//   await __ys.show(fromSecond, "wide" | "sharp")    -> draws frames over the page; take a screenshot, then call again with the returned `next`
//        wide = 160x90 frames, many minutes per picture; sharp = 320x180 frames
//   __ys.hide()
window.__ys = (() => {
	let v = null;
	const text = async (url) => (await fetch(url, { credentials: "omit" })).text();
	const cut = (html, key) => {
		const i = html.indexOf(key);
		if (i < 0) return null;
		let j = html.indexOf("{", i), depth = 0, str = false;
		for (let k = j; k < html.length; k++) {
			const c = html[k];
			if (str) { if (c === "\\") k++; else if (c === '"') str = false; }
			else if (c === '"') str = true;
			else if (c === "{") depth++;
			else if (c === "}" && --depth === 0) return JSON.parse(html.slice(j, k + 1));
		}
		return null;
	};
	const find = async (q, recent = "EgQIBRAB") => {
		const data = cut(await text(`/results?search_query=${encodeURIComponent(q)}${recent ? "&sp=" + recent : ""}`), "var ytInitialData = ");
		const out = [];
		const walk = (o) => {
			if (!o || typeof o !== "object") return;
			const r = o.videoRenderer;
			if (r) out.push([r.videoId, r.title?.runs?.[0]?.text, r.viewCountText?.simpleText, r.lengthText?.simpleText, r.publishedTimeText?.simpleText, r.ownerText?.runs?.[0]?.text]);
			for (const k in o) walk(o[k]);
		};
		walk(data);
		return out.slice(0, 10);
	};
	const load = async (id) => {
		const p = cut(await text("/watch?v=" + id), "ytInitialPlayerResponse = ");
		const d = p.videoDetails, m = p.microformat?.playerMicroformatRenderer;
		const spec = p.storyboards?.playerStoryboardSpecRenderer?.spec;
		v = { id, secs: +d.lengthSeconds, levels: [] };
		if (spec) {
			const [base, ...ls] = spec.split("|");
			v.levels = ls.map((l, n) => {
				const [w, h, count, cols, rows, ms, name, sig] = l.split("#");
				return { w: +w, h: +h, count: +count, cols: +cols, rows: +rows, step: +ms / 1000 || +d.lengthSeconds / +count, url: (i) => base.replace("$L", n).replace("$N", name).replace("$M", i) + "&sigh=" + sig };
			});
		}
		return { title: d.title, by: d.author, views: d.viewCount, date: m?.publishDate, secs: v.secs, desc: (d.shortDescription || "").slice(0, 300), frames: v.levels.at(-1)?.count || 0, every: v.levels.at(-1)?.step };
	};
	const show = async (from = 0, size = "wide") => {
		hide();
		const L = v.levels.filter((l) => l.w <= (size === "wide" ? 160 : 320)).at(-1);
		const box = document.createElement("div");
		box.id = "__ysbox";
		box.style.cssText = "position:fixed;inset:0;z-index:99999;background:#111;overflow:hidden";
		const W = innerWidth, H = innerHeight, cols = Math.max(1, Math.floor(W / L.w)), rows = Math.max(1, Math.floor(H / L.h));
		const first = Math.floor(from / L.step), n = Math.min(cols * rows, L.count - first), per = L.cols * L.rows, waits = [];
		const seen = {};
		for (let i = 0; i < n; i++) {
			const f = first + i, sheet = Math.floor(f / per), k = f % per, c = document.createElement("div");
			c.style.cssText = `position:absolute;left:${(i % cols) * L.w}px;top:${Math.floor(i / cols) * L.h}px;width:${L.w}px;height:${L.h}px;background:url("${L.url(sheet)}") -${(k % L.cols) * L.w}px -${Math.floor(k / L.cols) * L.h}px;font:bold 11px Arial;color:#ff0;text-shadow:0 0 3px #000`;
			const t = Math.round(f * L.step);
			c.textContent = `${Math.floor(t / 60)}:${String(t % 60).padStart(2, "0")}`;
			box.appendChild(c);
			if (!seen[sheet]) { seen[sheet] = 1; waits.push(new Promise((ok) => { const im = new Image(); im.onload = () => ok(1); im.onerror = () => ok(0); im.src = L.url(sheet); })); }
		}
		document.body.appendChild(box);
		const okd = await Promise.race([Promise.all(waits), new Promise((r) => setTimeout(() => r(["slow"]), 9000))]);
		const next = Math.round((first + n) * L.step);
		return { shown: n, to: next, next: first + n < L.count ? next : null, sheets: okd };
	};
	const hide = () => document.getElementById("__ysbox")?.remove();
	return { find, load, show, hide };
})();
"ready";
