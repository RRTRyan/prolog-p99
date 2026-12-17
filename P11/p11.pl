% P11: Modified run-length encoding.
% Uses encode/2 from P10 (load ../P04/p04.pl, ../P09/p09.pl, ../P10/p10.pl first).
% Elements without duplicates are copied; runs of length >= 2 become [N,E].
% Counts are Peano naturals.

encode_modified(L1, L2) :- encode(L1, L), modify(L, L2).

modify([], []).
modify([[s(0),X]|Ys], [X|Zs]) :- modify(Ys, Zs).
modify([[s(s(N)),X]|Ys], [[s(s(N)),X]|Zs]) :- modify(Ys, Zs).

% Specification predicate: code(R) holds when every element of R is a
% pair [s(N),X] with N a natural number (a count of at least 1).
code([]).
code([[s(N),_X]|R]) :- nat(N), code(R).

% nat/1 from the LPTP library (lib/nat/nat), for standalone testing.
nat(0).
nat(s(X)) :- nat(X).
