:- set_prolog_flag(occurs_check,true).
:- ['../P04/p04'].   % my_length/2
:- ['../P17/p17'].   % split/4
:- [p19].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

% Integers in LPTP form: N >= 0 is Peano, N < 0 is -s(M)
to_int(N, P) :- N >= 0, !, to_peano(N, P).
to_int(N, -P) :- M is -N, to_peano(M, P).

test_rot(L, N, Expected) :-
    to_int(N, I),
    (   rotate(L, I, R), R == Expected
    ->  format("rotate(~w,~w) = ~w  OK~n", [L, N, Expected])
    ;   format("rotate(~w,~w) = ~w  FAIL~n", [L, N, Expected])
    ).

:- test_rot([a,b,c,d,e,f,g,h], 3, [d,e,f,g,h,a,b,c]).
:- test_rot([a,b,c,d,e,f,g,h], -2, [g,h,a,b,c,d,e,f]).
:- test_rot([a,b,c], 0, [a,b,c]).
:- test_rot([a,b,c], 3, [a,b,c]).
:- test_rot([a,b,c], 7, [b,c,a]).          % 7 mod 3 = 1
:- test_rot([a,b,c], -3, [a,b,c]).
:- test_rot([a,b,c], -4, [c,a,b]).
:- test_rot([], 5, []).
:- test_rot([], -5, []).

test_unique(L, N) :-
    to_int(N, I),
    findall(R, rotate(L, I, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w,~w)  OK~n", [L, N])
    ;   format("unique(~w,~w)  FAIL (got ~w)~n", [L, N, Rs])
    ).

:- test_unique([a,b,c,d], 6).
:- test_unique([a,b,c,d], -6).

% nmod/3
test_nmod(N, D, K) :-
    to_peano(N, PN), to_peano(D, PD),
    (   findall(PK, nmod(PN, PD, PK), [PK]), to_peano(K, PK)
    ->  format("nmod(~w,~w) = ~w  OK~n", [N, D, K])
    ;   format("nmod(~w,~w) = ~w  FAIL~n", [N, D, K])
    ).

:- test_nmod(7, 3, 1).
:- test_nmod(2, 3, 2).
:- test_nmod(6, 3, 0).

% Specification (rotate:nat / rotate:neg): R = B ++ A, A ++ B = L,
% and lh(A) is congruent to N modulo lh(L).
test_spec(L, N) :-
    to_int(N, I), rotate(L, I, R), length(L, Len),
    (   append(A, B, L), append(B, A, R), length(A, K), K < Len,
        0 =:= (K - N) mod Len
    ->  format("spec rotate(~w,~w)  OK~n", [L, N])
    ;   format("spec rotate(~w,~w)  FAIL~n", [L, N])
    ).

:- test_spec([1,2,3,4,5], 12).
:- test_spec([1,2,3,4,5], -12).

test_ground(L) :-
    (   rotate(L, s(0), R), ground(R), is_list(R), msort(L, S), msort(R, S)
    ->  format("types_ground_perm(~w)  OK~n", [L])
    ;   format("types_ground_perm(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b,c]).

:- halt.
