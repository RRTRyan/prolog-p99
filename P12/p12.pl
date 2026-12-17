% P12: Decode a run-length encoded list (format of P11).
% Uses decode/2 and replicate/3 from P10
% (load ../P04/p04.pl, ../P09/p09.pl, ../P10/p10.pl, ../P11/p11.pl first).

decode_modified(L1, L2) :- unmodify(L1, L), decode(L, L2).

% unmodify(Z, R): undo P11's modify/2, rebuilding the plain [N,X] code.
unmodify([], []).
unmodify([[s(s(N)),X]|Ys], [[s(s(N)),X]|Zs]) :- unmodify(Ys, Zs).
unmodify([X|Ys], [[s(0),X]|Zs]) :- \+ pair(X), unmodify(Ys, Zs).

% pair(X): X has the shape of a count term [N,E] with N >= 2.
pair([s(s(_N)),_X]).

% Specification predicate: mcode(Z) holds when Z is a well-formed modified
% code: pairs carry a natural count >= 2, other entries are not pairs.
mcode([]).
mcode([[s(s(N)),_X]|R]) :- nat(N), mcode(R).
mcode([X|R]) :- \+ pair(X), mcode(R).
