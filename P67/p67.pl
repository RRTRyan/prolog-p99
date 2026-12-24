% P67: A string representation of binary trees.
%
% Trees are nil or t(Node, Left, Right).  A string is represented as a
% list of one-letter atoms: the atom a(b(d,e),c(,f(g,))) of the problem
% statement is the list
%   [a,'(',b,'(',d,',',e,')',',',c,'(',',',f,'(',g,',',')',')',')'].
% Packing a list of letters into a single atom needs atom_concat/3 or
% name/2, which are outside the ISO-pure subset used in this project.
%
% The conversion is written with difference lists (problem part b):
% tree_dlist(T, S0, S) relates a tree T and the difference list S0-S:
% S0 is the string representation of T followed by S.  This single
% relational predicate works in both directions.  The combined
% predicate tree_string/2 (problem part a) is its instance S = [].

% Specification: binary trees (node labels are not constrained).
btree(nil).
btree(t(_Node, L, R)) :- btree(L), btree(R).

% tree_string(T, S): S is the string representation of T (both directions).
tree_string(T, S) :- tree_dlist(T, S, []).

% tree_dlist(T, S0, S): S0 is the string representation of T followed by S.
tree_dlist(nil, S, S).
tree_dlist(t(X, nil, nil), [X|S], S).
tree_dlist(t(X, L, R), [X, '('|S0], S) :-
    tree_dlist(L, S0, [','|S2]),
    tree_dlist(R, S2, [')'|S]).
