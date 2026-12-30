:- set_prolog_flag(occurs_check,true).
:- [p06].

% --- palindrome successes ---
test_pal(L) :-
    (   palindrome(L)
    ->  format("palindrome(~w)  OK~n", [L])
    ;   format("palindrome(~w) should succeed  FAIL~n", [L])
    ).

test_not_pal(L) :-
    (   \+ palindrome(L)
    ->  format("not_palindrome(~w)  OK~n", [L])
    ;   format("palindrome(~w) should fail  FAIL~n", [L])
    ).

:- test_pal([]).
:- test_pal([a]).
:- test_pal([a,a]).
:- test_pal([x,a,m,a,x]).
:- test_pal([1,2,3,2,1]).
:- test_not_pal([a,b]).
:- test_not_pal([a,b,c]).
:- test_not_pal([1,2,3]).

% --- types: success implies a proper list ---
test_types(L) :-
    (   palindrome(L), is_list(L)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([]).
:- test_types([a,b,a]).

% --- determinism: a palindrome is its own unique reverse ---
test_det(L) :-
    (   palindrome(L),
        findall(R, my_reverse(L, R), Rs),
        Rs = [L]
    ->  format("deterministic(~w)  OK~n", [L])
    ;   format("deterministic(~w)  FAIL~n", [L])
    ).

:- test_det([]).
:- test_det([a]).
:- test_det([a,b,b,a]).
:- test_det([x,a,m,a,x]).

% --- reverse equivalence at runtime ---
test_rev_equiv(L) :-
    reverse(L, R),
    (   (palindrome(L), R = L ; \+ palindrome(L), R \= L)
    ->  format("rev_equiv(~w)  OK~n", [L])
    ;   format("rev_equiv(~w)  FAIL~n", [L])
    ).

:- test_rev_equiv([a,b,a]).
:- test_rev_equiv([a,b,c]).
:- test_rev_equiv([]).

% --- base facts: every singleton is a palindrome ---
test_singleton(X) :-
    (   palindrome([X])
    ->  format("singleton(~w)  OK~n", [X])
    ;   format("singleton(~w)  FAIL~n", [X])
    ).

:- test_singleton(a).
:- test_singleton(42).

:- halt.
