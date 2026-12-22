% P46: Truth tables for logical expressions.
% Truth values are the atoms true and fail.
% Expressions are true, fail, var(V) with V a truth value,
% and(E1,E2), or(E1,E2), nand(E1,E2), nor(E1,E2), xor(E1,E2),
% impl(E1,E2), equ(E1,E2).

truth(true).
truth(fail).

not_t(true, fail).
not_t(fail, true).

and_t(true, true, true).
and_t(true, fail, fail).
and_t(fail, _, fail).

or_t(true, _, true).
or_t(fail, true, true).
or_t(fail, fail, fail).

nand_t(A, B, T) :-
    and_t(A, B, C),
    not_t(C, T).

nor_t(A, B, T) :-
    or_t(A, B, C),
    not_t(C, T).

xor_t(true, fail, true).
xor_t(fail, true, true).
xor_t(true, true, fail).
xor_t(fail, fail, fail).

impl_t(true, fail, fail).
impl_t(true, true, true).
impl_t(fail, true, true).
impl_t(fail, fail, true).

equ_t(true, true, true).
equ_t(fail, fail, true).
equ_t(true, fail, fail).
equ_t(fail, true, fail).

expr(true, true).
expr(fail, fail).
expr(var(V), V) :-
    truth(V).
expr(not(A), T) :-
    expr(A, TA),
    not_t(TA, T).
expr(and(A, B), T) :-
    expr(A, TA),
    expr(B, TB),
    and_t(TA, TB, T).
expr(or(A, B), T) :-
    expr(A, TA),
    expr(B, TB),
    or_t(TA, TB, T).
expr(nand(A, B), T) :-
    expr(A, TA),
    expr(B, TB),
    nand_t(TA, TB, T).
expr(nor(A, B), T) :-
    expr(A, TA),
    expr(B, TB),
    nor_t(TA, TB, T).
expr(xor(A, B), T) :-
    expr(A, TA),
    expr(B, TB),
    xor_t(TA, TB, T).
expr(impl(A, B), T) :-
    expr(A, TA),
    expr(B, TB),
    impl_t(TA, TB, T).
expr(equ(A, B), T) :-
    expr(A, TA),
    expr(B, TB),
    equ_t(TA, TB, T).

and(A, B) :-
    expr(A, true),
    expr(B, true).
or(A, B) :-
    expr(A, TA),
    expr(B, TB),
    or_t(TA, TB, true).
nand(A, B) :-
    expr(A, TA),
    expr(B, TB),
    nand_t(TA, TB, true).
nor(A, B) :-
    expr(A, TA),
    expr(B, TB),
    nor_t(TA, TB, true).
xor(A, B) :-
    expr(A, TA),
    expr(B, TB),
    xor_t(TA, TB, true).
impl(A, B) :-
    expr(A, TA),
    expr(B, TB),
    impl_t(TA, TB, true).
equ(A, B) :-
    expr(A, TA),
    expr(B, TB),
    equ_t(TA, TB, true).

% table(A, B, Expr, T): the row of Expr for the truth values A and B.
% Printing is replaced by the result argument T (project convention).
table(A, B, Expr, T) :-
    truth(A),
    truth(B),
    expr(Expr, T).
