% P49: Gray code. Bits are zero and one; a code word is a list of bits;
% a Gray code is a list of code words.

gray(0, [[]]).
gray(s(N), C) :-
    gray(N, C1),
    gray_next(C1, C, []).

% gray_next(Ws, C, Tail): C is the reflection of Ws: the words of Ws
% prefixed by zero in order, followed by the reversed words prefixed by
% one. Tail is the open end of the difference list.
gray_next([], C, C).
gray_next([W|Ws], [[zero|W]|Low], Tail) :-
    gray_next(Ws, Low, [[one|W]|Tail]).

% Specification predicate: C has no duplicate elements.
nodup([]).
nodup([X|L]) :- \+ member(X, L), nodup(L).

% Specification predicates for Gray code properties.

diff1([zero|W], [one|W]).
diff1([one|W], [zero|W]).
diff1([zero|W1], [zero|W2]) :- diff1(W1, W2).
diff1([one|W1], [one|W2]) :- diff1(W1, W2).

all_adj([]).
all_adj([_]).
all_adj([W1,W2|Ws]) :- diff1(W1,W2), all_adj([W2|Ws]).

% Boundary invariant used to prove all_adj under gray_next:
% if both lists are non-empty, the first word of Tail differs from the
% one-prefixed first word of Ws.
adj_boundary([], _).
adj_boundary([_|_], []).
adj_boundary([W|_], [T|_]) :- diff1([one|W], T).
