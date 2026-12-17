% P16: Drop every N'th element from a list (N >= 1, Peano).
drop(L, N, R) :- drop_aux(L, N, R, N).

% drop_aux(L, N, R, K): K counts down to the next element to drop.
drop_aux([], _N, [], _K).
drop_aux([_X|Xs], N, Ys, s(0)) :- drop_aux(Xs, N, Ys, N).
drop_aux([X|Xs], N, [X|Ys], s(s(K))) :- drop_aux(Xs, N, Ys, s(K)).
