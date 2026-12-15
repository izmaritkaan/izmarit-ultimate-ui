"""Download UI reference screenshots from interfaceingame.com into a local study library.

Run:  python -I tools/fetch_refs.py --out refs --pair simulation:store --pair rpg:inventory --per 2
Pair: <genre>:<element>  (either side may be empty), or key=value,key=value e.g. platforms=mobile,elements=store
Rules (see ref/learning-protocol.md): host allow-list, generic User-Agent, stop on any bot check,
size caps, magic-byte check, ~1 s between requests. Files are the studios' art: local study only.
"""
import argparse, os, re, sys, time, urllib.error, urllib.parse, urllib.request

HOST = "interfaceingame.com"
UA = "Mozilla/5.0 (reference-study)"
BOT = re.compile(r"Just a moment|cf-chl|Bir dakika|Attention Required|captcha", re.I)
MAGIC = (b"\x89PNG", b"\xff\xd8\xff", b"RIFF")


class Blocked(Exception):
    pass


class SameSiteRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        parsed = urllib.parse.urlparse(newurl)
        if parsed.scheme != "https" or parsed.hostname not in (HOST, "www." + HOST):
            raise Blocked("external redirect")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def get(url, binary=False, head=False, limit=8_000_000):
    if urllib.parse.urlparse(url).hostname not in (HOST, "www." + HOST):
        raise ValueError("host not allowed: " + url)
    req = urllib.request.Request(url, headers={"User-Agent": UA}, method="HEAD" if head else "GET")
    try:
        r = urllib.request.build_opener(SameSiteRedirect()).open(req, timeout=30)
    except urllib.error.HTTPError as e:
        if e.code in (403, 429, 503):
            raise Blocked("%s on %s" % (e.code, url))  # never retry around a block
        raise
    with r:
        if head:
            return int(r.headers.get("Content-Length") or 0)
        data = r.read(limit + 1)
    if len(data) > limit:
        raise ValueError("response exceeds download budget")
    if not binary:
        data = data.decode("utf8", "ignore")
        if BOT.search(data[:6000]):
            raise Blocked("bot check on " + url)
    return data


def query(pair):
    if "=" in pair:
        return dict(p.split("=", 1) for p in pair.split(","))
    g, _, e = pair.partition(":")
    return {k: v for k, v in (("genres", g), ("elements", e)) if v}


def listing(pair, sort):
    q = query(pair)
    if sort:
        q["sortby"] = "most_popular"
    html = re.sub(r"\s+", " ", get("https://%s/screenshots/?%s" % (HOST, urllib.parse.urlencode(q))))
    return re.findall(r'item__title-link" href="(https://%s/screenshots/[^"]+/)"' % re.escape(HOST), html)


def media(detail_url):
    html = get(detail_url)
    urls = list(dict.fromkeys(re.findall(r'https://%s/wp-content/uploads/[^"\'\s)]+?\.(?:png|jpe?g|webp|mp4)' % re.escape(HOST), html)))
    slug = detail_url.rstrip("/").rsplit("/", 1)[1]
    mine = [u for u in urls if slug in u]
    big = [u for u in mine if "-1920x1080." in u]
    plain = [u for u in mine if not re.search(r"-\d+x\d+\.\w+$", u) and not u.endswith(".mp4")]
    return (big or plain)[:1], [u for u in urls if u.endswith(".mp4")][:1]


def save(url, folder, max_mb, budget):
    size = get(url, head=True)
    if size > max_mb * 1e6 or size > budget:
        return None, "skip size %.1f MB" % (size / 1e6)
    try:
        data = get(url, binary=True, limit=int(min(max_mb * 1e6, budget)))
    except ValueError as error:
        return None, str(error)
    ok = data[4:8] == b"ftyp" if url.endswith(".mp4") else data.startswith(MAGIC)
    if not ok:
        return None, "skip magic-byte mismatch"
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, url.rsplit("/", 1)[1])
    with open(path, "wb") as f:
        f.write(data)
    return path, len(data)


def main():
    a = argparse.ArgumentParser()
    a.add_argument("--out", required=True, help="media dir, never the scripts dir")
    a.add_argument("--pair", action="append", required=True)
    a.add_argument("--per", type=int, default=2)
    a.add_argument("--max-file-mb", type=float, default=4.0)
    a.add_argument("--max-total-mb", type=float, default=60.0)
    a.add_argument("--videos", action="store_true", help="also take an mp4 if the page lists one")
    a.add_argument("--no-sort", action="store_true", help="skip the most_popular sort")
    a.add_argument("--delay", type=float, default=1.0)
    a = a.parse_args()
    if min(a.per, a.max_file_mb, a.max_total_mb) <= 0 or a.delay < 0:
        raise SystemExit("expected positive limits and nonnegative delay")
    total, rows, seen = 0, [], set()
    src = os.path.join(a.out, "SOURCES.md")
    if os.path.exists(src):
        seen = set(re.findall(r"\| (https://\S+?/) \|", open(src, encoding="utf8").read()))
    try:
        for pair in a.pair:
            if total >= a.max_total_mb * 1e6:
                break
            took = 0
            time.sleep(a.delay)
            for d in listing(pair, not a.no_sort):
                if took >= a.per or total >= a.max_total_mb * 1e6:
                    break
                if d in seen:
                    continue
                time.sleep(a.delay)
                imgs, vids = media(d)
                folder = os.path.join(a.out, re.sub(r"[^a-z0-9\-]", "-", pair.lower()))
                before = len(rows)
                for u in imgs + (vids if a.videos else []):
                    if total >= a.max_total_mb * 1e6:
                        break
                    time.sleep(a.delay)
                    path, info = save(u, folder, a.max_file_mb, a.max_total_mb * 1e6 - total)
                    if path:
                        total += info
                        rows.append("| %s | %s | %s | %.2f MB |" % (d, pair, os.path.relpath(path, a.out).replace("\\", "/"), info / 1e6))
                        print("OK  ", path, "%.2f MB" % (info / 1e6))
                        seen.add(d)
                    else:
                        print("SKIP", u, info)
                if len(rows) > before:
                    took += 1
    except (Blocked, OSError, ValueError) as e:
        print("STOPPED:", e, file=sys.stderr)
        return 1
    finally:
        if rows:
            new = not os.path.exists(src)
            with open(src, "a", encoding="utf8") as f:
                if new:
                    f.write("# Reference sources\n\nArt (c) the game studios and interfaceingame.com contributors. Local study only: "
                            "never re-host, never upload to Roblox, never copy art, logos or text into a build.\n\n"
                            "| page | filter | file | size |\n|---|---|---|---|\n")
                f.write("\n".join(rows) + "\n")
        print("total %.1f MB, %d files" % (total / 1e6, len(rows)))


if __name__ == "__main__":
    sys.exit(main())
