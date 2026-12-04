# Security and performance

## Security (design in, not bolt on)
* Input: validate and sanitize at every boundary. Parameterized queries only. Encode output for its context (HTML, shell, URL, SQL).
* Authn and authz: check on the server for every request, deny by default, least privilege, verify object ownership (IDOR).
* Secrets: env or secret manager, never in code, logs, URLs, or client bundles. Rotate if leaked.
* Data: encrypt in transit, protect at rest where required, minimize collected data, mask PII in logs.
* Dependencies: pin versions, avoid abandoned packages, run the ecosystem audit (`npm audit`, `pip-audit`, `cargo audit`, `govulncheck`).
* Web: CSRF protection, CORS allowlist, secure cookies (HttpOnly, Secure, SameSite), rate limits, security headers, safe file uploads.
* Errors: no stack traces or internals to clients.
* Check OWASP Top 10 relevance for the change. Treat any finding on auth, injection, or data exposure as blocking.

## Performance
* Measure first (profiler, timings, query plans, load test). Do not optimize on a hunch.
* Find the dominant bottleneck, fix it, re-measure. Stop when the target is met.
* Usual suspects: N+1 queries, missing indexes, unbounded queries and payloads, sync work in request path, repeated computation, large bundles, chatty network calls, memory leaks, lock contention.
* Tools: caching with explicit invalidation, pagination, batching, async or queues, connection pooling, lazy loading, streaming.
* No premature optimization. Clarity wins unless a measured need exists. Document non obvious optimizations with the measurement that justified them.
* Keep responsiveness: budgets for latency, memory, startup, and bundle size where the project defines them.
