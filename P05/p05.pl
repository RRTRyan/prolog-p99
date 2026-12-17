% P05: Reverse a list (linear-time version with an accumulator).
my_reverse(L1, L2) :- rev_acc(L1, [], L2).

rev_acc([], A, A).
rev_acc([X|L1], A, L3) :- rev_acc(L1, [X|A], L3).
