# Architecture

```mermaid
flowchart TD
    V[Website visitor] --> UI[Gutenberg AI Connect Chat]
    UI <--> SDK[AI Connect SDK / browser integration]
    SDK <--> O[OpenRouter model and OAuth]
    SDK <--> MCP[WordPress MCP REST endpoint]
    MCP --> S[search_posts]
    MCP --> G[get_post]
    S --> WP[WordPress published posts and pages]
    G --> WP
    WP --> DB[(MariaDB)]
```

This is a conceptual integration diagram, not a measured network trace. The original SDK handles the chat and provider interaction; this project configures and validates the integration.

## MCP contract observed

Endpoint: `POST https://tensorpass.local/wp-json/aiconnect/v1/mcp`

- JSON-RPC 2.0; Content-Type application/json; Accept application/json, text/event-stream.
- tools/list returned search_posts and get_post.
- search_posts accepts query (required) and limit (1–10; default 5).
- get_post accepts id (required) and optional start offset.
- Results returned text content containing serialized JSON; search results included IDs, titles, URLs, dates and excerpts.
- Published page 18 returned full content. Draft 24 and private 26 returned isError true with no restricted content.

## Trust boundaries

The browser chat and WordPress authentication are distinct from the OpenRouter account. The direct MCP requests used no authorization or cookies. Public content is intended to be available to those requests. Draft/private fixtures were not returned through the tested chat and direct get_post paths. The tests do not establish protection for every post type, every tool, password-protected pages, or all deployment configurations. Use fictional data only; do not publish secrets.
