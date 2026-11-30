# Observable Constraint Admission Gate

A small, reusable SysML v2 textual model of an admission gate for rule-controlled
systems. It is independent of any particular domain or tool: a controller admits,
blocks, or holds an action only when the constraint's violation is observable at
the decision point, the decision is bound to the evaluated snapshot, an
independent verifier signs it, and the dispatched action is read back before the
hold is released.

## Files

- `ObservableConstraintGate.sysml` - the model.

## What is native SysML v2 here

- `part def` / `part` for the gate, its observation channel, decision event,
  decision token, verifier, readback, and evidence records.
- `enum def` for the typed decision outcomes (`ADMIT`, `BLOCK`, `HOLD`).
- `constraint def` with reusable parameterized Boolean expressions for channel
  usability, decision-event well-formedness, token/snapshot binding, verifier
  independence, pre-dispatch revalidation, and hold-on-mismatch.
- `requirement def` plus `require ... { ... }` bindings, and a `verification def`
  with `verify` and a typed return value.

## What is not enforced by the language

A SysML constraint expression is a Boolean statement; a false constraint does
not make the model inconsistent and does not by itself stop a runtime action.
The following are modeled as attributes or parts but must be enforced by the
implemented system:

- production of cryptographic signatures and decision tokens;
- computation of `hasEvidence`, freshness, and clock comparisons;
- identity separation between verifier and action owner;
- persistence of evidence records and decision events;
- actual command blocking/holding and post-dispatch readback.

The model therefore states the required relationships and exposes the exact
interfaces to implement; it does not claim that SysML execution enforces them.

## Concept mapping

| Gate concept | SysML v2 construct |
| --- | --- |
| Violation event | `DecisionEvent` attributes and `evidenceRefs` |
| Identifiable observation channel | `ObservationChannel` + `ChannelUsable` |
| Action after observation | `Readback`, `commandHold`, `HoldOnReadbackMismatch` |
| Snapshot-bound verdict | `DecisionToken` + `TokenBoundToEvaluatedSnapshot` |
| Independent signed verifier | `Verifier` + `IndependentVerifier` |
| Revalidation before dispatch | `RevalidatedBeforeDispatch` |

## Validation

Validated with the parser shipped in this repository's CI:

```sh
java -jar CI/language-7.6.2-SNAPSHOT-cli.jar \
  -i models/example_constraint_observability/ObservableConstraintGate.sysml -nc
```

Result: exit code `0`. Output contained only the repository's existing
`[WARN] Defining symbol for Boolean/Real was not set.` messages, which also
appear on current models such as `models/SE_Models/HVACSystemRequirements.sysml`.

## Open questions for maintainers

- Is a requirement/verification pair the preferred way to express this pattern,
  or would a pure `constraint def` library fit the collection better?
- Should runtime-enforcement caveats be kept in the model `doc` text, the README,
  or both?
- Is the `GateDecisionKind` enumeration useful, or should outcomes be modeled as
  separate usage types?

## Provenance and disclosure

This contribution was prepared by an AI agent and was submitted only after
explicit user approval. Repository inspection found no explicit AI-contribution
policy; the contribution instructions invite pull requests and specify BSD
3-Clause by default. A human reviewer should verify the model and the disclosure
during review. The pattern was distilled from public research notes on
constraint observability:

- <https://wcgw.world/knowledge-base/sgt-03-via-gate-template/>
- <https://wcgw.world/knowledge-base/opbpsppcdd-constraint-observability/>

The model itself avoids project-specific names and is intended to stand alone.
It is offered under the repository's existing BSD 3-Clause license; no separate
`LICENSE.md` is added.
