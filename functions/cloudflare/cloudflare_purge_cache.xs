function "cloudflare_purge_cache" {
  description = "Purge cache for a Cloudflare zone by URLs, tags, hosts, prefixes, or everything"
  input {
    text zone_id { description = "Cloudflare zone ID" }
    bool purge_everything?=false { description = "Purge all cached content for the zone" }
    json files? { description = "Array of URLs to purge" }
    json tags? { description = "Array of cache tags to purge" }
    json hosts? { description = "Array of hostnames to purge" }
    json prefixes? { description = "Array of URL prefixes to purge" }
  }
  stack {
    var $params { value = {} }

    conditional {
      if ($input.purge_everything == true) {
        var.update $params { value = { purge_everything: true } }
      }
    }
    conditional {
      if ($input.purge_everything != true) {
        var.update $params { value = $params|set_ifnotnull:"files":$input.files }
        var.update $params { value = $params|set_ifnotnull:"tags":$input.tags }
        var.update $params { value = $params|set_ifnotnull:"hosts":$input.hosts }
        var.update $params { value = $params|set_ifnotnull:"prefixes":$input.prefixes }
      }
    }

    api.request {
      url = "https://api.cloudflare.com/client/v4/zones/" ~ $input.zone_id ~ "/purge_cache"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.CLOUDFLARE_API_TOKEN, "Content-Type: application/json"]
      params = $params
      mock = {
        "purges cache successfully": { response: { status: 200, result: { success: true, result: { id: "purge_abc123" } } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Cloudflare API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "purges cache successfully" {
    input = { zone_id: "zone123", purge_everything: true }
    expect.to_be_true ($response.success)
  }
}