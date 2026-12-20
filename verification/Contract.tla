---- MODULE Contract ----
\* sync: f7c02d0a99500e35e718e2f8e5b84c24106e781a
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@f7c02d0
\* anchor accepted: verification/model.k:5@f7c02d0
\* anchor post: verification/model.k:5@f7c02d0
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5,6,8,9,11,12}
Observed == {5,6,8,9,11,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@f7c02d0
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
