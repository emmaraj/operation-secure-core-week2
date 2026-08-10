# Medusa API Health-Check Script

A bash script that uses `curl` to probe core Medusa commerce API endpoints and reports the results in a summary table. Built for local sanity checks and CI pipelines.

## What it does

Hits six endpoints on a running Medusa backend and reports, per endpoint:

- HTTP status code, classified into a plain-English result (`OK`, `AUTH_REQUIRED`, `NOT_FOUND`, `SERVER_ERR`, `CONN_ERR`, etc.)
- Total request time and TCP connect time
- Response `Content-Type`
- Number of redirects followed (`0` by default — see Notes)

**Endpoints probed:** `/health`, `/store/products`, `/store/carts`, `/store/customers`, `/store/orders`, `/admin/products`

## Usage

```bash
chmod +x probe_medusa_api.sh
./probe_medusa_api.sh [base_url]        # defaults to http://localhost:9000
```

## Environment variables

| Variable | Purpose |
|---|---|
| `MEDUSA_PUBLISHABLE_KEY` | Sent as `x-publishable-api-key` on `/store/*` requests (required by Medusa v2) |
| `MEDUSA_ADMIN_TOKEN` | Sent as `Authorization: Bearer <token>` on `/admin/*` requests |
| `TIMEOUT` | Per-request timeout in seconds (default: `10`) |

## Sample output

```
ENDPOINT             STATUS   RESULT         TIME(s)   CONNECT(s)  CONTENT-TYPE                    REDIRECTS
-------------------- -------- -------------- --------  ----------  ------------------------------ ---------
/health              200      OK             0.000956  0.000292    application/json                0
/store/products      200      OK             0.005156  0.004582    application/json; charset=utf-8 0
/store/carts         301      REDIRECT       0.001195  0.000504    text/plain                       0
/store/customers     401      AUTH_REQUIRED  0.001252  0.000900    application/json                0
/store/orders        404      NOT_FOUND      0.000662  0.000323    -                                0
/admin/products      500      SERVER_ERR     0.000438  0.000201    application/json                0
```

Exits `0` if every endpoint is reachable and non-5xx, `1` otherwise — suitable for a CI health-check step.

## Notes / known limitations

- **Redirects aren't followed.** `curl` doesn't chase redirects unless `-L` is passed, so `REDIRECTS` will always read `0` and a 3xx is reported as-is. Add `-L` to the script's curl call if you want redirect chains followed and counted.
- **Hardcoded test key.** The script currently ships with a fallback `MEDUSA_PUBLISHABLE_KEY` for local testing. Medusa publishable keys are meant to be public-facing (unlike admin tokens), but it's still worth moving this to a local, gitignored `.env` rather than committing it if the script goes into a shared repo.

## Files

- `api_probe.sh` — the health-check script