% P18: Extract a slice from a list: the elements from position I to K
% (both included, counting from 1). I and K are Peano naturals.
% Uses split/4 from P17 (load ../P17/p17.pl first) and plus/3 from the
% LPTP nat library (repeated below for standalone testing).

slice(L, s(I), K, S) :- split(L, I, _A, R), plus(I, M, K), split(R, M, S, _B).

% plus/3 from the LPTP library lib/nat/nat (not in p18.gr).
plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
