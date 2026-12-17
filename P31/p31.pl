% P31: Determine whether a given natural number (Peano) is prime.
% Uses nmod/3 from P19 (load ../P19/p19.pl first).
is_prime(P) :- s(s(0)) @=< P, no_factor(P, s(s(0))).

% no_factor(N,D): no number E with D =< E < N divides N.
no_factor(N, N).
no_factor(N, D) :- D @< N, nmod(N, D, s(_K)), no_factor(N, s(D)).
