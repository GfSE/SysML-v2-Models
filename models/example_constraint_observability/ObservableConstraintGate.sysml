package ObservableConstraintGate {
    private import ScalarValues::*;

    doc /* A reusable admission-gate pattern for rule-controlled systems.
         A written constraint is treated as an effective control only when its
         violation is observable at the decision point, the decision is
         independently verified and bound to the evaluated snapshot, and the
         dispatched action is read back before the hold is released. A retry
         reuses the operation key, the effect is recorded with a receipt, and
         an ambiguous effect is held or refused until reconciliation matches. */

    enum def GateDecisionKind {
        enum ADMIT;
        enum BLOCK;
        enum HOLD;
    }

    part def EvidenceRecord {
        attribute id : String;
        attribute issuer : String;
        attribute signature : String;
        attribute observedAt : Real;
    }

    part def ObservationChannel {
        attribute healthy : Boolean;
        attribute fresh : Boolean;
        attribute now : Real;
        attribute lastObservationAt : Real;
        attribute maxAge : Real;
        attribute hasEvidence : Boolean;
        attribute evidenceRefs : String[0..*];
    }

    part def DecisionEvent {
        attribute eventId : String;
        attribute constraintId : String;
        attribute actionId : String;
        attribute operationKey : String;
        attribute evaluatedSnapshotDigest : String;
        attribute decidedAt : Real;
        attribute revalidatedAt : Real;
        attribute outcome : GateDecisionKind;
        attribute hasEvidence : Boolean;
        attribute evidenceRefs : String[0..*];
    }

    part def DecisionToken {
        attribute eventId : String;
        attribute constraintId : String;
        attribute actionId : String;
        attribute operationKey : String;
        attribute evaluatedSnapshotDigest : String;
        attribute issuedAt : Real;
    }

    part def Verifier {
        attribute id : String;
        attribute signature : String;
    }

    part def Readback {
        attribute receiptId : String;
        attribute expectedActionId : String;
        attribute observedActionId : String;
        attribute matches : Boolean;
        attribute observedAt : Real;
        attribute commandHold : Boolean;
    }

    part def OperationIdentity {
        attribute key : String;
        attribute firstKey : String;
    }

    part def EffectRecord {
        attribute operationKey : String;
        attribute applied : Boolean;
        attribute ambiguous : Boolean;
        attribute effectDigest : String;
        attribute recordedAt : Real;
    }

    part def EffectReceipt {
        attribute operationKey : String;
        attribute effectDigest : String;
        attribute receiptId : String;
        attribute recordedAt : Real;
    }

    part def Reconciliation {
        attribute operationKey : String;
        attribute effectDigest : String;
        attribute matched : Boolean;
        attribute reconciledAt : Real;
    }

    part def AdmissionGate {
        attribute constraintId : String;
        part operation : OperationIdentity;
        part observationChannel : ObservationChannel;
        part decision : DecisionEvent;
        part token : DecisionToken;
        part verifier : Verifier;
        part readback : Readback;
        part effect : EffectRecord;
        part receipt : EffectReceipt;
        part reconciliation : Reconciliation;
        part evidence[*] : EvidenceRecord;
    }

    constraint def ChannelUsable {
        attribute healthy : Boolean;
        attribute fresh : Boolean;
        attribute age : Real;
        attribute maxAge : Real;
        attribute hasEvidence : Boolean;
        healthy && fresh && (age <= maxAge) && hasEvidence
    }

    constraint def DecisionEventWellFormed {
        attribute eventId : String;
        attribute constraintId : String;
        attribute actionId : String;
        attribute hasEvidence : Boolean;
        eventId != "" && constraintId != "" && actionId != "" && hasEvidence
    }

    constraint def TokenBoundToEvaluatedSnapshot {
        attribute tokenEventId : String;
        attribute decisionEventId : String;
        attribute tokenConstraintId : String;
        attribute decisionConstraintId : String;
        attribute tokenActionId : String;
        attribute decisionActionId : String;
        attribute tokenOperationKey : String;
        attribute decisionOperationKey : String;
        attribute tokenSnapshot : String;
        attribute decisionSnapshot : String;
        tokenEventId == decisionEventId &&
        tokenConstraintId == decisionConstraintId &&
        tokenActionId == decisionActionId &&
        tokenOperationKey == decisionOperationKey &&
        tokenSnapshot == decisionSnapshot
    }

    constraint def IndependentVerifier {
        attribute verifierId : String;
        attribute decisionActionId : String;
        attribute signature : String;
        verifierId != decisionActionId && signature != ""
    }

    constraint def RevalidatedBeforeDispatch {
        attribute decidedAt : Real;
        attribute revalidatedAt : Real;
        attribute observedAt : Real;
        revalidatedAt >= decidedAt && observedAt >= revalidatedAt
    }

    constraint def HoldOnReadbackMismatch {
        attribute matches : Boolean;
        attribute commandHold : Boolean;
        matches || commandHold
    }

    constraint def OperationKeyStable {
        attribute operationKey : String;
        attribute firstOperationKey : String;
        operationKey != "" && (firstOperationKey == "" || firstOperationKey == operationKey)
    }

    constraint def EffectReceiptBound {
        attribute operationKey : String;
        attribute receiptOperationKey : String;
        attribute effectDigest : String;
        attribute receiptEffectDigest : String;
        operationKey == receiptOperationKey && effectDigest == receiptEffectDigest
    }

    constraint def AmbiguousEffectHeld {
        attribute ambiguous : Boolean;
        attribute commandHold : Boolean;
        ambiguous == false || commandHold
    }

    constraint def ReconciliationMatchesAppliedEffect {
        attribute applied : Boolean;
        attribute effectDigest : String;
        attribute reconciliationDigest : String;
        attribute reconciliationMatches : Boolean;
        applied == false || (reconciliationMatches && effectDigest == reconciliationDigest)
    }

    requirement def ObservableConstraintAdmissionRequirement {
        doc /* The gate shall record a well-formed decision event with a stable
             operation key, use a usable observation channel, bind its token to
             the evaluated snapshot and operation key, use an independent
             verifier, revalidate before dispatch, bind the effect receipt to the
             operation and effect digest, hold commands when post-dispatch
             readback does not match or the effect is ambiguous, and reconcile an
             applied effect before treating it as complete. */

        attribute channelHealthy : Boolean;
        attribute channelFresh : Boolean;
        attribute channelAge : Real;
        attribute channelMaxAge : Real;
        attribute channelHasEvidence : Boolean;
        attribute eventId : String;
        attribute constraintId : String;
        attribute actionId : String;
        attribute operationKey : String;
        attribute firstOperationKey : String;
        attribute decisionHasEvidence : Boolean;
        attribute tokenEventId : String;
        attribute decisionEventId : String;
        attribute tokenConstraintId : String;
        attribute decisionConstraintId : String;
        attribute tokenActionId : String;
        attribute decisionActionId : String;
        attribute tokenOperationKey : String;
        attribute decisionOperationKey : String;
        attribute tokenSnapshot : String;
        attribute decisionSnapshot : String;
        attribute verifierId : String;
        attribute verifierComparedActionId : String;
        attribute verifierSignature : String;
        attribute decidedAt : Real;
        attribute revalidatedAt : Real;
        attribute observedAt : Real;
        attribute readbackMatches : Boolean;
        attribute commandHold : Boolean;
        attribute receiptOperationKey : String;
        attribute effectDigest : String;
        attribute receiptEffectDigest : String;
        attribute effectApplied : Boolean;
        attribute effectAmbiguous : Boolean;
        attribute reconciliationDigest : String;
        attribute reconciliationMatches : Boolean;

        require ChannelUsable {
            healthy = channelHealthy;
            fresh = channelFresh;
            age = channelAge;
            maxAge = channelMaxAge;
            hasEvidence = channelHasEvidence;
        }
        require DecisionEventWellFormed {
            eventId = eventId;
            constraintId = constraintId;
            actionId = actionId;
            hasEvidence = decisionHasEvidence;
        }
        require TokenBoundToEvaluatedSnapshot {
            tokenEventId = tokenEventId;
            decisionEventId = decisionEventId;
            tokenConstraintId = tokenConstraintId;
            decisionConstraintId = decisionConstraintId;
            tokenActionId = tokenActionId;
            decisionActionId = decisionActionId;
            tokenOperationKey = tokenOperationKey;
            decisionOperationKey = decisionOperationKey;
            tokenSnapshot = tokenSnapshot;
            decisionSnapshot = decisionSnapshot;
        }
        require IndependentVerifier {
            verifierId = verifierId;
            decisionActionId = verifierComparedActionId;
            signature = verifierSignature;
        }
        require RevalidatedBeforeDispatch {
            decidedAt = decidedAt;
            revalidatedAt = revalidatedAt;
            observedAt = observedAt;
        }
        require HoldOnReadbackMismatch {
            matches = readbackMatches;
            commandHold = commandHold;
        }
        require OperationKeyStable {
            operationKey = operationKey;
            firstOperationKey = firstOperationKey;
        }
        require EffectReceiptBound {
            operationKey = operationKey;
            receiptOperationKey = receiptOperationKey;
            effectDigest = effectDigest;
            receiptEffectDigest = receiptEffectDigest;
        }
        require AmbiguousEffectHeld {
            ambiguous = effectAmbiguous;
            commandHold = commandHold;
        }
        require ReconciliationMatchesAppliedEffect {
            applied = effectApplied;
            effectDigest = effectDigest;
            reconciliationDigest = reconciliationDigest;
            reconciliationMatches = reconciliationMatches;
        }
    }

    part gateUnderTest : AdmissionGate;

    requirement observableConstraintAdmissionRequirement : ObservableConstraintAdmissionRequirement {
        channelHealthy = gateUnderTest.observationChannel.healthy;
        channelFresh = gateUnderTest.observationChannel.fresh;
        channelAge = gateUnderTest.observationChannel.now - gateUnderTest.observationChannel.lastObservationAt;
        channelMaxAge = gateUnderTest.observationChannel.maxAge;
        channelHasEvidence = gateUnderTest.observationChannel.hasEvidence;
        eventId = gateUnderTest.decision.eventId;
        constraintId = gateUnderTest.decision.constraintId;
        actionId = gateUnderTest.decision.actionId;
        operationKey = gateUnderTest.operation.key;
        firstOperationKey = gateUnderTest.operation.firstKey;
        decisionHasEvidence = gateUnderTest.decision.hasEvidence;
        tokenEventId = gateUnderTest.token.eventId;
        decisionEventId = gateUnderTest.decision.eventId;
        tokenConstraintId = gateUnderTest.token.constraintId;
        decisionConstraintId = gateUnderTest.decision.constraintId;
        tokenActionId = gateUnderTest.token.actionId;
        decisionActionId = gateUnderTest.decision.actionId;
        tokenOperationKey = gateUnderTest.token.operationKey;
        decisionOperationKey = gateUnderTest.decision.operationKey;
        tokenSnapshot = gateUnderTest.token.evaluatedSnapshotDigest;
        decisionSnapshot = gateUnderTest.decision.evaluatedSnapshotDigest;
        verifierId = gateUnderTest.verifier.id;
        verifierComparedActionId = gateUnderTest.decision.actionId;
        verifierSignature = gateUnderTest.verifier.signature;
        decidedAt = gateUnderTest.decision.decidedAt;
        revalidatedAt = gateUnderTest.decision.revalidatedAt;
        observedAt = gateUnderTest.readback.observedAt;
        readbackMatches = gateUnderTest.readback.matches;
        commandHold = gateUnderTest.readback.commandHold;
        receiptOperationKey = gateUnderTest.receipt.operationKey;
        effectDigest = gateUnderTest.effect.effectDigest;
        receiptEffectDigest = gateUnderTest.receipt.effectDigest;
        effectApplied = gateUnderTest.effect.applied;
        effectAmbiguous = gateUnderTest.effect.ambiguous;
        reconciliationDigest = gateUnderTest.reconciliation.effectDigest;
        reconciliationMatches = gateUnderTest.reconciliation.matched;
    }

    verification def GateReadbackVerification {
        subject testGate : AdmissionGate;
        objective gateObservability {
            verify observableConstraintAdmissionRequirement;
        }
        action evaluateReadback {
            in matches : Boolean = testGate.readback.matches;
            in hasEvidence : Boolean = testGate.decision.hasEvidence;
            in operationKey : String = testGate.operation.key;
            in receiptOperationKey : String = testGate.receipt.operationKey;
            in effectDigest : String = testGate.effect.effectDigest;
            in receiptEffectDigest : String = testGate.receipt.effectDigest;
            in reconciliationDigest : String = testGate.reconciliation.effectDigest;
            in reconciliationMatches : Boolean = testGate.reconciliation.matched;
            in effectApplied : Boolean = testGate.effect.applied;
            in effectAmbiguous : Boolean = testGate.effect.ambiguous;
            in commandHold : Boolean = testGate.readback.commandHold;
            out admitted : Boolean = matches && hasEvidence && operationKey != "" && operationKey == receiptOperationKey && effectDigest == receiptEffectDigest && effectDigest == reconciliationDigest && (effectApplied == false || reconciliationMatches) && (effectAmbiguous == false || commandHold);
        }
        return :>> admitted : Boolean = evaluateReadback.admitted;
    }

    verification gateReadbackVerification : GateReadbackVerification {
        subject testGate :> gateUnderTest;
    }
}
