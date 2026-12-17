% P15: Duplicate the elements of a list a given number of times.
% N is a Peano natural. dupli/2 (P14) is the special case N = s(s(0)).

dupli([], _N, []).
dupli([X|Xs], N, Ys) :- copies(N, X, Zs, Ys), dupli(Xs, N, Zs).

% copies(N, X, Zs, Ys): Ys is N copies of X followed by Zs.
copies(0, _X, Zs, Zs).
copies(s(N), X, Zs, [X|Ys]) :- copies(N, X, Zs, Ys).
