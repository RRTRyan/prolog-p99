% P73: Lisp-like tree representation of multiway trees.
% A multiway tree is t(X, F) where F is a forest (a list of multiway
% trees).  Its "lispy" token list is a sequence of atoms and parentheses:
%   - a leaf t(X, []) is the single atom X;
%   - a node with children is '(', X, '(', the tokens of the children,
%     ')', ')'.
% The conversion is relational: both directions are handled by
% unification, and the token lists are built with difference lists.

% tree_ltl(T, LTL): LTL is the lispy token list of the multiway tree T.
tree_ltl(T, LTL) :- ltl(T, LTL, []).

% ltl(T, L, R): L = tokens(T) ++ R  (difference list).
ltl(t(X, []), [X|R], R).
ltl(t(X, [T|Ts]), ['(', X, '(' | L], R) :-
    forest([T|Ts], L, [')', ')' | R]).

% forest(F, L, R): L = tokens of the forest F ++ R (difference list).
forest([], L, L).
forest([T|Ts], L, R) :-
    ltl(T, L, R1),
    forest(Ts, R1, R).

% ---------------------------------------------------------------------
% Specification: F is a forest of multiway trees.
% ---------------------------------------------------------------------
mtree(t(_X, F)) :- mforest(F).

mforest([]).
mforest([T|Ts]) :- mtree(T), mforest(Ts).
