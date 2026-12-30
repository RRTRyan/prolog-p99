:- set_prolog_flag(occurs_check,true).
:- [p02].

% --- basic functionality ---
test_lbo(L, Expected) :-
    (   last_but_one(X, L), X = Expected
    ->  format("last_but_one(~w) = ~w  OK~n", [L, Expected])
    ;   format("last_but_one(~w) = ~w  FAIL~n", [L, Expected])
    ).

test_lbo_fail(L) :-
    (   \+ last_but_one(_, L)
    ->  format("last_but_one(~w) fails  OK~n", [L])
    ;   format("last_but_one(~w) should fail  FAIL~n", [L])
    ).

:- test_lbo([a,b], a).
:- test_lbo([a,b,c], b).
:- test_lbo([a,b,c,d], c).
:- test_lbo([1,2,3,4,5], 4).
:- test_lbo([x,y,z], y).
:- test_lbo_fail([]).
:- test_lbo_fail([a]).

% --- types: success implies a proper list ---
test_types(L) :-
    (   last_but_one(_, L), is_list(L)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([a,b]).
:- test_types([a,b,c]).
:- test_types([1,2,3,4]).

% --- groundness: ground list => ground result ---
test_ground(L) :-
    (   last_but_one(X, L), ground(X)
    ->  format("ground(~w)  OK~n", [L])
    ;   format("ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).
:- test_ground([a,b,c]).
:- test_ground([1,2,3]).

% --- membership: result is a member of the list ---
test_member(L) :-
    (   last_but_one(X, L), member(X, L)
    ->  format("member(~w)  OK~n", [L])
    ;   format("member(~w)  FAIL~n", [L])
    ).

:- test_member([a,b]).
:- test_member([a,b,c]).
:- test_member([1,2,3,4]).

% --- uniqueness: exactly one answer ---
test_unique(L) :-
    findall(X, last_but_one(X, L), Xs),
    (   length(Xs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Xs])
    ).

:- test_unique([a,b]).
:- test_unique([a,b,c]).
:- test_unique([a,b,c,d,e]).

% --- existence: every list with at least two elements has an answer ---
test_existence(L) :-
    (   last_but_one(_, L)
    ->  format("existence(~w)  OK~n", [L])
    ;   format("existence(~w)  FAIL~n", [L])
    ).

:- test_existence([a,b]).
:- test_existence([a,b,c]).
:- test_existence([a,b,c,d]).

% --- append characterization forward: L = P ++ [X,Y] ---
test_append_fwd(L) :-
    (   last_but_one(X, L),
        append(P, [X,Y], L)
    ->  format("append_fwd(~w, ~w, ~w)  OK~n", [L, P, [X,Y]])
    ;   format("append_fwd(~w)  FAIL~n", [L])
    ).

:- test_append_fwd([a,b]).
:- test_append_fwd([a,b,c,d]).
:- test_append_fwd([1,2,3,4,5]).

% --- append characterization converse ---
test_append_bwd(P, X, Y) :-
    append(P, [X,Y], L),
    (   last_but_one(X2, L), X2 = X
    ->  format("append_bwd(~w ++ [~w,~w])  OK~n", [P, X, Y])
    ;   format("append_bwd(~w ++ [~w,~w])  FAIL~n", [P, X, Y])
    ).

:- test_append_bwd([], a, b).
:- test_append_bwd([p], a, b).
:- test_append_bwd([p,q,r], a, b).

:- halt.
