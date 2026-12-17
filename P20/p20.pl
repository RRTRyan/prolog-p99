% P20: Remove the K'th element from a list (counting from 1).
% K is a Peano natural.
remove_at(X, [X|Xs], s(0), Xs).
remove_at(X, [Y|Xs], s(s(K)), [Y|Ys]) :- remove_at(X, Xs, s(K), Ys).
