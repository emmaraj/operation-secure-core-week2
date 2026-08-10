#### Prompt used
Write a bash script that uses curl to probe the following Medusa API endpoints: `/health`, `/store/products`, `/store/carts`, `/store/customers`, `/store/orders`, `/admin/products`. For each endpoint, record the HTTP status code. Output the results in a summary table.

#### AI response summary
Claude generated a bash script (`api_porbe.sh`) that loops through the six endpoints, uses `curl -w` to capture each HTTP status code, and classifies the result (e.g. `OK`, `AUTH_REQUIRED`, `NOT_FOUND`, `SERVER_ERR`) into a summary table. It included usage instructions, optional environment variables for auth headers (`MEDUSA_PUBLISHABLE_KEY`, `MEDUSA_ADMIN_TOKEN`) and timeout, and a CI-friendly exit code (0/1) based on the results.

#### What was wrong / how I fixed it
The script ran correctly, but the `/store/*` endpoints returned `401 Unauthorized` — expected, since Medusa's store API requires a publishable key. Support for this was already built into the script via the `MEDUSA_PUBLISHABLE_KEY` environment variable; I just hadn't supplied a value yet. I generated a publishable key from my Medusa store and set it as the script's default so it didn't need to be exported manually on every run.