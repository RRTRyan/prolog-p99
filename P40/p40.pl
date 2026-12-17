% P40: Goldbach's conjecture: find two primes that sum up to N (Peano).
% The pair [P,Q] found has the smallest possible P.
% Uses is_prime/1 from P31 (load ../P19/p19.pl and ../P31/p31.pl first).
goldbach(N, L) :- gb(N, s(s(0)), L).

% gb(N, P, L): L = [P1,Q1] with P1 the smallest prime >= P such that N - P1
% is prime.
gb(N, P, L) :-
    plus(P, Q, N),
    (   prime_pair(P, Q) ->
        L = [P,Q]
    ;   gb(N, s(P), L)
    ).

prime_pair(P, Q) :- is_prime(P), is_prime(Q).
