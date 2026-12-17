% P36: Prime factors with their multiplicities, as [[P,M],...] (Peano M).
% Uses prime_factors/2 (P35) and the run-length encoding encode/2 (P10),
% which produces [[M,P],...]; swap/2 exchanges each pair.
prime_factors_mult(N, L) :- prime_factors(N, F), encode(F, E), swap(E, L).

swap([], []).
swap([[M,X]|E], [[X,M]|L]) :- swap(E, L).

% --- specification predicate ---
% expand(L, F): F is the flat list described by the pairs [X,M] in L.
expand([], []).
expand([[X,M]|L], F) :- replicate(M, X, P), expand(L, F1), append(P, F1, F).
