:- set_prolog_flag(occurs_check,true).
:- ['../P05/p05'].   % my_reverse/2, used by palindrome/1
:- [p06].

% --- Test palindrome: basic functionality ---
test_pal(L) :-
    (   palindrome(L)
    ->  format("palindrome(~w)  OK~n", [L])
    ;   format("palindrome(~w)  FAIL~n", [L])
    ).

test_not_pal(L) :-
    (   \+ palindrome(L)
    ->  format("not palindrome(~w)  OK~n", [L])
    ;   format("not palindrome(~w)  FAIL~n", [L])
    ).

:- test_pal([x,a,m,a,x]).
:- test_pal([]).
:- test_pal([a]).
:- test_pal([a,b,b,a]).
:- test_pal([[a,b],c,[a,b]]).
:- test_not_pal([a,b]).
:- test_not_pal([a,b,c]).
:- test_not_pal([x,a,m,a,y]).

% --- Test characterization: palindrome(L) <=> reverse(L) == L ---
test_char(L) :-
    reverse(L, R),
    (   (palindrome(L) -> P = yes ; P = no),
        (R == L -> Q = yes ; Q = no),
        P == Q
    ->  format("characterization(~w)  OK~n", [L])
    ;   format("characterization(~w)  FAIL~n", [L])
    ).

:- test_char([a,b,a]).
:- test_char([a,b,c]).
:- test_char([]).

% --- Test types: palindrome(L) => list(L) ---
test_types(L) :-
    (   palindrome(L), is_list(L)
    ->  format("types(~w)  OK~n", [L])
    ;   format("types(~w)  FAIL~n", [L])
    ).

:- test_types([r,a,c,e,c,a,r]).

% --- Test construction: L ++ rev(L) and L ++ [X|rev(L)] ---
test_even(L) :-
    reverse(L, R), append(L, R, P),
    (   palindrome(P)
    ->  format("even(~w) -> ~w  OK~n", [L, P])
    ;   format("even(~w) -> ~w  FAIL~n", [L, P])
    ).

test_odd(X, L) :-
    reverse(L, R), append(L, [X|R], P),
    (   palindrome(P)
    ->  format("odd(~w,~w) -> ~w  OK~n", [X, L, P])
    ;   format("odd(~w,~w) -> ~w  FAIL~n", [X, L, P])
    ).

:- test_even([a,b,c]).
:- test_even([]).
:- test_odd(m, [x,a]).
:- test_odd(z, []).

:- halt.
