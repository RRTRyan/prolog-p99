% P70: Tree construction from a node string.
% Multiway trees are t(X, F) where F is a forest (a list of multiway
% trees).  The depth-first node sequence of a tree is its root character
% followed by the sequences of its successors, with a '^' inserted at
% every backtrack to the previous level (the root's backtrack included).
% The node character '^' is reserved and never used as a node label.

% ---------------------------------------------------------------------
% P70B: check whether a term represents a multiway tree.
% ---------------------------------------------------------------------
istree(t(_X, F)) :- forest(F).

% forest(F): F is a forest, i.e. a list of multiway trees.
forest([]).
forest([T|Ts]) :- istree(T), forest(Ts).

% ---------------------------------------------------------------------
% P70C: count the nodes of a multiway tree (Peano naturals).
% ---------------------------------------------------------------------
nnodes(t(_X, F), N) :- nforest(F, N0), N = s(N0).

nforest([], 0).
nforest([T|Ts], N) :- nnodes(T, N1), nforest(Ts, N2), add(N1, N2, N).

% add(A, B, C): Peano addition C = A + B.
add(0, N, N).
add(s(A), B, s(C)) :- add(A, B, C).

% ---------------------------------------------------------------------
% P70: node string <-> multiway tree.  Works in both directions.
% ---------------------------------------------------------------------
tree([X|S], t(X, F)) :- forest_dl(F, S, []).

% forest_dl(F, S, R): the node string of forest F is S with the
% remainder R (difference lists).  An empty forest encodes one
% backtrack '^'; a node t(X,F1) followed by F2 encodes X, then the
% string of F1, then the string of F2.
forest_dl([], ['^'|R], R).
forest_dl([t(X, F1)|F2], [X|S], R) :-
    forest_dl(F1, S, S1),
    forest_dl(F2, S1, R).
