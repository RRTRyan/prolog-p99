% P61: Count the leaves of a binary tree.
% Node counts are Peano naturals.

leaves(nil, 0).
leaves(t(_, nil, nil), s(0)).
leaves(t(_, t(LN, LL, LR), R), N) :-
    leaves(t(LN, LL, LR), NL),
    leaves(R, NR),
    plus(NL, NR, N).
leaves(t(_, nil, t(RN, RL, RR)), N) :-
    leaves(t(RN, RL, RR), N).
