% P35: Determine the prime factors of a given positive integer (Peano),
% in ascending order.  Uses nmod/3 from P19 (load ../P19/p19.pl first).
prime_factors(s(0), []).
prime_factors(N, [D|L]) :-
    s(s(0)) @=< N,
    sdiv(N, s(s(0)), D),
    quot(N, D, Q),
    prime_factors(Q, L).

% sdiv(N, D, E): E is the smallest divisor of N with E >= D.
sdiv(N, D, D) :- nmod(N, D, 0).
sdiv(N, D, E) :- nmod(N, D, s(_K)), sdiv(N, s(D), E).

% quot(N, D, Q): exact division, Q * D = N.
quot(0, _D, 0).
quot(N, D, s(Q)) :- plus(D, N1, N), quot(N1, D, Q).

% --- specification predicate ---
% prod(L, P): P is the product of the numbers in L.
prod([], s(0)).
prod([X|L], P) :- prod(L, Q), times(X, Q, P).

% ascending(L): L is in ascending (non-decreasing) order. Same as the
% library's ordered/1 ($(lib)/sort/sort), whose .gr cannot be loaded together
% with P17's split/4.
ascending([]).
ascending([_X]).
ascending([X,Y|L]) :- X @=< Y, ascending([Y|L]).

% --- LPTP library predicates, repeated for testing (not in p35.gr) ---
times(0, _Y, 0).
times(s(X), Y, Z) :- times(X, Y, A), plus(Y, A, Z).
