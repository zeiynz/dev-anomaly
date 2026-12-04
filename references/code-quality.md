# Code quality

## Write
* Names reveal intent. Functions do one thing. Prefer early returns over deep nesting.
* Match surrounding code style, libraries, and patterns even if you would choose differently.
* Duplication: tolerate twice, abstract on the third, and only if the shape is truly the same.
* Abstraction must remove real complexity today. No hooks for imagined futures.
* Comments explain why, not what. Delete commented out code.
* Explicit types and contracts at boundaries. Avoid `any`, untyped dicts, magic numbers and strings.
* Errors: handle where you can act, propagate otherwise, never swallow silently. Messages say what failed and with what input, without leaking secrets.
* Default edge cases to check: empty, null, zero, one, many, huge, duplicate, unicode, timezone, concurrency, partial failure, retries, idempotency, permission denied, network down.
* Resources: close handles, bound loops and queues, set timeouts.

## Change discipline
* Smallest diff that fully solves the problem. No drive by renames, reformatting, or upgrades.
* If cleanup is needed to make the change safe, do it as a separate, clearly labeled step.
* Keep public APIs backward compatible unless the task says otherwise. If breaking, document and migrate.
* Update tests, docs, types, and config that the change affects.

## Done check
* Reads clearly to someone new. Passes lint and format. No debug leftovers (prints, ownerless TODOs, temp files).
* Easy to extend in the direction the product is actually heading, without having built that direction.
