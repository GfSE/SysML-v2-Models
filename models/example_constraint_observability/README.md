# Observable Constraint Admission Gate

A small, reusable SysML v2 textual model of an admission gate for rule-controlled
systems. It is independent of any particular domain or tool: a controller admits,
blocks, or holds an action only when the constraint's violation is observable at
the decision point, the decision is bound to the evaluated snapshot, an
independent verifier signs it, and the dispatched action is read back before the
hold is released. A retry reuses one stable operation key, the effect is recorded
with a receipt, and an ambiguous effect is held or refused until reconciliation
matches.

## Files

- `ObservableConstraintGate.sysml` - the model.

## What is native SysML v2 here

- `part def` / `part` for the gate, its operation identity, observation channel,
  decision event, decision token, verifier, readback, effect record, effect
  receipt, reconciliation, and evidence records.
- `enum def` for the typed decision outcomes (`ADMIT`, `BLOCK`, `HOLD`).
- `constraint def` with reusable parameterized Boolean expressions for channel
  usability, decision-event well-formedness, token/snapshot and operation-key
  binding, verifier independence, pre-dispatch revalidation, hold-on-mismatch,
  stable retry identity, effect-receipt binding, ambiguous-effect holding, and
  reconciliation of an applied effect.
- `requirement def` plus `require ... { ... }` bindings, and a `verification def`
  with `verify`, a typed return value, and a continuity check over the operation
  key, effect digest, receipt, and reconciliation.

## What is not enforced by the language

A SysML constraint expression is a Boolean statement; a false constraint does
not make the model inconsistent and does not by itself stop a runtime action.
The following are modeled as attributes or parts but must be enforced by the
implemented system:

- production of cryptographic signatures and decision tokens;
- computation of `hasEvidence`, freshness, and clock comparisons;
- identity separation between verifier and action owner;
- durable uniqueness and reuse of the operation key across retries;
- production of effect records, effect receipts, and reconciliation evidence;
- deciding whether an effect is applied, not applied, or ambiguous;
- persistence of evidence records, decision events, and effect receipts;
- actual command blocking/holding, post-dispatch readback, and holding while
  reconciliation is incomplete.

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
| Stable retry identity | `OperationIdentity` + `OperationKeyStable` |
| Effect record and receipt | `EffectRecord`, `EffectReceipt`, `EffectReceiptBound` |
| Ambiguous effect | `EffectRecord.ambiguous` + `AmbiguousEffectHeld` |
| Effect reconciliation | `Reconciliation` + `ReconciliationMatchesAppliedEffect` |

## Validation

The initial revision of this model was validated with the parser shipped in this
repository's CI:

```sh
java -jar CI/language-7.6.2-SNAPSHOT-cli.jar \
  -i models/example_constraint_observability/ObservableConstraintGate.sysml -nc
```

Result: exit code `0`. Output contained only the repository's existing
`[WARN] Defining symbol for Boolean/Real was not set.` messages, which also
appear on current models such as `models/SE_Models/HVACSystemRequirements.sysml`.

The operation-identity and reconciliation extension was not locally re-run
because no Java runtime was available in the authoring environment. CI is the
validation gate for this revision.

## Open questions for maintainers

- Is a requirement/verification pair the preferred way to express this pattern,
  or would a pure `constraint def` library fit the collection better?
- Should runtime-enforcement caveats be kept in the model `doc` text, the README,
  or both?
- Is the `GateDecisionKind` enumeration useful, or should outcomes be modeled as
  separate usage types?
- Should the operation key be scoped to one action, one external request, or one
  business transaction?
- Should an ambiguous effect always be held or refused, or may a human reconcile
  it within a bounded window?

## Provenance and disclosure

This contribution was prepared by an AI agent and was submitted only after
explicit user approval. Repository inspection found no explicit AI-contribution
policy; the contribution instructions invite pull requests and specify BSD
3-Clause by default. A human reviewer should verify the model and the disclosure
during review. The pattern was distilled from public research notes on
constraint observability:

- <https://wcgw.world/knowledge-base/sgt-03-via-gate-template/>
- <https://wcgw.world/knowledge-base/opbpsppcdd-constraint-observability/>
- <https://dev.to/ravi07/field-note-same-error-opposite-truth-ej2>

### Background mechanism references

These references describe mechanisms named in the model. They are not evidence
that the field note's incident occurred as reported, and they do not independently
validate this model.

- Idempotency keys and retry-safe requests: the IETF `Idempotency-Key` HTTP
  header draft,
  <https://datatracker.ietf.org/doc/draft-ietf-httpapi-idempotency-key-header/>,
  and Stripe's idempotent requests documentation,
  <https://docs.stripe.com/api/idempotent_requests>.
- Durable uniqueness and atomic effect recording: PostgreSQL unique constraints,
  <https://www.postgresql.org/docs/current/ddl-constraints.html#DDL-CONSTRAINTS-UNIQUE-CONSTRAINTS>,
  and the transactional outbox pattern,
  <https://microservices.io/patterns/data/transactional-outbox.html>.
- Reconciliation toward observed state: Kubernetes controller documentation,
  <https://kubernetes.io/docs/concepts/architecture/controller/>.

The model itself avoids project-specific names and is intended to stand alone.
It is offered under the repository's existing BSD 3-Clause license; no separate
`LICENSE.md` is added.
