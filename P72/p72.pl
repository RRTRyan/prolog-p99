% P72: Bottom-up order sequence of the nodes of a multiway tree.
% A multiway tree is t(X, F) where F is a forest (a list of multiway
% trees).  The bottom-up sequence lists, for every node, the nodes of its
% children before the node itself, and the trees of a forest from left to
% right.

% ---------------------------------------------------------------------
% Specification predicates: well-formed multiway trees and forests.
% ---------------------------------------------------------------------
mtree(t(_X, F)) :- mforest(F).

% mforest(F): F is a forest, i.e. a list of multiway trees.
mforest([]).
mforest([T|Ts]) :- mtree(T), mforest(Ts).

% ---------------------------------------------------------------------
% P72: bottom-up sequence.
% ---------------------------------------------------------------------
% bottom_up(T, Seq): Seq is the bottom-up sequence of the nodes of T.
bottom_up(t(X, F), Seq) :-
    bu_forest(F, FSeq),
    append(FSeq, [X], Seq).

% bu_forest(F, Seq): Seq is the bottom-up sequence of the forest F.
bu_forest([], []).
bu_forest([T|Ts], Seq) :-
    bottom_up(T, Seq1),
    bu_forest(Ts, Seq2),
    append(Seq1, Seq2, Seq).

% append/3 is the LPTP list library predicate, included here so that the
% program runs standalone (it is omitted from p72.gr, which imports it
% from $(lib)/list/list instead).
append([], L, L).
append([X|L1], L2, [X|L3]) :- append(L1, L2, L3).
