% P24: Lotto: draw N different random numbers from the set 1..M.
% As in P23, the random numbers are an explicit input list Cs of naturals.
% Uses range/3 (P22) and rnd_select/4 (P23); load ../P22/p22.pl and the
% P23 dependencies first. Numbers are Peano naturals.
lotto(N, M, Cs, L) :- range(s(0), M, R), rnd_select(R, N, Cs, L).

% Specification predicate: L has no duplicate elements.
nodup([]).
nodup([X|L]) :- \+ member(X, L), nodup(L).

% --- LPTP library predicate, repeated for testing (not in p24.gr) ---
member(X, [X|_L]).
member(X, [_Y|L]) :- member(X, L).
