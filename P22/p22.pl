% P22: Create a list containing all integers within a given range.
% Integers are Peano naturals. range(I,K,L): L = [I, s(I), ..., K].
range(I, K, L) :- plus(I, N, K), seq(I, N, L).

% seq(I,N,L): L = [I, s(I), ..., I+N] (N+1 elements).
seq(I, 0, [I]).
seq(I, s(N), [I|L]) :- seq(s(I), N, L).

% --- LPTP library predicate, repeated for testing (not in p22.gr) ---
plus(0, Y, Y).
plus(s(X), Y, s(Z)) :- plus(X, Y, Z).
