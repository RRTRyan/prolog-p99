:- set_prolog_flag(occurs_check,true).
:- [p02].

% --- Test my_last_but_one: basic functionality ---
test_lbo(L, Expected) :-
    (   my_last_but_one(X, L), X == Expected
    ->  format("my_last_but_one(~w) = ~w  OK~n", [L, Expected])
    ;   format("my_last_but_one(~w) = ~w  FAIL~n", [L, Expected])
    ).

test_lbo_fail(L) :-
    (   \+ my_last_but_one(_, L)
    ->  format("my_last_but_one(~w) fails  OK~n", [L])
    ;   format("my_last_but_one(~w) should fail  FAIL~n", [L])
    ).

:- test_lbo([a,b], a).
:- test_lbo([a,b,c], b).
:- test_lbo([a,b,c,d], c).
:- test_lbo([1,2], 1).
:- test_lbo([x,x,y], x).
:- test_lbo_fail([]).
:- test_lbo_fail([a]).

% --- Test types: my_last_but_one(X,L) => list(L) ---
test_types(L) :-
    (   my_last_but_one(_, L), is_list(L)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([a,b]).
:- test_types([a,b,c]).
:- test_types([1,2,3,4,5]).

% --- Test ground: ground L => ground X ---
test_ground(L) :-
    (   my_last_but_one(X, L), ground(X)
    ->  format("ground(~w)  OK~n", [L])
    ;   format("ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).
:- test_ground([a,b,c]).
:- test_ground([1,2,3]).

% --- Test member: my_last_but_one(X,L) => member(X,L) ---
test_member(L) :-
    (   my_last_but_one(X, L), member(X, L)
    ->  format("member(~w)  OK~n", [L])
    ;   format("member(~w)  FAIL~n", [L])
    ).

:- test_member([a,b]).
:- test_member([a,b,c]).
:- test_member([1,2,3,4]).

% --- Test uniqueness: exactly one answer ---
test_unique(L) :-
    findall(X, my_last_but_one(X, L), Xs),
    (   length(Xs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Xs])
    ).

:- test_unique([a,b]).
:- test_unique([a,b,c]).
:- test_unique([a,b,c,d]).

% --- Test existence: lists of length >= 2 always have an answer ---
test_existence(L) :-
    (   my_last_but_one(_, L)
    ->  format("existence(~w)  OK~n", [L])
    ;   format("existence(~w)  FAIL~n", [L])
    ).

:- test_existence([x,y]).
:- test_existence([x,y,z]).
:- test_existence([x,y,z,t]).

% --- Test append characterization: L = L1 ++ [X,W] ---
test_append(L) :-
    (   my_last_but_one(X, L), append(_, [X,_], L)
    ->  format("append(~w)  OK~n", [L])
    ;   format("append(~w)  FAIL~n", [L])
    ).

:- test_append([a,b]).
:- test_append([a,b,c,d]).

% --- Test append converse: append(L1,[X,W],L) => my_last_but_one(X,L) ---
test_append_converse(L1, X, W) :-
    append(L1, [X,W], L),
    (   my_last_but_one(X, L)
    ->  format("append_converse(~w,~w,~w)  OK~n", [L1, X, W])
    ;   format("append_converse(~w,~w,~w)  FAIL~n", [L1, X, W])
    ).

:- test_append_converse([], a, b).
:- test_append_converse([p,q], a, b).

:- halt.
