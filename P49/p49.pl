% P49: Gray code. Bits are zero and one; a code word is a list of bits;
% a Gray code is a list of code words.

gray(0, [[]]).
gray(s(N), C) :-
    gray(N, C1),
    gray_next(C1, C, []).

% gray_next(Ws, C, Tail): C is the reflection of Ws: the words of Ws
% prefixed by zero in order, followed by the reversed words prefixed by
% one. Tail is the open end of the difference list.
gray_next([], C, C).
gray_next([W|Ws], [[zero|W]|Low], Tail) :-
    gray_next(Ws, Low, [[one|W]|Tail]).
