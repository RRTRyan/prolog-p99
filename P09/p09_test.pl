:- set_prolog_flag(occurs_check,true).
:- [p09].

% --- Test pack: basic functionality ---
test_pack(L, Expected) :-
    (   pack(L, P), P == Expected
    ->  format("pack(~w) = ~w  OK~n", [L, Expected])
    ;   format("pack(~w) = ~w  FAIL~n", [L, Expected])
    ).

test_pack_fail(L, P) :-
    (   \+ pack(L, P)
    ->  format("pack(~w,~w) fails  OK~n", [L, P])
    ;   format("pack(~w,~w) should fail  FAIL~n", [L, P])
    ).

:- test_pack([a,a,a,a,b,c,c,a,a,d,e,e,e,e],
             [[a,a,a,a],[b],[c,c],[a,a],[d],[e,e,e,e]]).
:- test_pack([], []).
:- test_pack([a], [[a]]).
:- test_pack([a,b,c], [[a],[b],[c]]).
:- test_pack([x,x,x], [[x,x,x]]).
:- test_pack_fail([a,a,b], [[a],[a],[b]]).

% --- Test transfer ---
test_transfer(X, Xs, Ys, Z) :-
    (   transfer(X, Xs, Ys0, Z0), Ys0 == Ys, Z0 == Z
    ->  format("transfer(~w,~w) = ~w,~w  OK~n", [X, Xs, Ys, Z])
    ;   format("transfer(~w,~w) = ~w,~w  FAIL~n", [X, Xs, Ys, Z])
    ).

:- test_transfer(a, [a,a,b,a], [b,a], [a,a,a]).
:- test_transfer(a, [], [], [a]).
:- test_transfer(a, [b], [b], [a]).

% --- Test types and ground ---
test_types(L) :-
    (   pack(L, P), is_list(P), ground(P)
    ->  format("types_ground(~w)  OK~n", [L])
    ;   format("types_ground(~w)  FAIL~n", [L])
    ).

:- test_types([a,a,b]).
:- test_types([]).

% --- Test uniqueness: exactly one answer on ground input ---
test_unique(L) :-
    findall(P, pack(L, P), Ps),
    (   length(Ps, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Ps])
    ).

:- test_unique([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_unique([]).

% --- Test correctness 1: concatenating the packs gives the list ---
test_concat(L) :-
    (   pack(L, P), concat(P, L2), L2 == L
    ->  format("concat(~w)  OK~n", [L])
    ;   format("concat(~w)  FAIL~n", [L])
    ).

:- test_concat([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_concat([1,2,2,3]).

% --- Test correctness 2: every pack is a run of equal elements ---
test_runs(L) :-
    (   pack(L, P), forall(member(Z, P), run(Z))
    ->  format("runs(~w)  OK~n", [L])
    ;   format("runs(~w)  FAIL~n", [L])
    ).

:- test_runs([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_runs([q]).

% --- Test run/1 rejects mixed or empty lists ---
test_not_run(Z) :-
    (   \+ run(Z)
    ->  format("not run(~w)  OK~n", [Z])
    ;   format("not run(~w)  FAIL~n", [Z])
    ).

:- test_not_run([a,b]).
:- test_not_run([]).

% --- Test existence on a longer list ---
test_existence(L) :-
    (   pack(L, _)
    ->  format("existence(~w)  OK~n", [L])
    ;   format("existence(~w)  FAIL~n", [L])
    ).

:- test_existence([a,b,b,c,c,c,d,d,d,d,a]).

:- halt.
