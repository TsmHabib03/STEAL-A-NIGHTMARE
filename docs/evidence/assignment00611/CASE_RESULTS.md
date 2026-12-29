# Assignment 006.11 case results

Each before and after column represents two matching fresh Play runs. Full diagnostics are in the adjacent JSON captures.

## recovery

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| Harness cancels a stalled yielding worker | PASS | PASS |
| Harness release before entry is latched | PASS | PASS |
| Harness missing release has a named deadline | PASS | PASS |
| Control reproduces production debit refund | PASS | FAIL |
| Commit successful 100 coin debit | PASS | PASS |
| Commit preserves income during yielding debit | PASS | PASS |
| Flush succeeds and repeated clean Flush is a no op | PASS | PASS |
| Flush success preserves income after snapshot | PASS | PASS |
| Flush definite failure retains its snapshot income | PASS | PASS |
| Flush failure preserves income during write and retry succeeds | PASS | PASS |
| Commit failure permits subsequent successful debit | PASS | PASS |
| Commit ambiguous result reconciles and subsequent write succeeds | PASS | PASS |
| Commit ambiguous non write retries once | PASS | PASS |
| Flush ambiguous result preserves concurrent income | PASS | PASS |
| Flush unresolved Unknown preserves income for subsequent successful write | PASS | PASS |
| Commit ambiguous result after prior success reconciles | PASS | PASS |
| Flush ambiguous result after prior success reconciles | PASS | PASS |
| Queue drains after a normally released adapter barrier | PASS | PASS |
| Entry barrier acknowledges readiness independently of release | PASS | PASS |
| Reset rejects an active write and preserves queued Flush | PASS | PASS |
| Queue recovers after an adapter exception | PASS | PASS |
| Acquire exception retries safely | PASS | PASS |
| Acquire exhausted exceptions permit a later Load | PASS | PASS |
| Acquire exception after lease acquisition reuses the session | PASS | PASS |
| Update exception before side effect permits successful retry | PASS | PASS |
| Update exception after commit applies exactly once | PASS | PASS |
| Reconciliation acquire exception retains outcome and income | PASS | PASS |
| Release exception permits idempotent Close retry | PASS | PASS |
| Release exception after side effect is safely repeatable | PASS | PASS |
| Close retry after failed final Flush retains earnings | PASS | PASS |
| Transform exception discards partial changes and releases queue | PASS | PASS |
| Rejected mutation leaves no partial receipt or debit | PASS | PASS |
| Pending ambiguous transaction replay and repeated reconciliation are idempotent | PASS | PASS |
| Receipt replay after later revision does not debit or grant twice | PASS | PASS |
| Receipt fingerprint mismatch rejects transaction reuse | PASS | PASS |
| Committed receipt cannot be mutated by a later transaction | PASS | PASS |
| Concurrent replayed transaction shares one committed receipt | PASS | PASS |
| Concurrent Flush calls checkpoint one dirty snapshot once | PASS | PASS |
| Failed Flush last retry preserves all income for next mutation | PASS | PASS |
| Successive ambiguous revisions conserve concurrent income | PASS | PASS |
| Failed transaction has no partial receipt and later retry succeeds | PASS | PASS |
| Reset after Close fences stale barrier handles | PASS | PASS |
| Repeated unresolved reconciliation eventually applies only one revision | PASS | PASS |
| Busy queue waiter leaves owner intact and later work succeeds | PASS | PASS |
| Reentrant mutation rejects safely without queue corruption | PASS | PASS |
| Income during transaction staging remains pending after commit | PASS | PASS |
| Receipt replay survives Close and Load in the mock session | PASS | PASS |
| Reconciliation rejects matching gameplay with a foreign Writer | PASS | PASS |
| Receipt capacity rejects a new operation while replay remains valid | PASS | PASS |
| Exhausted Acquire exceptions after side effects retain lease identity | PASS | PASS |

## controls

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| Candidate P01 new profile | PASS | PASS |
| Candidate P02 existing profile | PASS | PASS |
| Candidate P03 successful save and reload | PASS | PASS |
| Candidate P04 failed save retains income | PASS | PASS |
| Candidate P05 retry after failed save and reload | PASS | PASS |
| Candidate P06 player departure saves before reload | PASS | PASS |
| Candidate P07 departure failure then successful retry | PASS | PASS |
| Candidate P08 shutdown saves loaded profiles | PASS | PASS |
| Candidate P09 shutdown rejects later Load | PASS | PASS |
| Candidate P10 shutdown fences pending Load | FAIL | FAIL |
| Candidate P11 departure during held transaction | PASS | PASS |
| Candidate P12 interrupted committed transaction reloads | PASS | PASS |
| Candidate P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Candidate P14 duplicate receipt after reload | PASS | PASS |
| Candidate P15 receipt after later revision and reload | PASS | PASS |
| Candidate P16 receipt fingerprint mismatch | PASS | PASS |
| Candidate P17 conflicting revision fences stale write | PASS | PASS |
| Candidate P18 concurrent players remain independent | PASS | PASS |
| Candidate P19 active session ownership conflict | PASS | PASS |
| Candidate P20 stale writer after explicit handoff | PASS | PASS |
| Candidate P21 failed Flush with concurrent income | PASS | PASS |
| Candidate P22 repeated Flush and income are conserved | PASS | PASS |
| Candidate P23 successful 100 coin debit | PASS | PASS |
| Candidate P24 acknowledged income survives interruption | FAIL | FAIL |
| Candidate P25 boundary fresh mock has no durability | PASS | PASS |
| Root P01 new profile | PASS | PASS |
| Root P02 existing profile | PASS | PASS |
| Root P03 successful save and reload | PASS | PASS |
| Root P04 failed save retains income | FAIL | PASS |
| Root P05 retry after failed save and reload | FAIL | PASS |
| Root P06 player departure saves before reload | PASS | PASS |
| Root P07 departure failure then successful retry | PASS | PASS |
| Root P08 shutdown saves loaded profiles | PASS | PASS |
| Root P09 shutdown rejects later Load | FAIL | FAIL |
| Root P10 shutdown fences pending Load | FAIL | FAIL |
| Root P11 departure during held transaction | FAIL | PASS |
| Root P12 interrupted committed transaction reloads | PASS | PASS |
| Root P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Root P14 duplicate receipt after reload | FAIL | FAIL |
| Root P15 receipt after later revision and reload | FAIL | FAIL |
| Root P16 receipt fingerprint mismatch | FAIL | FAIL |
| Root P17 conflicting revision fences stale write | PASS | PASS |
| Root P18 concurrent players remain independent | FAIL | PASS |
| Root P19 active session ownership conflict | PASS | PASS |
| Root P20 stale writer after explicit handoff | PASS | PASS |
| Root P21 failed Flush with concurrent income | FAIL | PASS |
| Root P22 repeated Flush and income are conserved | PASS | PASS |
| Root P23 successful 100 coin debit | FAIL | PASS |
| Root P24 acknowledged income survives interruption | FAIL | FAIL |
| Root P25 boundary fresh mock has no durability | PASS | PASS |

## historical-remediated

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| Readiness0066 P01 new profile | PASS | PASS |
| Readiness0066 P02 existing profile | PASS | PASS |
| Readiness0066 P03 successful save and reload | PASS | PASS |
| Readiness0066 P04 failed save retains income | PASS | PASS |
| Readiness0066 P05 retry after failed save and reload | PASS | PASS |
| Readiness0066 P06 player departure saves before reload | PASS | PASS |
| Readiness0066 P07 departure failure then successful retry | PASS | PASS |
| Readiness0066 P08 shutdown saves loaded profiles | PASS | PASS |
| Readiness0066 P09 shutdown rejects later Load | PASS | PASS |
| Readiness0066 P10 shutdown fences pending Load | FAIL | FAIL |
| Readiness0066 P11 departure during held transaction | PASS | PASS |
| Readiness0066 P12 interrupted committed transaction reloads | PASS | PASS |
| Readiness0066 P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Readiness0066 P14 duplicate receipt after reload | PASS | PASS |
| Readiness0066 P15 receipt after later revision and reload | PASS | PASS |
| Readiness0066 P16 receipt fingerprint mismatch | PASS | PASS |
| Readiness0066 P17 conflicting revision fences stale write | PASS | PASS |
| Readiness0066 P18 concurrent players remain independent | PASS | PASS |
| Readiness0066 P19 active session ownership conflict | PASS | PASS |
| Readiness0066 P20 stale writer after explicit handoff | PASS | PASS |
| Readiness0066 P21 failed Flush with concurrent income | PASS | PASS |
| Readiness0066 P22 repeated Flush and income are conserved | PASS | PASS |
| Readiness0066 P23 successful 100 coin debit | PASS | PASS |
| Readiness0066 P24 acknowledged income survives interruption | PASS | PASS |
| Readiness0066 P25 boundary fresh mock has no durability | PASS | PASS |

## historical-readiness

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS | PASS |
| J04 released DataStore record permits a fresh server generation | PASS | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS | PASS |
| J06 legacy hatch receipt replays through proposed operation API | FAIL | FAIL |
| J07 isolated 006.6 Mock rejects Update after Release | PASS | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS | PASS |

## existing25

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| R01 successful debit persists exactly once | PASS | PASS |
| R02 income during yielding commit remains live and flushable | PASS | PASS |
| R03 failed Flush retains all income for retry | PASS | PASS |
| R04 repeated Flush does not create a duplicate revision | PASS | PASS |
| R05 transform exception releases queue for a later mutation | PASS | PASS |
| R06 adapter exception releases queue for a later mutation | PASS | PASS |
| R07 shutdown fences a pending acquisition | PASS | PASS |
| R08 native adapter preserves user IDs and metadata | PASS | PASS |
| R09 duplicate Load returns Loading while first acquisition is held | PASS | PASS |
| R10 Close during Load reports pending and prevents publication | PASS | PASS |
| R11 failed pending-load cleanup survives repeated shutdown | PASS | PASS |
| R12 shutdown during a write preserves committed debit and income | PASS | PASS |
| R13 failed shutdown save retries without losing earnings | PASS | PASS |
| R14 shutdown tracks multiple held acquisitions | PASS | PASS |
| R15 shutdown cleans up ambiguous acquisition side effect | PASS | PASS |
| R16 callback replay commits one debit and one revision | PASS | PASS |
| R17 callback replay observes a revision conflict | PASS | PASS |
| R18 native ambiguous update reconciles after a prior revision | PASS | PASS |
| R19 native exception before update permits subsequent success | PASS | PASS |
| R20 release retry succeeds and released Update is rejected | PASS | PASS |
| R21 expired writer is fenced by fresh token generation one | PASS | PASS |
| R22 released legacy envelope migrates without gameplay loss | PASS | PASS |
| R23 Update and Release retain metadata through response loss | PASS | PASS |
| R24 native receipt replay after later write remains idempotent | PASS | PASS |
| R25 unproven legacy receipt fingerprint fails closed | PASS | PASS |

## closure

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| C01 acknowledged income reloads without Flush | PASS | PASS |
| C02 income acknowledgement follows its storage barrier | PASS | PASS |
| C03 uncommitted income response retries once | PASS | PASS |
| C04 income response lost after commit reconciles once | PASS | PASS |
| C05 unreadable committed income retries idempotently | PASS | PASS |
| C06 income during held commit survives reload | PASS | PASS |
| C07 yielding Flush applies only its income watermark | PASS | PASS |
| C08 failed Flush income survives interruption | PASS | PASS |
| C09 debit includes acknowledged income once | PASS | PASS |
| C10 changed income replay conflicts | PASS | PASS |
| C11 old income sequence is fenced | PASS | PASS |
| C12 native journal callback replay preserves metadata | PASS | PASS |
| C13 expired income writer cannot grant | PASS | PASS |
| C14 proven legacy hatch migrates and replays | PASS | PASS |
| C15 repeated migration is idempotent | PASS | PASS |
| C16 mixed legacy and current receipts retain both histories | PASS | PASS |
| C17 ambiguous legacy receipt rejects Load | PASS | PASS |
| C18 legacy fingerprint mismatch never executes transform | PASS | PASS |
| C19 interrupted migration reconciles once | PASS | PASS |
| C20 failed migration preserves original history | PASS | PASS |
| C21 migration survives repeated loading | PASS | PASS |
| C22 malformed partial migration changes no receipt | PASS | PASS |
| C23 empty shutdown is accepted and completed | PASS | PASS |
| C24 pending Load reports accepted with incomplete cleanup | PASS | PASS |
| C25 concurrent shutdown reports active cleanup | PASS | PASS |
| C26 failed shutdown save reports failure and recovers | PASS | PASS |
| C27 shutdown timeout stays incomplete | PASS | PASS |
| C28 shutdown during income retains lease until retry | PASS | PASS |
| C29 invalid income is rejected without credit | PASS | PASS |
| C30 migration retry before commit preserves identity | PASS | PASS |
| C31 failed Load cleanup reports failure until retried | PASS | PASS |
| C32 reload between income commit and acknowledgement | PASS | PASS |
| C33 malformed income ledger rejects Load | PASS | PASS |
| C34 native income then Flush retains one grant | PASS | PASS |
| C35 AwaitShutdown deadline survives a yielding save | PASS | PASS |

## contract-persistence

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| Readiness0066 P01 new profile | PASS | PASS |
| Readiness0066 P02 existing profile | PASS | PASS |
| Readiness0066 P03 successful save and reload | PASS | PASS |
| Readiness0066 P04 failed save retains income | PASS | PASS |
| Readiness0066 P05 retry after failed save and reload | PASS | PASS |
| Readiness0066 P06 player departure saves before reload | PASS | PASS |
| Readiness0066 P07 departure failure then successful retry | PASS | PASS |
| Readiness0066 P08 shutdown saves loaded profiles | PASS | PASS |
| Readiness0066 P09 shutdown rejects later Load | PASS | PASS |
| Readiness0066 P10 shutdown fences pending Load | PASS | PASS |
| Readiness0066 P11 departure during held transaction | PASS | PASS |
| Readiness0066 P12 interrupted committed transaction reloads | PASS | PASS |
| Readiness0066 P13 interrupted uncommitted transaction reloads | PASS | PASS |
| Readiness0066 P14 duplicate receipt after reload | PASS | PASS |
| Readiness0066 P15 receipt after later revision and reload | PASS | PASS |
| Readiness0066 P16 receipt fingerprint mismatch | PASS | PASS |
| Readiness0066 P17 conflicting revision fences stale write | PASS | PASS |
| Readiness0066 P18 concurrent players remain independent | PASS | PASS |
| Readiness0066 P19 active session ownership conflict | PASS | PASS |
| Readiness0066 P20 stale writer after explicit handoff | PASS | PASS |
| Readiness0066 P21 failed Flush with concurrent income | PASS | PASS |
| Readiness0066 P22 repeated Flush and income are conserved | PASS | PASS |
| Readiness0066 P23 successful 100 coin debit | PASS | PASS |
| Readiness0066 P24 acknowledged income survives interruption | PASS | PASS |
| Readiness0066 P25 boundary fresh mock has no durability | PASS | PASS |

## contract-readiness

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| J01 isolated 006.6 Mock supports 006.6 service debit and Flush | PASS | PASS |
| J02 006.6 service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | PASS | PASS |
| J04 released DataStore record permits a fresh server generation | PASS | PASS |
| J05 Shutdown prevents an in flight Load from becoming writable | PASS | PASS |
| J06 legacy hatch receipt replays through proposed operation API | PASS | PASS |
| J07 isolated 006.6 Mock rejects Update after Release | PASS | PASS |
| J08 DataStoreAdapter preserves existing user IDs and metadata | PASS | PASS |

## production

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| N01 income ticks stay pending before batch deadline | PASS | PASS |
| N02 fifteen seconds acknowledge one fifteen coin batch | PASS | PASS |
| N03 delayed tick uses elapsed server time | PASS | PASS |
| N04 rate change preserves both elapsed intervals | PASS | PASS |
| N05 fractional elapsed amounts carry forward | PASS | PASS |
| N06 earnings during a held worker remain separate | PASS | PASS |
| N07 lost response with applied cursor acknowledges once | PASS | PASS |
| N08 ambiguous pending income reconciles the same batch | PASS | PASS |
| N09 backoff prevents work before its deadline | PASS | PASS |
| N10 four failed attempts stop automatic retry | PASS | PASS |
| N11 circuit resume settles retained income once | PASS | PASS |
| N12 exception before grant permits safe later retry | PASS | PASS |
| N13 external income cursor change fails closed | PASS | PASS |
| N14 six players use at most two dispatched workers | PASS | PASS |
| N15 seventh tracked profile is rejected | PASS | PASS |
| N16 continuous income cannot starve checkpoint renewal | PASS | PASS |
| N17 zero income profiles receive checkpoints | PASS | PASS |
| N18 shutdown drains income before closing profile | PASS | PASS |
| N19 shutdown retains unresolved batch and does not release profile | PASS | PASS |
| N20 failed profile Close stays incomplete until retry | PASS | PASS |
| N21 profile retention requires completed cleanup | PASS | PASS |
| N22 accrual capacity fails without acknowledging excess | PASS | PASS |
| N23 invalid rates and reversed time are rejected | PASS | PASS |
| N24 gate enforces reserve and same frame burst cap | PASS | PASS |
| N25 gate rejects provider failures | PASS | PASS |
| N26 adapter deferral performs no store request | PASS | PASS |
| N27 clean checkpoint renews an idle writer lease | PASS | PASS |
| N28 income reconciliation cannot create a new grant | PASS | PASS |
| N29 historical J06 unproven receipt remains quarantined | PASS | PASS |
| N30 historical P10 completion waits for owned lease cleanup | PASS | PASS |
| N31 scheduled native batch survives budget deferral | PASS | PASS |
| N32 scheduled income during held native shaped journal credit | PASS | PASS |
| N33 six native profiles budget gate conserves six minute income | PASS | PASS |

## accounting

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| A01 successful debit has matching live and stored balances | FAIL | PASS |
| A02 commit preserves income after its snapshot | FAIL | PASS |
| A03 income during yielding transform survives staging | FAIL | PASS |
| A04 failed Flush retains its original income | FAIL | PASS |
| A05 failed Flush retains concurrent income | FAIL | PASS |
| A06 repeated clean Flush does not advance revision | PASS | PASS |
| A07 queued Flush rechecks clean state under queue ownership | FAIL | PASS |
| A08 success preserves only income newer than the Flush snapshot | FAIL | PASS |
| A09 failed final save retains income for explicit Close retry | PASS | PASS |
| A10 failed mutation leaves no partial debit or creature | FAIL | PASS |
| A11 ambiguous committed debit after prior revision reconciles | FAIL | PASS |
| A12 ambiguous committed Flush after prior revision reconciles | FAIL | PASS |
| A13 ambiguous absent write retries the same revision | FAIL | PASS |
| A14 failed Flush followed by mutation retains all earnings | FAIL | PASS |
| A15 invalid income never changes live or persisted balance | FAIL | PASS |
| A16 normal legacy hatch receipt and safe integer income remain supported | FAIL | PASS |

## root-review

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| J01 production Mock supports root service debit and Flush | FAIL | PASS |
| J02 root service accepts DataStoreAdapter committed gameplay record | PASS | PASS |
| J03 DataStoreAdapter Release is idempotent after ambiguous success | FAIL | FAIL |
| J04 released DataStore record permits a fresh server generation | FAIL | FAIL |
| J05 Shutdown prevents an in flight Load from becoming writable | FAIL | FAIL |
| J06 legacy hatch receipt replays through proposed operation API | FAIL | FAIL |
| J07 production Mock rejects Update after Release | FAIL | FAIL |
| J08 DataStoreAdapter preserves existing user IDs and metadata | FAIL | FAIL |

## recovery-gate

| Case | Before, both runs | After, both runs |
| --- | --- | --- |
| ProductionTemplate B01 transform exception permits a subsequent save | FAIL | PASS |
| ProductionTemplate B02 adapter exception after commit permits exactly one debit | FAIL | FAIL |
| ProductionTemplate B03 acquisition response exception retains session identity | FAIL | FAIL |
| ProductionTemplate B04 clean ambiguous transaction resolves before Flush success | FAIL | FAIL |
| ProductionTemplate B05 transform cannot persist an invalid negative balance | FAIL | PASS |
| ProductionTemplate B06 native adapter supports a second write after a debit | FAIL | FAIL |
| ProposalTemplate B01 transform exception permits a subsequent save | PASS | PASS |
| ProposalTemplate B02 adapter exception after commit permits exactly one debit | PASS | PASS |
| ProposalTemplate B03 acquisition response exception retains session identity | PASS | PASS |
| ProposalTemplate B04 clean ambiguous transaction resolves before Flush success | PASS | PASS |
| ProposalTemplate B05 transform cannot persist an invalid negative balance | PASS | PASS |
| ProposalTemplate B06 native adapter supports a second write after a debit | PASS | PASS |
