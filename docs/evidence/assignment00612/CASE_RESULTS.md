# Assignment 006.12 case results

Failures from the baseline and intermediate build remain recorded. Each final family has two matching fresh Play runs.

Repeated runs and subject aliases are execution evidence. They do not establish additional independent coverage.

## before-accounting

| Case | Result |
| --- | --- |
| A01 successful debit has matching live and stored balances | PASS |
| A02 commit preserves income after its snapshot | PASS |
| A03 income during yielding transform survives staging | PASS |
| A04 failed Flush retains its original income | PASS |
| A05 failed Flush retains concurrent income | PASS |
| A06 repeated clean Flush does not advance revision | PASS |
| A07 queued Flush rechecks clean state under queue ownership | PASS |
| A08 success preserves only income newer than the Flush snapshot | PASS |
| A09 failed final save retains income for explicit Close retry | PASS |
| A10 failed mutation leaves no partial debit or creature | PASS |
| A11 ambiguous committed debit after prior revision reconciles | PASS |
| A12 ambiguous committed Flush after prior revision reconciles | PASS |
| A13 ambiguous absent write retries the same revision | PASS |
| A14 failed Flush followed by mutation retains all earnings | PASS |
| A15 invalid income never changes live or persisted balance | PASS |
| A16 normal legacy hatch receipt and safe integer income remain supported | PASS |

## before-closure

| Case | Result |
| --- | --- |
| C01 acknowledged income reloads without Flush | PASS |
| C02 income acknowledgement follows its storage barrier | PASS |
| C03 uncommitted income response retries once | PASS |
| C04 income response lost after commit reconciles once | PASS |
| C05 unreadable committed income retries idempotently | PASS |
| C06 income during held commit survives reload | PASS |
| C07 yielding Flush applies only its income watermark | PASS |
| C08 failed Flush income survives interruption | PASS |
| C09 debit includes acknowledged income once | PASS |
| C10 changed income replay conflicts | PASS |
| C11 old income sequence is fenced | PASS |
| C12 native journal callback replay preserves metadata | PASS |
| C13 expired income writer cannot grant | PASS |
| C14 proven legacy hatch migrates and replays | PASS |
| C15 repeated migration is idempotent | PASS |
| C16 mixed legacy and current receipts retain both histories | PASS |
| C17 ambiguous legacy receipt rejects Load | PASS |
| C18 legacy fingerprint mismatch never executes transform | PASS |
| C19 interrupted migration reconciles once | PASS |
| C20 failed migration preserves original history | PASS |
| C21 migration survives repeated loading | PASS |
| C22 malformed partial migration changes no receipt | PASS |
| C23 empty shutdown is accepted and completed | PASS |
| C24 pending Load reports accepted with incomplete cleanup | PASS |
| C25 concurrent shutdown reports active cleanup | PASS |
| C26 failed shutdown save reports failure and recovers | PASS |
| C27 shutdown timeout stays incomplete | PASS |
| C28 shutdown during income retains lease until retry | PASS |
| C29 invalid income is rejected without credit | PASS |
| C30 migration retry before commit preserves identity | PASS |
| C31 failed Load cleanup reports failure until retried | PASS |
| C32 reload between income commit and acknowledgement | PASS |
| C33 malformed income ledger rejects Load | PASS |
| C34 native income then Flush retains one grant | PASS |
| C35 AwaitShutdown deadline survives a yielding save | PASS |

## before-contract-persistence

| Case | Result |
| --- | --- |
| Readiness0066 P01 new profile | PASS |
| Readiness0066 P02 existing profile | PASS |
| Readiness0066 P03 successful save and reload | PASS |
| Readiness0066 P04 failed save retains income | PASS |
| Readiness0066 P05 retry after failed save and reload | PASS |
| Readiness0066 P06 player departure saves before reload | PASS |
| Readiness0066 P07 departure failure then successful retry | PASS |
| Readiness0066 P08 shutdown saves loaded profiles | PASS |
| Readiness0066 P09 shutdown rejects later Load | PASS |
| Readiness0066 P10 shutdown fences pending Load | PASS |
| Readiness0066 P11 departure during held transaction | PASS |
| Readiness0066 P12 interrupted committed transaction reloads | PASS |
| Readiness0066 P13 interrupted uncommitted transaction reloads | PASS |
| Readiness0066 P14 duplicate receipt after reload | PASS |
| Readiness0066 P15 receipt after later revision and reload | PASS |
| Readiness0066 P16 receipt fingerprint mismatch | PASS |
| Readiness0066 P17 conflicting revision fences stale write | PASS |
| Readiness0066 P18 concurrent players remain independent | PASS |
| Readiness0066 P19 active session ownership conflict | PASS |
| Readiness0066 P20 stale writer after explicit handoff | PASS |
| Readiness0066 P21 failed Flush with concurrent income | PASS |
| Readiness0066 P22 repeated Flush and income are conserved | PASS |
| Readiness0066 P23 successful 100 coin debit | PASS |
| Readiness0066 P24 acknowledged income survives interruption | PASS |
| Readiness0066 P25 boundary fresh mock has no durability | PASS |

## before-contract-readiness

| Case | Result |
| --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS |
| J04 released DataStore record permits a fresh server generation | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS |
| J06 legacy hatch receipt replays through proposed operation API | PASS |
| J07 isolated 006.6 Mock rejects Update after Release | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS |

## before-controls

| Case | Result |
| --- | --- |
| Candidate P01 new profile | PASS |
| Candidate P02 existing profile | PASS |
| Candidate P03 successful save and reload | PASS |
| Candidate P04 failed save retains income | PASS |
| Candidate P05 retry after failed save and reload | PASS |
| Candidate P06 player departure saves before reload | PASS |
| Candidate P07 departure failure then successful retry | PASS |
| Candidate P08 shutdown saves loaded profiles | PASS |
| Candidate P09 shutdown rejects later Load | PASS |
| Candidate P10 shutdown fences pending Load | FAIL |
| Candidate P11 departure during held transaction | PASS |
| Candidate P12 interrupted committed transaction reloads | PASS |
| Candidate P13 interrupted uncommitted transaction reloads | PASS |
| Candidate P14 duplicate receipt after reload | PASS |
| Candidate P15 receipt after later revision and reload | PASS |
| Candidate P16 receipt fingerprint mismatch | PASS |
| Candidate P17 conflicting revision fences stale write | PASS |
| Candidate P18 concurrent players remain independent | PASS |
| Candidate P19 active session ownership conflict | PASS |
| Candidate P20 stale writer after explicit handoff | PASS |
| Candidate P21 failed Flush with concurrent income | PASS |
| Candidate P22 repeated Flush and income are conserved | PASS |
| Candidate P23 successful 100 coin debit | PASS |
| Candidate P24 acknowledged income survives interruption | FAIL |
| Candidate P25 boundary fresh mock has no durability | PASS |
| Root P01 new profile | PASS |
| Root P02 existing profile | PASS |
| Root P03 successful save and reload | PASS |
| Root P04 failed save retains income | PASS |
| Root P05 retry after failed save and reload | PASS |
| Root P06 player departure saves before reload | PASS |
| Root P07 departure failure then successful retry | PASS |
| Root P08 shutdown saves loaded profiles | PASS |
| Root P09 shutdown rejects later Load | FAIL |
| Root P10 shutdown fences pending Load | FAIL |
| Root P11 departure during held transaction | PASS |
| Root P12 interrupted committed transaction reloads | PASS |
| Root P13 interrupted uncommitted transaction reloads | PASS |
| Root P14 duplicate receipt after reload | FAIL |
| Root P15 receipt after later revision and reload | FAIL |
| Root P16 receipt fingerprint mismatch | FAIL |
| Root P17 conflicting revision fences stale write | PASS |
| Root P18 concurrent players remain independent | PASS |
| Root P19 active session ownership conflict | PASS |
| Root P20 stale writer after explicit handoff | PASS |
| Root P21 failed Flush with concurrent income | PASS |
| Root P22 repeated Flush and income are conserved | PASS |
| Root P23 successful 100 coin debit | PASS |
| Root P24 acknowledged income survives interruption | FAIL |
| Root P25 boundary fresh mock has no durability | PASS |

## before-existing25

| Case | Result |
| --- | --- |
| R01 successful debit persists exactly once | PASS |
| R02 income during yielding commit remains live and flushable | PASS |
| R03 failed Flush retains all income for retry | PASS |
| R04 repeated Flush does not create a duplicate revision | PASS |
| R05 transform exception releases queue for a later mutation | PASS |
| R06 adapter exception releases queue for a later mutation | PASS |
| R07 shutdown fences a pending acquisition | PASS |
| R08 native adapter preserves user IDs and metadata | PASS |
| R09 duplicate Load returns Loading while first acquisition is held | PASS |
| R10 Close during Load reports pending and prevents publication | PASS |
| R11 failed pending-load cleanup survives repeated shutdown | PASS |
| R12 shutdown during a write preserves committed debit and income | PASS |
| R13 failed shutdown save retries without losing earnings | PASS |
| R14 shutdown tracks multiple held acquisitions | PASS |
| R15 shutdown cleans up ambiguous acquisition side effect | PASS |
| R16 callback replay commits one debit and one revision | PASS |
| R17 callback replay observes a revision conflict | PASS |
| R18 native ambiguous update reconciles after a prior revision | PASS |
| R19 native exception before update permits subsequent success | PASS |
| R20 release retry succeeds and released Update is rejected | PASS |
| R21 expired writer is fenced by fresh token generation one | PASS |
| R22 released legacy envelope migrates without gameplay loss | PASS |
| R23 Update and Release retain metadata through response loss | PASS |
| R24 native receipt replay after later write remains idempotent | PASS |
| R25 unproven legacy receipt fingerprint fails closed | PASS |

## before-historical-readiness

| Case | Result |
| --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS |
| J04 released DataStore record permits a fresh server generation | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS |
| J06 legacy hatch receipt replays through proposed operation API | FAIL |
| J07 isolated 006.6 Mock rejects Update after Release | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS |

## before-historical-remediated

| Case | Result |
| --- | --- |
| Readiness0066 P01 new profile | PASS |
| Readiness0066 P02 existing profile | PASS |
| Readiness0066 P03 successful save and reload | PASS |
| Readiness0066 P04 failed save retains income | PASS |
| Readiness0066 P05 retry after failed save and reload | PASS |
| Readiness0066 P06 player departure saves before reload | PASS |
| Readiness0066 P07 departure failure then successful retry | PASS |
| Readiness0066 P08 shutdown saves loaded profiles | PASS |
| Readiness0066 P09 shutdown rejects later Load | PASS |
| Readiness0066 P10 shutdown fences pending Load | FAIL |
| Readiness0066 P11 departure during held transaction | PASS |
| Readiness0066 P12 interrupted committed transaction reloads | PASS |
| Readiness0066 P13 interrupted uncommitted transaction reloads | PASS |
| Readiness0066 P14 duplicate receipt after reload | PASS |
| Readiness0066 P15 receipt after later revision and reload | PASS |
| Readiness0066 P16 receipt fingerprint mismatch | PASS |
| Readiness0066 P17 conflicting revision fences stale write | PASS |
| Readiness0066 P18 concurrent players remain independent | PASS |
| Readiness0066 P19 active session ownership conflict | PASS |
| Readiness0066 P20 stale writer after explicit handoff | PASS |
| Readiness0066 P21 failed Flush with concurrent income | PASS |
| Readiness0066 P22 repeated Flush and income are conserved | PASS |
| Readiness0066 P23 successful 100 coin debit | PASS |
| Readiness0066 P24 acknowledged income survives interruption | PASS |
| Readiness0066 P25 boundary fresh mock has no durability | PASS |

## before-production

| Case | Result |
| --- | --- |
| N01 income ticks stay pending before batch deadline | PASS |
| N02 fifteen seconds acknowledge one fifteen coin batch | PASS |
| N03 delayed tick uses elapsed server time | PASS |
| N04 rate change preserves both elapsed intervals | PASS |
| N05 fractional elapsed amounts carry forward | PASS |
| N06 earnings during a held worker remain separate | PASS |
| N07 lost response with applied cursor acknowledges once | PASS |
| N08 ambiguous pending income reconciles the same batch | PASS |
| N09 backoff prevents work before its deadline | PASS |
| N10 four failed attempts stop automatic retry | PASS |
| N11 circuit resume settles retained income once | PASS |
| N12 exception before grant permits safe later retry | PASS |
| N13 external income cursor change fails closed | PASS |
| N14 six players use at most two dispatched workers | PASS |
| N15 seventh tracked profile is rejected | PASS |
| N16 continuous income cannot starve checkpoint renewal | PASS |
| N17 zero income profiles receive checkpoints | PASS |
| N18 shutdown drains income before closing profile | PASS |
| N19 shutdown retains unresolved batch and does not release profile | PASS |
| N20 failed profile Close stays incomplete until retry | PASS |
| N21 profile retention requires completed cleanup | PASS |
| N22 accrual capacity fails without acknowledging excess | PASS |
| N23 invalid rates and reversed time are rejected | PASS |
| N24 gate enforces reserve and same frame burst cap | PASS |
| N25 gate rejects provider failures | PASS |
| N26 adapter deferral performs no store request | PASS |
| N27 clean checkpoint renews an idle writer lease | PASS |
| N28 income reconciliation cannot create a new grant | PASS |
| N29 historical J06 unproven receipt remains quarantined | PASS |
| N30 historical P10 completion waits for owned lease cleanup | PASS |
| N31 scheduled native batch survives budget deferral | PASS |
| N32 scheduled income during held native shaped journal credit | PASS |
| N33 six native profiles budget gate conserves six minute income | PASS |

## before-recovery-gate

| Case | Result |
| --- | --- |
| ProductionTemplate B01 transform exception permits a subsequent save | PASS |
| ProductionTemplate B02 adapter exception after commit permits exactly one debit | FAIL |
| ProductionTemplate B03 acquisition response exception retains session identity | FAIL |
| ProductionTemplate B04 clean ambiguous transaction resolves before Flush success | FAIL |
| ProductionTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProductionTemplate B06 native adapter supports a second write after a debit | FAIL |
| ProposalTemplate B01 transform exception permits a subsequent save | PASS |
| ProposalTemplate B02 adapter exception after commit permits exactly one debit | PASS |
| ProposalTemplate B03 acquisition response exception retains session identity | PASS |
| ProposalTemplate B04 clean ambiguous transaction resolves before Flush success | PASS |
| ProposalTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProposalTemplate B06 native adapter supports a second write after a debit | PASS |

## before-recovery

| Case | Result |
| --- | --- |
| Harness cancels a stalled yielding worker | PASS |
| Harness release before entry is latched | PASS |
| Harness missing release has a named deadline | PASS |
| Control reproduces production debit refund | FAIL |
| Commit successful 100 coin debit | PASS |
| Commit preserves income during yielding debit | PASS |
| Flush succeeds and repeated clean Flush is a no op | PASS |
| Flush success preserves income after snapshot | PASS |
| Flush definite failure retains its snapshot income | PASS |
| Flush failure preserves income during write and retry succeeds | PASS |
| Commit failure permits subsequent successful debit | PASS |
| Commit ambiguous result reconciles and subsequent write succeeds | PASS |
| Commit ambiguous non write retries once | PASS |
| Flush ambiguous result preserves concurrent income | PASS |
| Flush unresolved Unknown preserves income for subsequent successful write | PASS |
| Commit ambiguous result after prior success reconciles | PASS |
| Flush ambiguous result after prior success reconciles | PASS |
| Queue drains after a normally released adapter barrier | PASS |
| Entry barrier acknowledges readiness independently of release | PASS |
| Reset rejects an active write and preserves queued Flush | PASS |
| Queue recovers after an adapter exception | PASS |
| Acquire exception retries safely | PASS |
| Acquire exhausted exceptions permit a later Load | PASS |
| Acquire exception after lease acquisition reuses the session | PASS |
| Update exception before side effect permits successful retry | PASS |
| Update exception after commit applies exactly once | PASS |
| Reconciliation acquire exception retains outcome and income | PASS |
| Release exception permits idempotent Close retry | PASS |
| Release exception after side effect is safely repeatable | PASS |
| Close retry after failed final Flush retains earnings | PASS |
| Transform exception discards partial changes and releases queue | PASS |
| Rejected mutation leaves no partial receipt or debit | PASS |
| Pending ambiguous transaction replay and repeated reconciliation are idempotent | PASS |
| Receipt replay after later revision does not debit or grant twice | PASS |
| Receipt fingerprint mismatch rejects transaction reuse | PASS |
| Committed receipt cannot be mutated by a later transaction | PASS |
| Concurrent replayed transaction shares one committed receipt | PASS |
| Concurrent Flush calls checkpoint one dirty snapshot once | PASS |
| Failed Flush last retry preserves all income for next mutation | PASS |
| Successive ambiguous revisions conserve concurrent income | PASS |
| Failed transaction has no partial receipt and later retry succeeds | PASS |
| Reset after Close fences stale barrier handles | PASS |
| Repeated unresolved reconciliation eventually applies only one revision | PASS |
| Busy queue waiter leaves owner intact and later work succeeds | PASS |
| Reentrant mutation rejects safely without queue corruption | PASS |
| Income during transaction staging remains pending after commit | PASS |
| Receipt replay survives Close and Load in the mock session | PASS |
| Reconciliation rejects matching gameplay with a foreign Writer | PASS |
| Receipt capacity rejects a new operation while replay remains valid | PASS |
| Exhausted Acquire exceptions after side effects retain lease identity | PASS |

## before-repair

| Case | Result |
| --- | --- |
| D01 pending receipt reconciles and replays exactly once | FAIL |
| D02 same revision payload disagreement stays pending | FAIL |
| D03 prior receipt is immutable | FAIL |
| D04 receipt capacity preserves all prior outcomes | FAIL |
| D05 invalid stored revision rejects Load | FAIL |
| D06 Release exception permits explicit Close retry | FAIL |
| D07 unresolved outcome does not block another player | FAIL |
| D08 fresh service restores receipt and journal without replay | FAIL |

## before-root-review

| Case | Result |
| --- | --- |
| J01 production Mock supports root service debit and Flush | PASS |
| J02 root service accepts DataStoreAdapter committed gameplay record | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | FAIL |
| J04 released DataStore record permits a fresh server generation | FAIL |
| J05 Shutdown prevents an in flight Load from becoming writable | FAIL |
| J06 legacy hatch receipt replays through proposed operation API | FAIL |
| J07 production Mock rejects Update after Release | FAIL |
| J08 DataStoreAdapter preserves existing user IDs and metadata | FAIL |

## development-accounting

| Case | Result |
| --- | --- |
| A01 successful debit has matching live and stored balances | PASS |
| A02 commit preserves income after its snapshot | PASS |
| A03 income during yielding transform survives staging | PASS |
| A04 failed Flush retains its original income | FAIL |
| A05 failed Flush retains concurrent income | FAIL |
| A06 repeated clean Flush does not advance revision | PASS |
| A07 queued Flush rechecks clean state under queue ownership | PASS |
| A08 success preserves only income newer than the Flush snapshot | FAIL |
| A09 failed final save retains income for explicit Close retry | FAIL |
| A10 failed mutation leaves no partial debit or creature | PASS |
| A11 ambiguous committed debit after prior revision reconciles | PASS |
| A12 ambiguous committed Flush after prior revision reconciles | PASS |
| A13 ambiguous absent write retries the same revision | PASS |
| A14 failed Flush followed by mutation retains all earnings | FAIL |
| A15 invalid income never changes live or persisted balance | PASS |
| A16 normal legacy hatch receipt and safe integer income remain supported | PASS |

## development-closure

| Case | Result |
| --- | --- |
| C01 acknowledged income reloads without Flush | PASS |
| C02 income acknowledgement follows its storage barrier | PASS |
| C03 uncommitted income response retries once | PASS |
| C04 income response lost after commit reconciles once | PASS |
| C05 unreadable committed income retries idempotently | PASS |
| C06 income during held commit survives reload | PASS |
| C07 yielding Flush applies only its income watermark | PASS |
| C08 failed Flush income survives interruption | PASS |
| C09 debit includes acknowledged income once | PASS |
| C10 changed income replay conflicts | PASS |
| C11 old income sequence is fenced | PASS |
| C12 native journal callback replay preserves metadata | PASS |
| C13 expired income writer cannot grant | PASS |
| C14 proven legacy hatch migrates and replays | PASS |
| C15 repeated migration is idempotent | PASS |
| C16 mixed legacy and current receipts retain both histories | PASS |
| C17 ambiguous legacy receipt rejects Load | PASS |
| C18 legacy fingerprint mismatch never executes transform | PASS |
| C19 interrupted migration reconciles once | PASS |
| C20 failed migration preserves original history | PASS |
| C21 migration survives repeated loading | PASS |
| C22 malformed partial migration changes no receipt | PASS |
| C23 empty shutdown is accepted and completed | PASS |
| C24 pending Load reports accepted with incomplete cleanup | PASS |
| C25 concurrent shutdown reports active cleanup | PASS |
| C26 failed shutdown save reports failure and recovers | FAIL |
| C27 shutdown timeout stays incomplete | PASS |
| C28 shutdown during income retains lease until retry | PASS |
| C29 invalid income is rejected without credit | PASS |
| C30 migration retry before commit preserves identity | PASS |
| C31 failed Load cleanup reports failure until retried | PASS |
| C32 reload between income commit and acknowledgement | PASS |
| C33 malformed income ledger rejects Load | PASS |
| C34 native income then Flush retains one grant | PASS |
| C35 AwaitShutdown deadline survives a yielding save | PASS |

## development-contract

| Case | Result |
| --- | --- |
| Game P01 new profile | PASS |
| Game P02 existing profile | PASS |
| Game P03 successful save and reload | PASS |
| Game P04 failed save retains income | PASS |
| Game P05 retry after failed save and reload | FAIL |
| Game P06 player departure saves before reload | PASS |
| Game P07 departure failure then successful retry | FAIL |
| Game P08 shutdown saves loaded profiles | PASS |
| Game P09 shutdown rejects later Load | PASS |
| Game P10 shutdown fences pending Load | PASS |
| Game P11 departure during held transaction | PASS |
| Game P12 interrupted committed transaction reloads | PASS |
| Game P13 interrupted uncommitted transaction reloads | PASS |
| Game P14 duplicate receipt after reload | PASS |
| Game P15 receipt after later revision and reload | PASS |
| Game P16 receipt fingerprint mismatch | PASS |
| Game P17 conflicting revision fences stale write | PASS |
| Game P18 concurrent players remain independent | PASS |
| Game P19 active session ownership conflict | PASS |
| Game P20 stale writer after explicit handoff | PASS |
| Game P21 failed Flush with concurrent income | PASS |
| Game P22 repeated Flush and income are conserved | PASS |
| Game P23 successful 100 coin debit | PASS |
| Game P24 acknowledged income survives interruption | PASS |
| Game P25 boundary fresh mock has no durability | PASS |

## development-production

| Case | Result |
| --- | --- |
| N01 income ticks stay pending before batch deadline | PASS |
| N02 fifteen seconds acknowledge one fifteen coin batch | PASS |
| N03 delayed tick uses elapsed server time | PASS |
| N04 rate change preserves both elapsed intervals | PASS |
| N05 fractional elapsed amounts carry forward | PASS |
| N06 earnings during a held worker remain separate | PASS |
| N07 lost response with applied cursor acknowledges once | PASS |
| N08 ambiguous pending income reconciles the same batch | PASS |
| N09 backoff prevents work before its deadline | PASS |
| N10 four failed attempts stop automatic retry | PASS |
| N11 circuit resume settles retained income once | PASS |
| N12 exception before grant permits safe later retry | PASS |
| N13 external income cursor change fails closed | PASS |
| N14 six players use at most two dispatched workers | PASS |
| N15 seventh tracked profile is rejected | PASS |
| N16 continuous income cannot starve checkpoint renewal | PASS |
| N17 zero income profiles receive checkpoints | PASS |
| N18 shutdown drains income before closing profile | PASS |
| N19 shutdown retains unresolved batch and does not release profile | PASS |
| N20 failed profile Close stays incomplete until retry | PASS |
| N21 profile retention requires completed cleanup | PASS |
| N22 accrual capacity fails without acknowledging excess | PASS |
| N23 invalid rates and reversed time are rejected | PASS |
| N24 gate enforces reserve and same frame burst cap | PASS |
| N25 gate rejects provider failures | PASS |
| N26 adapter deferral performs no store request | PASS |
| N27 clean checkpoint renews an idle writer lease | PASS |
| N28 income reconciliation cannot create a new grant | PASS |
| N29 historical J06 unproven receipt remains quarantined | PASS |
| N30 historical P10 completion waits for owned lease cleanup | PASS |
| N31 scheduled native batch survives budget deferral | PASS |
| N32 scheduled income during held native shaped journal credit | PASS |
| N33 six native profiles budget gate conserves six minute income | PASS |

## development-recovery-gate

| Case | Result |
| --- | --- |
| ProductionTemplate B01 transform exception permits a subsequent save | PASS |
| ProductionTemplate B02 adapter exception after commit permits exactly one debit | PASS |
| ProductionTemplate B03 acquisition response exception retains session identity | PASS |
| ProductionTemplate B04 clean ambiguous transaction resolves before Flush success | PASS |
| ProductionTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProductionTemplate B06 native adapter supports a second write after a debit | PASS |
| ProposalTemplate B01 transform exception permits a subsequent save | PASS |
| ProposalTemplate B02 adapter exception after commit permits exactly one debit | PASS |
| ProposalTemplate B03 acquisition response exception retains session identity | PASS |
| ProposalTemplate B04 clean ambiguous transaction resolves before Flush success | PASS |
| ProposalTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProposalTemplate B06 native adapter supports a second write after a debit | PASS |

## development-repair

| Case | Result |
| --- | --- |
| D01 pending receipt reconciles and replays exactly once | PASS |
| D02 same revision payload disagreement stays pending | PASS |
| D03 prior receipt is immutable | PASS |
| D04 receipt capacity preserves all prior outcomes | PASS |
| D05 invalid stored revision rejects Load | PASS |
| D06 Release exception permits explicit Close retry | PASS |
| D07 unresolved outcome does not block another player | PASS |
| D08 fresh service restores receipt and journal without replay | PASS |

## development-review

| Case | Result |
| --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS |
| J04 released DataStore record permits a fresh server generation | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS |
| J06 legacy hatch receipt replays through proposed operation API | PASS |
| J07 isolated 006.6 Mock rejects Update after Release | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS |

## final-accounting-run1

| Case | Result |
| --- | --- |
| A01 successful debit has matching live and stored balances | PASS |
| A02 commit preserves income after its snapshot | PASS |
| A03 income during yielding transform survives staging | PASS |
| A04 failed Flush retains its original income | PASS |
| A05 failed Flush retains concurrent income | PASS |
| A06 repeated clean Flush does not advance revision | PASS |
| A07 queued Flush rechecks clean state under queue ownership | PASS |
| A08 success preserves only income newer than the Flush snapshot | PASS |
| A09 failed final save retains income for explicit Close retry | PASS |
| A10 failed mutation leaves no partial debit or creature | PASS |
| A11 ambiguous committed debit after prior revision reconciles | PASS |
| A12 ambiguous committed Flush after prior revision reconciles | PASS |
| A13 ambiguous absent write retries the same revision | PASS |
| A14 failed Flush followed by mutation retains all earnings | PASS |
| A15 invalid income never changes live or persisted balance | PASS |
| A16 normal legacy hatch receipt and safe integer income remain supported | PASS |

## final-accounting-run2

| Case | Result |
| --- | --- |
| A01 successful debit has matching live and stored balances | PASS |
| A02 commit preserves income after its snapshot | PASS |
| A03 income during yielding transform survives staging | PASS |
| A04 failed Flush retains its original income | PASS |
| A05 failed Flush retains concurrent income | PASS |
| A06 repeated clean Flush does not advance revision | PASS |
| A07 queued Flush rechecks clean state under queue ownership | PASS |
| A08 success preserves only income newer than the Flush snapshot | PASS |
| A09 failed final save retains income for explicit Close retry | PASS |
| A10 failed mutation leaves no partial debit or creature | PASS |
| A11 ambiguous committed debit after prior revision reconciles | PASS |
| A12 ambiguous committed Flush after prior revision reconciles | PASS |
| A13 ambiguous absent write retries the same revision | PASS |
| A14 failed Flush followed by mutation retains all earnings | PASS |
| A15 invalid income never changes live or persisted balance | PASS |
| A16 normal legacy hatch receipt and safe integer income remain supported | PASS |

## final-closure-run1

| Case | Result |
| --- | --- |
| C01 acknowledged income reloads without Flush | PASS |
| C02 income acknowledgement follows its storage barrier | PASS |
| C03 uncommitted income response retries once | PASS |
| C04 income response lost after commit reconciles once | PASS |
| C05 unreadable committed income retries idempotently | PASS |
| C06 income during held commit survives reload | PASS |
| C07 yielding Flush applies only its income watermark | PASS |
| C08 failed Flush income survives interruption | PASS |
| C09 debit includes acknowledged income once | PASS |
| C10 changed income replay conflicts | PASS |
| C11 old income sequence is fenced | PASS |
| C12 native journal callback replay preserves metadata | PASS |
| C13 expired income writer cannot grant | PASS |
| C14 proven legacy hatch migrates and replays | PASS |
| C15 repeated migration is idempotent | PASS |
| C16 mixed legacy and current receipts retain both histories | PASS |
| C17 ambiguous legacy receipt rejects Load | PASS |
| C18 legacy fingerprint mismatch never executes transform | PASS |
| C19 interrupted migration reconciles once | PASS |
| C20 failed migration preserves original history | PASS |
| C21 migration survives repeated loading | PASS |
| C22 malformed partial migration changes no receipt | PASS |
| C23 empty shutdown is accepted and completed | PASS |
| C24 pending Load reports accepted with incomplete cleanup | PASS |
| C25 concurrent shutdown reports active cleanup | PASS |
| C26 failed shutdown save reports failure and recovers | PASS |
| C27 shutdown timeout stays incomplete | PASS |
| C28 shutdown during income retains lease until retry | PASS |
| C29 invalid income is rejected without credit | PASS |
| C30 migration retry before commit preserves identity | PASS |
| C31 failed Load cleanup reports failure until retried | PASS |
| C32 reload between income commit and acknowledgement | PASS |
| C33 malformed income ledger rejects Load | PASS |
| C34 native income then Flush retains one grant | PASS |
| C35 AwaitShutdown deadline survives a yielding save | PASS |

## final-closure-run2

| Case | Result |
| --- | --- |
| C01 acknowledged income reloads without Flush | PASS |
| C02 income acknowledgement follows its storage barrier | PASS |
| C03 uncommitted income response retries once | PASS |
| C04 income response lost after commit reconciles once | PASS |
| C05 unreadable committed income retries idempotently | PASS |
| C06 income during held commit survives reload | PASS |
| C07 yielding Flush applies only its income watermark | PASS |
| C08 failed Flush income survives interruption | PASS |
| C09 debit includes acknowledged income once | PASS |
| C10 changed income replay conflicts | PASS |
| C11 old income sequence is fenced | PASS |
| C12 native journal callback replay preserves metadata | PASS |
| C13 expired income writer cannot grant | PASS |
| C14 proven legacy hatch migrates and replays | PASS |
| C15 repeated migration is idempotent | PASS |
| C16 mixed legacy and current receipts retain both histories | PASS |
| C17 ambiguous legacy receipt rejects Load | PASS |
| C18 legacy fingerprint mismatch never executes transform | PASS |
| C19 interrupted migration reconciles once | PASS |
| C20 failed migration preserves original history | PASS |
| C21 migration survives repeated loading | PASS |
| C22 malformed partial migration changes no receipt | PASS |
| C23 empty shutdown is accepted and completed | PASS |
| C24 pending Load reports accepted with incomplete cleanup | PASS |
| C25 concurrent shutdown reports active cleanup | PASS |
| C26 failed shutdown save reports failure and recovers | PASS |
| C27 shutdown timeout stays incomplete | PASS |
| C28 shutdown during income retains lease until retry | PASS |
| C29 invalid income is rejected without credit | PASS |
| C30 migration retry before commit preserves identity | PASS |
| C31 failed Load cleanup reports failure until retried | PASS |
| C32 reload between income commit and acknowledgement | PASS |
| C33 malformed income ledger rejects Load | PASS |
| C34 native income then Flush retains one grant | PASS |
| C35 AwaitShutdown deadline survives a yielding save | PASS |

## final-contract-persistence-run1

| Case | Result |
| --- | --- |
| Game P01 new profile | PASS |
| Game P02 existing profile | PASS |
| Game P03 successful save and reload | PASS |
| Game P04 failed save retains income | PASS |
| Game P05 retry after failed save and reload | PASS |
| Game P06 player departure saves before reload | PASS |
| Game P07 departure failure then successful retry | PASS |
| Game P08 shutdown saves loaded profiles | PASS |
| Game P09 shutdown rejects later Load | PASS |
| Game P10 shutdown fences pending Load | PASS |
| Game P11 departure during held transaction | PASS |
| Game P12 interrupted committed transaction reloads | PASS |
| Game P13 interrupted uncommitted transaction reloads | PASS |
| Game P14 duplicate receipt after reload | PASS |
| Game P15 receipt after later revision and reload | PASS |
| Game P16 receipt fingerprint mismatch | PASS |
| Game P17 conflicting revision fences stale write | PASS |
| Game P18 concurrent players remain independent | PASS |
| Game P19 active session ownership conflict | PASS |
| Game P20 stale writer after explicit handoff | PASS |
| Game P21 failed Flush with concurrent income | PASS |
| Game P22 repeated Flush and income are conserved | PASS |
| Game P23 successful 100 coin debit | PASS |
| Game P24 acknowledged income survives interruption | PASS |
| Game P25 boundary fresh mock has no durability | PASS |

## final-contract-persistence-run2

| Case | Result |
| --- | --- |
| Game P01 new profile | PASS |
| Game P02 existing profile | PASS |
| Game P03 successful save and reload | PASS |
| Game P04 failed save retains income | PASS |
| Game P05 retry after failed save and reload | PASS |
| Game P06 player departure saves before reload | PASS |
| Game P07 departure failure then successful retry | PASS |
| Game P08 shutdown saves loaded profiles | PASS |
| Game P09 shutdown rejects later Load | PASS |
| Game P10 shutdown fences pending Load | PASS |
| Game P11 departure during held transaction | PASS |
| Game P12 interrupted committed transaction reloads | PASS |
| Game P13 interrupted uncommitted transaction reloads | PASS |
| Game P14 duplicate receipt after reload | PASS |
| Game P15 receipt after later revision and reload | PASS |
| Game P16 receipt fingerprint mismatch | PASS |
| Game P17 conflicting revision fences stale write | PASS |
| Game P18 concurrent players remain independent | PASS |
| Game P19 active session ownership conflict | PASS |
| Game P20 stale writer after explicit handoff | PASS |
| Game P21 failed Flush with concurrent income | PASS |
| Game P22 repeated Flush and income are conserved | PASS |
| Game P23 successful 100 coin debit | PASS |
| Game P24 acknowledged income survives interruption | PASS |
| Game P25 boundary fresh mock has no durability | PASS |

## final-contract-readiness-run1

| Case | Result |
| --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS |
| J04 released DataStore record permits a fresh server generation | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS |
| J06 legacy hatch receipt replays through proposed operation API | PASS |
| J07 isolated 006.6 Mock rejects Update after Release | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS |

## final-contract-readiness-run2

| Case | Result |
| --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS |
| J04 released DataStore record permits a fresh server generation | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS |
| J06 legacy hatch receipt replays through proposed operation API | PASS |
| J07 isolated 006.6 Mock rejects Update after Release | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS |

## final-lifecycle-run1

| Case | Result |
| --- | --- |
| E01 lifecycle shutdown drains whole earned coins | PASS |
| E02 unavailable income keeps shutdown incomplete | PASS |
| E03 shutdown retry reconciles one retained batch | PASS |
| E04 departed profile frees scheduler capacity | PASS |
| E05 failed departure stays retained for retry | PASS |

## final-lifecycle-run2

| Case | Result |
| --- | --- |
| E01 lifecycle shutdown drains whole earned coins | PASS |
| E02 unavailable income keeps shutdown incomplete | PASS |
| E03 shutdown retry reconciles one retained batch | PASS |
| E04 departed profile frees scheduler capacity | PASS |
| E05 failed departure stays retained for retry | PASS |

## final-production-run1

| Case | Result |
| --- | --- |
| N01 income ticks stay pending before batch deadline | PASS |
| N02 fifteen seconds acknowledge one fifteen coin batch | PASS |
| N03 delayed tick uses elapsed server time | PASS |
| N04 rate change preserves both elapsed intervals | PASS |
| N05 fractional elapsed amounts carry forward | PASS |
| N06 earnings during a held worker remain separate | PASS |
| N07 lost response with applied cursor acknowledges once | PASS |
| N08 ambiguous pending income reconciles the same batch | PASS |
| N09 backoff prevents work before its deadline | PASS |
| N10 four failed attempts stop automatic retry | PASS |
| N11 circuit resume settles retained income once | PASS |
| N12 exception before grant permits safe later retry | PASS |
| N13 external income cursor change fails closed | PASS |
| N14 six players use at most two dispatched workers | PASS |
| N15 seventh tracked profile is rejected | PASS |
| N16 continuous income cannot starve checkpoint renewal | PASS |
| N17 zero income profiles receive checkpoints | PASS |
| N18 shutdown drains income before closing profile | PASS |
| N19 shutdown retains unresolved batch and does not release profile | PASS |
| N20 failed profile Close stays incomplete until retry | PASS |
| N21 profile retention requires completed cleanup | PASS |
| N22 accrual capacity fails without acknowledging excess | PASS |
| N23 invalid rates and reversed time are rejected | PASS |
| N24 gate enforces reserve and same frame burst cap | PASS |
| N25 gate rejects provider failures | PASS |
| N26 adapter deferral performs no store request | PASS |
| N27 clean checkpoint renews an idle writer lease | PASS |
| N28 income reconciliation cannot create a new grant | PASS |
| N29 historical J06 unproven receipt remains quarantined | PASS |
| N30 historical P10 completion waits for owned lease cleanup | PASS |
| N31 scheduled native batch survives budget deferral | PASS |
| N32 scheduled income during held native shaped journal credit | PASS |
| N33 six native profiles budget gate conserves six minute income | PASS |

## final-production-run2

| Case | Result |
| --- | --- |
| N01 income ticks stay pending before batch deadline | PASS |
| N02 fifteen seconds acknowledge one fifteen coin batch | PASS |
| N03 delayed tick uses elapsed server time | PASS |
| N04 rate change preserves both elapsed intervals | PASS |
| N05 fractional elapsed amounts carry forward | PASS |
| N06 earnings during a held worker remain separate | PASS |
| N07 lost response with applied cursor acknowledges once | PASS |
| N08 ambiguous pending income reconciles the same batch | PASS |
| N09 backoff prevents work before its deadline | PASS |
| N10 four failed attempts stop automatic retry | PASS |
| N11 circuit resume settles retained income once | PASS |
| N12 exception before grant permits safe later retry | PASS |
| N13 external income cursor change fails closed | PASS |
| N14 six players use at most two dispatched workers | PASS |
| N15 seventh tracked profile is rejected | PASS |
| N16 continuous income cannot starve checkpoint renewal | PASS |
| N17 zero income profiles receive checkpoints | PASS |
| N18 shutdown drains income before closing profile | PASS |
| N19 shutdown retains unresolved batch and does not release profile | PASS |
| N20 failed profile Close stays incomplete until retry | PASS |
| N21 profile retention requires completed cleanup | PASS |
| N22 accrual capacity fails without acknowledging excess | PASS |
| N23 invalid rates and reversed time are rejected | PASS |
| N24 gate enforces reserve and same frame burst cap | PASS |
| N25 gate rejects provider failures | PASS |
| N26 adapter deferral performs no store request | PASS |
| N27 clean checkpoint renews an idle writer lease | PASS |
| N28 income reconciliation cannot create a new grant | PASS |
| N29 historical J06 unproven receipt remains quarantined | PASS |
| N30 historical P10 completion waits for owned lease cleanup | PASS |
| N31 scheduled native batch survives budget deferral | PASS |
| N32 scheduled income during held native shaped journal credit | PASS |
| N33 six native profiles budget gate conserves six minute income | PASS |

## final-recovery-gate-run1

| Case | Result |
| --- | --- |
| ProductionTemplate B01 transform exception permits a subsequent save | PASS |
| ProductionTemplate B02 adapter exception after commit permits exactly one debit | PASS |
| ProductionTemplate B03 acquisition response exception retains session identity | PASS |
| ProductionTemplate B04 clean ambiguous transaction resolves before Flush success | PASS |
| ProductionTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProductionTemplate B06 native adapter supports a second write after a debit | PASS |
| ProposalTemplate B01 transform exception permits a subsequent save | PASS |
| ProposalTemplate B02 adapter exception after commit permits exactly one debit | PASS |
| ProposalTemplate B03 acquisition response exception retains session identity | PASS |
| ProposalTemplate B04 clean ambiguous transaction resolves before Flush success | PASS |
| ProposalTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProposalTemplate B06 native adapter supports a second write after a debit | PASS |

## final-recovery-gate-run2

| Case | Result |
| --- | --- |
| ProductionTemplate B01 transform exception permits a subsequent save | PASS |
| ProductionTemplate B02 adapter exception after commit permits exactly one debit | PASS |
| ProductionTemplate B03 acquisition response exception retains session identity | PASS |
| ProductionTemplate B04 clean ambiguous transaction resolves before Flush success | PASS |
| ProductionTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProductionTemplate B06 native adapter supports a second write after a debit | PASS |
| ProposalTemplate B01 transform exception permits a subsequent save | PASS |
| ProposalTemplate B02 adapter exception after commit permits exactly one debit | PASS |
| ProposalTemplate B03 acquisition response exception retains session identity | PASS |
| ProposalTemplate B04 clean ambiguous transaction resolves before Flush success | PASS |
| ProposalTemplate B05 transform cannot persist an invalid negative balance | PASS |
| ProposalTemplate B06 native adapter supports a second write after a debit | PASS |

## final-recovery-run1

| Case | Result |
| --- | --- |
| Harness cancels a stalled yielding worker | PASS |
| Harness release before entry is latched | PASS |
| Harness missing release has a named deadline | PASS |
| Control reproduces production debit refund | PASS |
| Commit successful 100 coin debit | PASS |
| Commit preserves income during yielding debit | PASS |
| Flush succeeds and repeated clean Flush is a no op | PASS |
| Flush success preserves income after snapshot | PASS |
| Flush definite failure retains its snapshot income | PASS |
| Flush failure preserves income during write and retry succeeds | PASS |
| Commit failure permits subsequent successful debit | PASS |
| Commit ambiguous result reconciles and subsequent write succeeds | PASS |
| Commit ambiguous non write retries once | PASS |
| Flush ambiguous result preserves concurrent income | PASS |
| Flush unresolved Unknown preserves income for subsequent successful write | PASS |
| Commit ambiguous result after prior success reconciles | PASS |
| Flush ambiguous result after prior success reconciles | PASS |
| Queue drains after a normally released adapter barrier | PASS |
| Entry barrier acknowledges readiness independently of release | PASS |
| Reset rejects an active write and preserves queued Flush | PASS |
| Queue recovers after an adapter exception | PASS |
| Acquire exception retries safely | PASS |
| Acquire exhausted exceptions permit a later Load | PASS |
| Acquire exception after lease acquisition reuses the session | PASS |
| Update exception before side effect permits successful retry | PASS |
| Update exception after commit applies exactly once | PASS |
| Reconciliation acquire exception retains outcome and income | PASS |
| Release exception permits idempotent Close retry | PASS |
| Release exception after side effect is safely repeatable | PASS |
| Close retry after failed final Flush retains earnings | PASS |
| Transform exception discards partial changes and releases queue | PASS |
| Rejected mutation leaves no partial receipt or debit | PASS |
| Pending ambiguous transaction replay and repeated reconciliation are idempotent | PASS |
| Receipt replay after later revision does not debit or grant twice | PASS |
| Receipt fingerprint mismatch rejects transaction reuse | PASS |
| Committed receipt cannot be mutated by a later transaction | PASS |
| Concurrent replayed transaction shares one committed receipt | PASS |
| Concurrent Flush calls checkpoint one dirty snapshot once | PASS |
| Failed Flush last retry preserves all income for next mutation | PASS |
| Successive ambiguous revisions conserve concurrent income | PASS |
| Failed transaction has no partial receipt and later retry succeeds | PASS |
| Reset after Close fences stale barrier handles | PASS |
| Repeated unresolved reconciliation eventually applies only one revision | PASS |
| Busy queue waiter leaves owner intact and later work succeeds | PASS |
| Reentrant mutation rejects safely without queue corruption | PASS |
| Income during transaction staging remains pending after commit | PASS |
| Receipt replay survives Close and Load in the mock session | PASS |
| Reconciliation rejects matching gameplay with a foreign Writer | PASS |
| Receipt capacity rejects a new operation while replay remains valid | PASS |
| Exhausted Acquire exceptions after side effects retain lease identity | PASS |

## final-recovery-run2

| Case | Result |
| --- | --- |
| Harness cancels a stalled yielding worker | PASS |
| Harness release before entry is latched | PASS |
| Harness missing release has a named deadline | PASS |
| Control reproduces production debit refund | PASS |
| Commit successful 100 coin debit | PASS |
| Commit preserves income during yielding debit | PASS |
| Flush succeeds and repeated clean Flush is a no op | PASS |
| Flush success preserves income after snapshot | PASS |
| Flush definite failure retains its snapshot income | PASS |
| Flush failure preserves income during write and retry succeeds | PASS |
| Commit failure permits subsequent successful debit | PASS |
| Commit ambiguous result reconciles and subsequent write succeeds | PASS |
| Commit ambiguous non write retries once | PASS |
| Flush ambiguous result preserves concurrent income | PASS |
| Flush unresolved Unknown preserves income for subsequent successful write | PASS |
| Commit ambiguous result after prior success reconciles | PASS |
| Flush ambiguous result after prior success reconciles | PASS |
| Queue drains after a normally released adapter barrier | PASS |
| Entry barrier acknowledges readiness independently of release | PASS |
| Reset rejects an active write and preserves queued Flush | PASS |
| Queue recovers after an adapter exception | PASS |
| Acquire exception retries safely | PASS |
| Acquire exhausted exceptions permit a later Load | PASS |
| Acquire exception after lease acquisition reuses the session | PASS |
| Update exception before side effect permits successful retry | PASS |
| Update exception after commit applies exactly once | PASS |
| Reconciliation acquire exception retains outcome and income | PASS |
| Release exception permits idempotent Close retry | PASS |
| Release exception after side effect is safely repeatable | PASS |
| Close retry after failed final Flush retains earnings | PASS |
| Transform exception discards partial changes and releases queue | PASS |
| Rejected mutation leaves no partial receipt or debit | PASS |
| Pending ambiguous transaction replay and repeated reconciliation are idempotent | PASS |
| Receipt replay after later revision does not debit or grant twice | PASS |
| Receipt fingerprint mismatch rejects transaction reuse | PASS |
| Committed receipt cannot be mutated by a later transaction | PASS |
| Concurrent replayed transaction shares one committed receipt | PASS |
| Concurrent Flush calls checkpoint one dirty snapshot once | PASS |
| Failed Flush last retry preserves all income for next mutation | PASS |
| Successive ambiguous revisions conserve concurrent income | PASS |
| Failed transaction has no partial receipt and later retry succeeds | PASS |
| Reset after Close fences stale barrier handles | PASS |
| Repeated unresolved reconciliation eventually applies only one revision | PASS |
| Busy queue waiter leaves owner intact and later work succeeds | PASS |
| Reentrant mutation rejects safely without queue corruption | PASS |
| Income during transaction staging remains pending after commit | PASS |
| Receipt replay survives Close and Load in the mock session | PASS |
| Reconciliation rejects matching gameplay with a foreign Writer | PASS |
| Receipt capacity rejects a new operation while replay remains valid | PASS |
| Exhausted Acquire exceptions after side effects retain lease identity | PASS |

## final-reliability-run1

| Case | Result |
| --- | --- |
| R01 successful debit persists exactly once | PASS |
| R02 income during yielding commit remains live and flushable | PASS |
| R03 failed Flush retains all income for retry | PASS |
| R04 repeated Flush does not create a duplicate revision | PASS |
| R05 transform exception releases queue for a later mutation | PASS |
| R06 adapter exception releases queue for a later mutation | PASS |
| R07 shutdown fences a pending acquisition | PASS |
| R08 native adapter preserves user IDs and metadata | PASS |
| R09 duplicate Load returns Loading while first acquisition is held | PASS |
| R10 Close during Load reports pending and prevents publication | PASS |
| R11 failed pending-load cleanup survives repeated shutdown | PASS |
| R12 shutdown during a write preserves committed debit and income | PASS |
| R13 failed shutdown save retries without losing earnings | PASS |
| R14 shutdown tracks multiple held acquisitions | PASS |
| R15 shutdown cleans up ambiguous acquisition side effect | PASS |
| R16 callback replay commits one debit and one revision | PASS |
| R17 callback replay observes a revision conflict | PASS |
| R18 native ambiguous update reconciles after a prior revision | PASS |
| R19 native exception before update permits subsequent success | PASS |
| R20 release retry succeeds and released Update is rejected | PASS |
| R21 expired writer is fenced by fresh token generation one | PASS |
| R22 released legacy envelope migrates without gameplay loss | PASS |
| R23 Update and Release retain metadata through response loss | PASS |
| R24 native receipt replay after later write remains idempotent | PASS |
| R25 unproven legacy receipt fingerprint fails closed | PASS |

## final-reliability-run2

| Case | Result |
| --- | --- |
| R01 successful debit persists exactly once | PASS |
| R02 income during yielding commit remains live and flushable | PASS |
| R03 failed Flush retains all income for retry | PASS |
| R04 repeated Flush does not create a duplicate revision | PASS |
| R05 transform exception releases queue for a later mutation | PASS |
| R06 adapter exception releases queue for a later mutation | PASS |
| R07 shutdown fences a pending acquisition | PASS |
| R08 native adapter preserves user IDs and metadata | PASS |
| R09 duplicate Load returns Loading while first acquisition is held | PASS |
| R10 Close during Load reports pending and prevents publication | PASS |
| R11 failed pending-load cleanup survives repeated shutdown | PASS |
| R12 shutdown during a write preserves committed debit and income | PASS |
| R13 failed shutdown save retries without losing earnings | PASS |
| R14 shutdown tracks multiple held acquisitions | PASS |
| R15 shutdown cleans up ambiguous acquisition side effect | PASS |
| R16 callback replay commits one debit and one revision | PASS |
| R17 callback replay observes a revision conflict | PASS |
| R18 native ambiguous update reconciles after a prior revision | PASS |
| R19 native exception before update permits subsequent success | PASS |
| R20 release retry succeeds and released Update is rejected | PASS |
| R21 expired writer is fenced by fresh token generation one | PASS |
| R22 released legacy envelope migrates without gameplay loss | PASS |
| R23 Update and Release retain metadata through response loss | PASS |
| R24 native receipt replay after later write remains idempotent | PASS |
| R25 unproven legacy receipt fingerprint fails closed | PASS |

## final-repair-run1

| Case | Result |
| --- | --- |
| D01 pending receipt reconciles and replays exactly once | PASS |
| D02 same revision payload disagreement stays pending | PASS |
| D03 prior receipt is immutable | PASS |
| D04 receipt capacity preserves all prior outcomes | PASS |
| D05 invalid stored revision rejects Load | PASS |
| D06 Release exception permits explicit Close retry | PASS |
| D07 unresolved outcome does not block another player | PASS |
| D08 fresh service restores receipt and journal without replay | PASS |

## final-repair-run2

| Case | Result |
| --- | --- |
| D01 pending receipt reconciles and replays exactly once | PASS |
| D02 same revision payload disagreement stays pending | PASS |
| D03 prior receipt is immutable | PASS |
| D04 receipt capacity preserves all prior outcomes | PASS |
| D05 invalid stored revision rejects Load | PASS |
| D06 Release exception permits explicit Close retry | PASS |
| D07 unresolved outcome does not block another player | PASS |
| D08 fresh service restores receipt and journal without replay | PASS |

## iteration2-accounting

| Case | Result |
| --- | --- |
| A01 successful debit has matching live and stored balances | PASS |
| A02 commit preserves income after its snapshot | PASS |
| A03 income during yielding transform survives staging | PASS |
| A04 failed Flush retains its original income | PASS |
| A05 failed Flush retains concurrent income | PASS |
| A06 repeated clean Flush does not advance revision | PASS |
| A07 queued Flush rechecks clean state under queue ownership | PASS |
| A08 success preserves only income newer than the Flush snapshot | PASS |
| A09 failed final save retains income for explicit Close retry | PASS |
| A10 failed mutation leaves no partial debit or creature | PASS |
| A11 ambiguous committed debit after prior revision reconciles | PASS |
| A12 ambiguous committed Flush after prior revision reconciles | PASS |
| A13 ambiguous absent write retries the same revision | PASS |
| A14 failed Flush followed by mutation retains all earnings | PASS |
| A15 invalid income never changes live or persisted balance | PASS |
| A16 normal legacy hatch receipt and safe integer income remain supported | PASS |

## iteration2-closure

| Case | Result |
| --- | --- |
| C01 acknowledged income reloads without Flush | PASS |
| C02 income acknowledgement follows its storage barrier | PASS |
| C03 uncommitted income response retries once | PASS |
| C04 income response lost after commit reconciles once | PASS |
| C05 unreadable committed income retries idempotently | PASS |
| C06 income during held commit survives reload | PASS |
| C07 yielding Flush applies only its income watermark | PASS |
| C08 failed Flush income survives interruption | PASS |
| C09 debit includes acknowledged income once | PASS |
| C10 changed income replay conflicts | PASS |
| C11 old income sequence is fenced | PASS |
| C12 native journal callback replay preserves metadata | PASS |
| C13 expired income writer cannot grant | PASS |
| C14 proven legacy hatch migrates and replays | PASS |
| C15 repeated migration is idempotent | PASS |
| C16 mixed legacy and current receipts retain both histories | PASS |
| C17 ambiguous legacy receipt rejects Load | PASS |
| C18 legacy fingerprint mismatch never executes transform | PASS |
| C19 interrupted migration reconciles once | PASS |
| C20 failed migration preserves original history | PASS |
| C21 migration survives repeated loading | PASS |
| C22 malformed partial migration changes no receipt | PASS |
| C23 empty shutdown is accepted and completed | PASS |
| C24 pending Load reports accepted with incomplete cleanup | PASS |
| C25 concurrent shutdown reports active cleanup | PASS |
| C26 failed shutdown save reports failure and recovers | PASS |
| C27 shutdown timeout stays incomplete | PASS |
| C28 shutdown during income retains lease until retry | PASS |
| C29 invalid income is rejected without credit | PASS |
| C30 migration retry before commit preserves identity | PASS |
| C31 failed Load cleanup reports failure until retried | PASS |
| C32 reload between income commit and acknowledgement | PASS |
| C33 malformed income ledger rejects Load | PASS |
| C34 native income then Flush retains one grant | PASS |
| C35 AwaitShutdown deadline survives a yielding save | PASS |

## iteration2-contract

| Case | Result |
| --- | --- |
| Game P01 new profile | PASS |
| Game P02 existing profile | PASS |
| Game P03 successful save and reload | PASS |
| Game P04 failed save retains income | PASS |
| Game P05 retry after failed save and reload | PASS |
| Game P06 player departure saves before reload | PASS |
| Game P07 departure failure then successful retry | PASS |
| Game P08 shutdown saves loaded profiles | PASS |
| Game P09 shutdown rejects later Load | PASS |
| Game P10 shutdown fences pending Load | PASS |
| Game P11 departure during held transaction | PASS |
| Game P12 interrupted committed transaction reloads | PASS |
| Game P13 interrupted uncommitted transaction reloads | PASS |
| Game P14 duplicate receipt after reload | PASS |
| Game P15 receipt after later revision and reload | PASS |
| Game P16 receipt fingerprint mismatch | PASS |
| Game P17 conflicting revision fences stale write | PASS |
| Game P18 concurrent players remain independent | PASS |
| Game P19 active session ownership conflict | PASS |
| Game P20 stale writer after explicit handoff | PASS |
| Game P21 failed Flush with concurrent income | PASS |
| Game P22 repeated Flush and income are conserved | PASS |
| Game P23 successful 100 coin debit | PASS |
| Game P24 acknowledged income survives interruption | PASS |
| Game P25 boundary fresh mock has no durability | PASS |

## iteration2-lifecycle

| Case | Result |
| --- | --- |
| E01 lifecycle shutdown drains whole earned coins | PASS |
| E02 unavailable income keeps shutdown incomplete | PASS |
| E03 shutdown retry reconciles one retained batch | PASS |
| E04 departed profile frees scheduler capacity | PASS |
| E05 failed departure stays retained for retry | PASS |

## iteration2-reliability

| Case | Result |
| --- | --- |
| R01 successful debit persists exactly once | PASS |
| R02 income during yielding commit remains live and flushable | PASS |
| R03 failed Flush retains all income for retry | PASS |
| R04 repeated Flush does not create a duplicate revision | PASS |
| R05 transform exception releases queue for a later mutation | PASS |
| R06 adapter exception releases queue for a later mutation | PASS |
| R07 shutdown fences a pending acquisition | PASS |
| R08 native adapter preserves user IDs and metadata | PASS |
| R09 duplicate Load returns Loading while first acquisition is held | PASS |
| R10 Close during Load reports pending and prevents publication | PASS |
| R11 failed pending-load cleanup survives repeated shutdown | PASS |
| R12 shutdown during a write preserves committed debit and income | PASS |
| R13 failed shutdown save retries without losing earnings | PASS |
| R14 shutdown tracks multiple held acquisitions | PASS |
| R15 shutdown cleans up ambiguous acquisition side effect | PASS |
| R16 callback replay commits one debit and one revision | PASS |
| R17 callback replay observes a revision conflict | PASS |
| R18 native ambiguous update reconciles after a prior revision | PASS |
| R19 native exception before update permits subsequent success | PASS |
| R20 release retry succeeds and released Update is rejected | PASS |
| R21 expired writer is fenced by fresh token generation one | PASS |
| R22 released legacy envelope migrates without gameplay loss | PASS |
| R23 Update and Release retain metadata through response loss | PASS |
| R24 native receipt replay after later write remains idempotent | PASS |
| R25 unproven legacy receipt fingerprint fails closed | PASS |
