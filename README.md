# Cloudflare Integration for Xano

Purge cached content and manage DNS records on Cloudflare from your Xano backend. Automate cache invalidation on content updates and programmatically configure DNS for your domains.

## Functions

| Function | Description |
| --- | --- |
| `cloudflare_purge_cache` | Purges cached content from Cloudflare by URLs (`files`), cache tags (`tags`), hostnames (`hosts`), or URL prefixes (`prefixes`). |
| `cloudflare_create_dns_record` | Creates a DNS record for a Cloudflare zone. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-cloudflare-edge into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-cloudflare-edge.git
   cd integration-cloudflare-edge
   xano workspace push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace list`.

## Configure Credentials

1. Log in to your Cloudflare account at https://dash.cloudflare.com.
2. Go to My Profile > API Tokens.
3. Click Create Token and select the appropriate permissions (Zone:Cache Purge and Zone:DNS Edit).
4. Copy the generated API token.
5. In Xano, set the environment variable CLOUDFLARE_API_TOKEN to your API token.

Environment variables used by this integration:

- `CLOUDFLARE_API_TOKEN`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "cloudflare_purge_cache" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `cloudflare_purge_cache`

Removes cached resources from Cloudflare's edge network for a specific zone. You can target individual URLs (`files`), cache tags (`tags`), hostnames (`hosts`), URL prefixes (`prefixes`), or purge everything. Use this after publishing content updates or deploying changes to ensure visitors immediately see the latest version of your site.

### `cloudflare_create_dns_record`

Adds a new DNS record (A, AAAA, CNAME, TXT, MX, etc.) to a specified Cloudflare zone. Accepts the record type, name, content, TTL, and proxy status. Useful for automating domain provisioning, setting up custom subdomains for tenants, or managing DNS as part of an infrastructure workflow.

## License

MIT — see [LICENSE](./LICENSE).
