---- MODULE Contract ----
\* sync: b7c0d9bf691dd5e7d20c187fb9d82513131f204e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@b7c0d9b
\* anchor accepted: verification/model.k:5@b7c0d9b
\* anchor post: verification/model.k:5@b7c0d9b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,5,7,8,9,11,13,14,15,17}
Observed == {1,2,3,5,7,8,9,11,13,14,15,17}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@b7c0d9b
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
