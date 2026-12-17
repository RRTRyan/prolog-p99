:- set_prolog_flag(occurs_check,true).
:- [p08].

% --- Test compress: basic functionality ---
test_comp(L, Expected) :-
    (   compress(L, Z), Z == Expected
    ->  format("compress(~w) = ~w  OK~n", [L, Expected])
    ;   format("compress(~w) = ~w  FAIL~n", [L, Expected])
    ).

test_comp_fail(L, Z) :-
    (   \+ compress(L, Z)
    ->  format("compress(~w,~w) fails  OK~n", [L, Z])
    ;   format("compress(~w,~w) should fail  FAIL~n", [L, Z])
    ).

:- test_comp([a,a,a,a,b,c,c,a,a,d,e,e,e,e], [a,b,c,a,d,e]).
:- test_comp([], []).
:- test_comp([a], [a]).
:- test_comp([a,a,a], [a]).
:- test_comp([a,b,c], [a,b,c]).
:- test_comp([[x],[x],[y]], [[x],[y]]).
:- test_comp_fail([a,a,b], [a,a,b]).
:- test_comp_fail([a,b,a], [a,b]).

% --- Test types: both arguments are lists ---
test_types(L) :-
    (   compress(L, Z), is_list(L), is_list(Z)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([a,a,b]).
:- test_types([]).

% --- Test ground: ground input gives ground output ---
test_ground(L) :-
    (   compress(L, Z), ground(Z)
    ->  format("ground(~w)  OK~n", [L])
    ;   format("ground(~w)  FAIL~n", [L])
    ).

:- test_ground([a,a,b,b,c]).

% --- Test head: the output starts with the first element ---
test_head(L) :-
    L = [X|_],
    (   compress(L, [Y|_]), X == Y
    ->  format("head(~w)  OK~n", [L])
    ;   format("head(~w)  FAIL~n", [L])
    ).

:- test_head([b,b,a]).
:- test_head([q]).

% --- Test uniqueness: exactly one answer on ground input ---
test_unique(L) :-
    findall(Z, compress(L, Z), Zs),
    (   length(Zs, 1)
    ->  format("unique(~w)  OK~n", [L])
    ;   format("unique(~w)  FAIL (got ~w)~n", [L, Zs])
    ).

:- test_unique([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_unique([a,b]).
:- test_unique([]).

% --- Test correctness: the result has no consecutive duplicates ---
test_compressed(L) :-
    (   compress(L, Z), compressed(Z)
    ->  format("compressed(~w)  OK~n", [L])
    ;   format("compressed(~w)  FAIL~n", [L])
    ).

:- test_compressed([a,a,a,a,b,c,c,a,a,d,e,e,e,e]).
:- test_compressed([x,x]).

% --- Test same elements: member(E,Z) <=> member(E,L) ---
test_members(L) :-
    compress(L, Z),
    (   forall(member(E, L), memberchk(E, Z)),
        forall(member(E, Z), memberchk(E, L))
    ->  format("members(~w)  OK~n", [L])
    ;   format("members(~w)  FAIL~n", [L])
    ).

:- test_members([a,a,b,c,c,a]).
:- test_members([]).

% --- Test fixed point: a compressed list is unchanged ---
test_fixpoint(L) :-
    (   compressed(L), compress(L, Z), Z == L
    ->  format("fixpoint(~w)  OK~n", [L])
    ;   format("fixpoint(~w)  FAIL~n", [L])
    ).

:- test_fixpoint([a,b,a,c]).
:- test_fixpoint([]).
:- compress([a,a,b,b,a], Z), test_fixpoint(Z).

% --- Test compressed/1 rejects lists with adjacent duplicates ---
test_not_compressed(L) :-
    (   \+ compressed(L)
    ->  format("not compressed(~w)  OK~n", [L])
    ;   format("not compressed(~w)  FAIL~n", [L])
    ).

:- test_not_compressed([a,b,b]).

:- halt.
