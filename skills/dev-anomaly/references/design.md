# Problem solving, architecture, and planning

## Root cause method
* Ask "why" until you reach something you can change that explains all observed symptoms.
* A fix is real only if removing the cause removes the symptom and nothing else is needed to hide it.
* If the cause is outside scope (third party, infra), apply the smallest safe mitigation and report the real cause.

## Choosing a solution
* Generate options, including "do nothing" and "use what already exists".
* Score each on correctness, simplicity, blast radius, reversibility, effort, fit with existing architecture, short and long term cost.
* Prefer reversible over irreversible, boring over clever, local over global, data over opinion.
* Stop designing when the next refinement does not change the decision.

## Architecture rules
* One clear responsibility per module. If you cannot name it in one sentence, split or rename.
* Dependencies point inward or downward, no cycles. Extract shared code only after a second real use.
* Communicate through explicit interfaces (types, schemas, contracts), validate at boundaries, trust internals.
* Put state in one owner. Avoid hidden globals and implicit coupling.
* Plan for scalability (stateless where possible, indexes, pagination, async for slow work), security (authn, authz, least privilege, input validation), maintainability (readable, testable, observable).
* Overengineering signals: abstraction with one implementation, config for things that never change, generic frameworks for one use case, microservices for a small team. Remove or defer.
* Underengineering signals: copy pasted logic in 3+ places, no validation at boundaries, no migration path for data changes.

## Planning
* Slice vertically: each step ends in something runnable and verifiable.
* Order: unknowns and risks first, then foundations, then features, then polish.
* For each step note files, change, verification, rollback.
* Parallelize independent work if tooling allows. Keep a running checklist and update it.
* Prioritize by impact over effort. Cut scope before cutting quality.
