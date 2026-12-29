% P96: Syntax checker for identifiers.
%
% identifier(Str): Str is a list of character atoms forming a legal
% identifier.  An identifier starts with a letter and continues with
% letters, digits, or single underscores that are followed by a letter
% or digit.  Thus it may not be empty, may not start or end with an
% underscore, and may not contain two consecutive underscores.

identifier([L|Ls]) :-
    letter(L),
    ident_tail(ok, Ls).

% ident_tail(State, Str): Str is a valid continuation.  State is ok when
% the previous character was not an underscore, and need when an underscore
% has just been read and must be followed by a letter or digit.
ident_tail(State, []) :-
    State = ok.
ident_tail(State, [C|Cs]) :-
    State = ok,
    letter(C),
    ident_tail(ok, Cs).
ident_tail(State, [C|Cs]) :-
    State = ok,
    digit(C),
    ident_tail(ok, Cs).
ident_tail(State, ['_'|Cs]) :-
    State = ok,
    ident_tail(need, Cs).
ident_tail(State, [C|Cs]) :-
    State = need,
    letter(C),
    ident_tail(ok, Cs).
ident_tail(State, [C|Cs]) :-
    State = need,
    digit(C),
    ident_tail(ok, Cs).

% letter(C): C is an English letter, upper or lower case.
letter(a).
letter(b).
letter(c).
letter(d).
letter(e).
letter(f).
letter(g).
letter(h).
letter(i).
letter(j).
letter(k).
letter(l).
letter(m).
letter(n).
letter(o).
letter(p).
letter(q).
letter(r).
letter(s).
letter(t).
letter(u).
letter(v).
letter(w).
letter(x).
letter(y).
letter(z).
letter('A').
letter('B').
letter('C').
letter('D').
letter('E').
letter('F').
letter('G').
letter('H').
letter('I').
letter('J').
letter('K').
letter('L').
letter('M').
letter('N').
letter('O').
letter('P').
letter('Q').
letter('R').
letter('S').
letter('T').
letter('U').
letter('V').
letter('W').
letter('X').
letter('Y').
letter('Z').

% digit(C): C is a decimal digit character.
digit('0').
digit('1').
digit('2').
digit('3').
digit('4').
digit('5').
digit('6').
digit('7').
digit('8').
digit('9').
