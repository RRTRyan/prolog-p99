:- set_prolog_flag(occurs_check,true).
:- [p05].
:- ['../P04/p04'].   % my_length/2, for the my_reverse:my_length link

% --- Test my_reverse: basic functionality ---
test_rev(L, Expected) :-
    (   my_reverse(L, R), R == Expected
    ->  format("my_reverse(~w) = ~w  OK~n", [L, Expected])
    ;   format("my_reverse(~w) = ~w  FAIL~n", [L, Expected])
    ).

test_rev_fail(L, R) :-
    (   \+ my_reverse(L, R)
    ->  format("my_reverse(~w,~w) fails  OK~n", [L, R])
    ;   format("my_reverse(~w,~w) should fail  FAIL~n", [L, R])
    ).

:- test_rev([], []).
:- test_rev([a], [a]).
:- test_rev([a,b,c], [c,b,a]).
:- test_rev([1,2,3,4,5], [5,4,3,2,1]).
:- test_rev([[a,b],c], [c,[a,b]]).
:- test_rev_fail([a,b], [a,b]).
:- test_rev_fail([a,b,c], [c,b]).

% --- Test agreement with the library reverse/2 ---
test_builtin(L) :-
    reverse(L, R0),
    (   my_reverse(L, R), R == R0
    ->  format("builtin(~w)  OK~n", [L])
    ;   format("builtin(~w)  FAIL~n", [L])
    ).

:- test_builtin([x,y,z]).
:- test_builtin([]).

% --- Test types: both arguments are lists ---
test_types(L) :-
    (   my_reverse(L, R), is_list(L), is_list(R)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([a,b,c]).
:- test_types([]).

% --- Test ground: ground L1 => ground L2 ---
test_ground(L) :-
    (   my_reverse(L, R), ground(R)
    ->  format("ground(~w)  OK~n", [L])
    ;   format("ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,b,c]).
:- test_ground([1]).

% --- Test uniqueness: exactly one answer ---
test_unique(L) :-
    findall(R, my_reverse(L, R), Rs),
    (   length(Rs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Rs])
    ).

:- test_unique([a,b,c]).
:- test_unique([]).

% --- Test involution: reversing twice gives the original ---
test_involution(L) :-
    (   my_reverse(L, R), my_reverse(R, L2), L2 == L
    ->  format("involution(~w)  OK~n", [L])
    ;   format("involution(~w)  FAIL~n", [L])
    ).

:- test_involution([a,b,c,d]).
:- test_involution([a]).

% --- Test permutation and membership ---
test_member(L) :-
    my_reverse(L, R),
    (   msort(L, S), msort(R, S), forall(member(X, L), member(X, R))
    ->  format("permutation_member(~w)  OK~n", [L])
    ;   format("permutation_member(~w)  FAIL~n", [L])
    ).

:- test_member([c,a,b,a]).
:- test_member([1,2,3]).

% --- Test link with P04: same my_length ---
test_length(L) :-
    my_reverse(L, R),
    (   my_length(L, N), my_length(R, N)
    ->  format("my_length(~w)  OK~n", [L])
    ;   format("my_length(~w)  FAIL~n", [L])
    ).

:- test_length([a,b,c]).
:- test_length([]).

:- halt.
