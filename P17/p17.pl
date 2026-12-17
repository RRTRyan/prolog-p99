% P17: Split a list into two parts; the length of the first part is given.
% N is a Peano natural. No predefined predicates are used.
split(L, 0, [], L).
split([X|Xs], s(N), [X|Ys], Zs) :- split(Xs, N, Ys, Zs).
