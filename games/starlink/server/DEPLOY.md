# Deploying the STARLINK online server (Cloudflare Workers, free plan)

Status (2026-12-18): **deployed** — https://starlink-online.starlink-9f3k.workers.dev (workers.dev subdomain
`starlink-9f3k`). Against the live server: `node test/ladder_test.mjs` 25/25, `tests/online_test.sh` PASS (rtt 46 ms,
reconnect after a drop). Tests send `X-Starlink-Ladder: test` (Godot: `STARLINK_LADDER=test`) and use a separate
ladder; the real one is `season1` (`global` held only early test data and is no longer used).
Note: a token that verifies only at `/accounts/<id>/tokens/verify` (account-owned) works fine; `/user/tokens/verify`
then says "Invalid API Token". A brand-new workers.dev subdomain needs ~1 min before TLS works.
Redeploy after server changes: the same `npx wrangler deploy` (step below), then both tests.

## What the owner does once (phone is enough)
1. Free account at dash.cloudflare.com/sign-up (no card).
2. My Profile → API Tokens → Create Token → template **Edit Cloudflare Workers** → Continue → Create Token.
3. In the Claude cloud environment **starlink-online** → Edit → Network secrets: host `api.cloudflare.com`,
   type Bearer (header `Authorization: Bearer <token>`), paste the token. Start a new session on that environment.

## What the next session does (the proxy injects the token; never print it)
```bash
cd games/starlink/server && npm install
export CLOUDFLARE_API_TOKEN=dummy WRANGLER_SEND_METRICS=false   # dummy: the proxy replaces it
ACC=$(curl -s https://api.cloudflare.com/client/v4/accounts | python3 -c "import sys,json;print(json.load(sys.stdin)['result'][0]['id'])")
export CLOUDFLARE_ACCOUNT_ID=$ACC
# workers.dev subdomain: keep the existing one, or create "starlink-9f3k" if the account has none
curl -s https://api.cloudflare.com/client/v4/accounts/$ACC/workers/subdomain
curl -s -X PUT https://api.cloudflare.com/client/v4/accounts/$ACC/workers/subdomain -H 'content-type: application/json' -d '{"subdomain":"starlink-9f3k"}'
npx wrangler deploy
```
Then:
- put the printed URL (e.g. `https://starlink-online.starlink-9f3k.workers.dev`) into `scripts/net/server_config.gd` (`URL`);
- if the subdomain differs, add that exact host to the environment's allowed hosts (update_environment);
- `SERVER=<url> node test/ladder_test.mjs` and `SERVER=<url> tests/online_test.sh` against the real server;
- bump the version, export the APK, send it.

## Free-plan limits (enough for friends)
100k requests/day; WebSocket messages count 1/20 of a request; DO duration 13k GB-s/day. A 1-minute online
duel ≈ 3.6k relayed packets ≈ 180 request-equivalents → several hundred matches a day.
