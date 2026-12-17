:- set_prolog_flag(occurs_check,true).
:- [p07].

% --- Test my_flatten: basic functionality ---
test_flat(X, Expected) :-
    (   my_flatten(X, Y), Y == Expected
    ->  format("my_flatten(~w) = ~w  OK~n", [X, Expected])
    ;   format("my_flatten(~w) = ~w  FAIL~n", [X, Expected])
    ).

test_flat_fail(X, Y) :-
    (   \+ my_flatten(X, Y)
    ->  format("my_flatten(~w,~w) fails  OK~n", [X, Y])
    ;   format("my_flatten(~w,~w) should fail  FAIL~n", [X, Y])
    ).

:- test_flat([a,[b,[c,d],e]], [a,b,c,d,e]).
:- test_flat([], []).
:- test_flat([[],[[]]], []).
:- test_flat([a,b,c], [a,b,c]).
:- test_flat(a, [a]).
:- test_flat([[[[x]]]], [x]).
:- test_flat([f(a),[g([b])]], [f(a),g([b])]).
:- test_flat_fail([a,[b]], [a,[b]]).

% --- Test agreement with SWI-Prolog flatten/2 on ground nested lists ---
test_builtin(X) :-
    lists:flatten(X, Y0),
    (   my_flatten(X, Y), Y == Y0
    ->  format("builtin(~w)  OK~n", [X])
    ;   format("builtin(~w)  FAIL~n", [X])
    ).

:- test_builtin([a,[b,[c,d],e]]).
:- test_builtin([[1,2],[3,[4,[5]]],6]).
:- test_builtin([[],a,[[],b]]).

% --- Test types: the result is a list ---
test_types(X) :-
    (   my_flatten(X, Y), is_list(Y)
    ->  format("types(~w)  OK~n", [X])
    ;   format("types(~w)  FAIL~n", [X])
    ).

:- test_types([a,[b]]).
:- test_types(z).

% --- Test ground: ground input gives ground output ---
test_ground(X) :-
    (   my_flatten(X, Y), ground(Y)
    ->  format("ground(~w)  OK~n", [X])
    ;   format("ground(~w)  FAIL~n", [X])
    ).

:- test_ground([a,[b,[c]]]).

% --- Test uniqueness: exactly one answer on ground input ---
test_unique(X) :-
    findall(Y, my_flatten(X, Y), Ys),
    (   length(Ys, 1)
    ->  format("unique(~w)  OK~n", [X])
    ;   format("unique(~w)  FAIL (got ~w)~n", [X, Ys])
    ).

:- test_unique([a,[b,[c,d],e]]).
:- test_unique([[],[[]]]).
:- test_unique(a).

% --- Test nested/1 holds on ground terms (termination/existence precondition) ---
test_nested(X) :-
    (   nested(X)
    ->  format("nested(~w)  OK~n", [X])
    ;   format("nested(~w)  FAIL~n", [X])
    ).

:- test_nested([a,[b,[c]]]).
:- test_nested(foo).

% --- Test flat: no element of the result is [] or a cons ---
test_flat_result(X) :-
    my_flatten(X, Y),
    (   forall(member(E, Y), \+ nil_or_cons(E))
    ->  format("flat_result(~w)  OK~n", [X])
    ;   format("flat_result(~w)  FAIL~n", [X])
    ).

:- test_flat_result([a,[b,[c,[]],e]]).

% --- Test idempotence: flattening a flat list gives the same list ---
test_idempotent(L) :-
    (   my_flatten(L, L2), L2 == L
    ->  format("idempotent(~w)  OK~n", [L])
    ;   format("idempotent(~w)  FAIL~n", [L])
    ).

:- test_idempotent([a,b,c]).
:- test_idempotent([]).
:- my_flatten([a,[b,[c]]], F), test_idempotent(F).

:- halt.
