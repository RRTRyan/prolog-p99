% P14: Duplicate the elements of a list.
dupli([], []).
dupli([X|Xs], [X,X|Ys]) :- dupli(Xs, Ys).
