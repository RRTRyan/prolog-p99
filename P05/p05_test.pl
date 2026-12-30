:- set_prolog_flag(occurs_check,true).
:- [p05].

% --- basic functionality ---
test_rev(L, Expected) :-
    (   my_reverse(L, R), R = Expected
    ->  format("my_reverse(~w) = ~w  OK~n", [L, Expected])
    ;   format("my_reverse(~w) = ~w  FAIL~n", [L, Expected])
    ).

:- test_rev([], []).
:- test_rev([a], [a]).
:- test_rev([a,b], [b,a]).
:- test_rev([a,b,c,d], [d,c,b,a]).
:- test_rev([1,2,3], [3,2,1]).

% --- types: both arguments proper lists ---
test_types(L) :-
    (   my_reverse(L, R), is_list(L), is_list(R)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([]).
:- test_types([a,b,c]).

% --- groundness ---
test_ground(L) :-
    (   my_reverse(L, R), ground(R)
    ->  format("ground(~w)  OK~n", [L])
    ;   format("ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b]).
:- test_ground([1,2,3]).

% --- uniqueness: one reverse ---
test_unique(L) :-
    findall(R, my_reverse(L, R), Rs),
    (   Rs = [R], reverse(L, R)
    ->  format("unique(~w) = ~w  OK~n", [L, R])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Rs])
    ).

:- test_unique([]).
:- test_unique([a]).
:- test_unique([a,b,c,d]).

% --- existence ---
test_existence(L) :-
    (   my_reverse(L, _)
    ->  format("existence(~w)  OK~n", [L])
    ;   format("existence(~w)  FAIL~n", [L])
    ).

:- test_existence([]).
:- test_existence([x,y,z]).

% --- involution: reversing twice returns the original ---
test_involution(L) :-
    (   my_reverse(L, R), my_reverse(R, L2), L2 = L
    ->  format("involution(~w)  OK~n", [L])
    ;   format("involution(~w)  FAIL~n", [L])
    ).

:- test_involution([]).
:- test_involution([a]).
:- test_involution([a,b,c,d,e]).

% --- equivalence with SWI reverse/2 ---
test_equiv(L) :-
    reverse(L, R),
    (   my_reverse(L, R2), R2 = R
    ->  format("reverse_equiv(~w)  OK~n", [L])
    ;   format("reverse_equiv(~w)  FAIL~n", [L])
    ).

:- test_equiv([]).
:- test_equiv([a,b,c]).

:- halt.
