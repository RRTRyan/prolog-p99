% P37: Euler's totient function, improved: with the factorization
% [[P1,M1],[P2,M2],...] of N (P36), phi(N) = (P1-1)*P1^(M1-1) * (P2-1)*P2^(M2-1) * ...
% Uses prime_factors_mult/2 (P36).
totient_phi_2(N, Phi) :- prime_factors_mult(N, L), phi_prod(L, Phi).

% phi_prod(L, Phi): product of (P-1)*P^(M-1) over the pairs [P,M] of L.
phi_prod([], s(0)).
phi_prod([[s(P0),s(M0)]|L], Phi) :-
    power(s(P0), M0, Q),
    phi_prod(L, R),
    times(P0, Q, A),
    times(A, R, Phi).

% power(X, N, P): P = X^N.
power(_X, 0, s(0)).
power(X, s(N), P) :- power(X, N, Q), times(X, Q, P).

% --- specification predicate ---
% ppairs(L): L is a list of pairs [s(P0),s(M0)] of positive naturals.
ppairs([]).
ppairs([[s(P0),s(M0)]|L]) :- nat(P0), nat(M0), ppairs(L).
