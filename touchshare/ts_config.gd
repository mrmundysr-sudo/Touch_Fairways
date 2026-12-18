class_name TSConfig
extends RefCounted
## Touch Share configuration, shared by every Mundy Morning Studios game that embeds the library.
## Ordinary users never see or type a server address. The studio relay address is compiled in (DEFAULT_RELAY_URL);
## only the hidden Developer settings can override it (Settings key "relay_override").

## Dedicated studio relay on Cloudflare Workers Free. Distinct from the original Touch Share file-transfer worker.
## Deployment and rollback: relay/DEPLOY.md. No personal credentials belong in this configuration.
const DEFAULT_RELAY_URL := "https://touch-share-relay.mrmundysr.workers.dev"

static func relay_url() -> String:
	return DEFAULT_RELAY_URL

static func is_configured() -> bool:
	return relay_url() != ""

## "https://host" or "http://127.0.0.1:port" (plain http only for loopback/LAN development). "" when unusable.
static func normalize(text: String) -> String:
	var t := text.strip_edges()
	if t.ends_with("://"): return ""
	t = t.rstrip("/")
	if t == "": return ""
	if not t.contains("://"): t = "https://" + t
	var ok_https := t.begins_with("https://")
	var ok_dev := t.begins_with("http://127.0.0.1") or t.begins_with("http://localhost") or t.begins_with("http://10.") or t.begins_with("http://192.168.")
	if not (ok_https or ok_dev): return ""
	var host := t.substr(t.find("://") + 3)
	if host.contains("/"): host = host.substr(0, host.find("/"))
	if host == "" or " " in host or host.ends_with(":") or not (host.contains(".") or host.begins_with("localhost")): return ""
	return t.substr(0, t.find("://") + 3) + host
