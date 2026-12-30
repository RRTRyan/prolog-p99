% P05: Reverse a list.
my_reverse([], []).
my_reverse([X|L], R) :- my_reverse(L, R1), append(R1, [X], R).
