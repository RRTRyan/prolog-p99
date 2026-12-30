:- set_prolog_flag(occurs_check,true).
:- [p03].

% --- Peano <-> decimal helpers (test only) ---
to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, N1 is N - 1, to_peano(N1, P).

of_peano(0, 0).
of_peano(s(P), N) :- of_peano(P, N0), N is N0 + 1.

% --- basic functionality (Peano indices) ---
test_at(L, Kd, Expected) :-
    to_peano(Kd, K),
    (   element_at(X, L, K), X = Expected
    ->  format("element_at(~w,~d) = ~w  OK~n", [L, Kd, Expected])
    ;   format("element_at(~w,~d) = ~w  FAIL~n", [L, Kd, Expected])
    ).

test_at_fail(L, Kd) :-
    to_peano(Kd, K),
    (   \+ element_at(_, L, K)
    ->  format("element_at(~w,~d) fails  OK~n", [L, Kd])
    ;   format("element_at(~w,~d) should fail  FAIL~n", [L, Kd])
    ).

:- test_at([a,b,c,d,e], 3, c).
:- test_at([a,b,c,d,e], 1, a).
:- test_at([a,b,c,d,e], 5, e).
:- test_at([x], 1, x).
:- test_at([10,20,30], 2, 20).
:- test_at_fail([a,b,c], 0).
:- test_at_fail([a,b,c], 4).
:- test_at_fail([], 1).
:- test_at_fail([a,b], 5).

% --- types: a successful index is a Peano nat ---
test_types(L, Kd) :-
    to_peano(Kd, K),
    (   element_at(_, L, K), of_peano(K, Kd)
    ->  format("types(~w,~d)  OK~n", [L, Kd])
    ;   format("types(~w,~d)  FAIL~n", [L, Kd])
    ).

:- test_types([a,b,c], 1).
:- test_types([a,b,c], 2).
:- test_types([a,b,c], 3).

% --- groundness: ground list+index => ground element ---
test_ground(L, Kd) :-
    to_peano(Kd, K),
    (   element_at(X, L, K), ground(X)
    ->  format("ground(~w,~d)  OK~n", [L, Kd])
    ;   format("ground(~w,~d)  FAIL~n", [L, Kd])
    ).

:- test_ground([a,b,c], 2).
:- test_ground([1,2,3], 3).

% --- membership ---
test_member(L, Kd) :-
    to_peano(Kd, K),
    (   element_at(X, L, K), member(X, L)
    ->  format("member(~w,~d)  OK~n", [L, Kd])
    ;   format("member(~w,~d)  FAIL~n", [L, Kd])
    ).

:- test_member([a,b,c,d], 3).
:- test_member([1,2], 1).

% --- uniqueness: one answer per list/index ---
test_unique(L, Kd) :-
    to_peano(Kd, K),
    findall(X, element_at(X, L, K), Xs),
    (   length(Xs, 1)
    ->  format("unique(~w,~d)  OK~n", [L, Kd])
    ;   format("unique(~w,~d)  FAIL (got ~w)~n", [L, Kd, Xs])
    ).

:- test_unique([a,b,c], 1).
:- test_unique([a,b,c], 2).
:- test_unique([a,b,c], 3).
:- test_unique([a,b,c,d,e], 4).

% --- existence: first element of a non-empty list ---
test_existence(L) :-
    (   element_at(_, L, s(0))
    ->  format("existence(first,~w)  OK~n", [L])
    ;   format("existence(first,~w)  FAIL~n", [L])
    ).

:- test_existence([a]).
:- test_existence([a,b]).
:- test_existence([a,b,c]).

% --- append characterization forward:
%     K = s(K0), length(P,K0), append(P,[X|S],L) ---
test_append_fwd(L, Kd) :-
    to_peano(Kd, K),
    (   element_at(X, L, K),
        K = s(K0),
        of_peano(K0, K0d),
        length(P, K0d),
        append(P, [X|_S], L)
    ->  format("append_fwd(~w,~d) prefix=~w  OK~n", [L, Kd, P])
    ;   format("append_fwd(~w,~d)  FAIL~n", [L, Kd])
    ).

:- test_append_fwd([a,b,c,d,e], 3).
:- test_append_fwd([a,b,c], 1).
:- test_append_fwd([a,b,c], 2).
:- test_append_fwd([a,b,c], 3).

% --- append characterization converse ---
test_append_bwd(Pd, X, S) :-
    length(P, Pd),
    append(P, [X|S], L),
    K0d = Pd,
    Kd is K0d + 1,
    to_peano(Kd, K),
    (   element_at(X2, L, K), X2 = X
    ->  format("append_bwd(prefix~w,~w)  OK~n", [Pd, X])
    ;   format("append_bwd(prefix~w,~w)  FAIL~n", [Pd, X])
    ).

:- test_append_bwd(0, a, [b,c]).
:- test_append_bwd(2, c, [d,e]).
:- test_append_bwd(4, e, []).

:- halt.
