:- set_prolog_flag(occurs_check,true).
:- [p98].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

to_peano(0, 0).
to_peano(N, s(P)) :-
    N > 0,
    N1 is N - 1,
    to_peano(N1, P).

clue([], []).
clue([N|Ns], [P|Ps]) :-
    to_peano(N, P),
    clue(Ns, Ps).

clues([], []).
clues([C|Cs], [P|Ps]) :-
    clue(C, P),
    clues(Cs, Ps).

:- check('occurs check is on', \+ (X = s(X))).

% Cells and binary rows
:- check('cell on', cell(on)).
:- check('cell off', cell(off)).
:- check('binary row empty', binary_row(0, [])).
:- check('binary row length three has eight choices',
         (to_peano(3,N), findall(R, binary_row(N,R), Rs), length(Rs,8))).
:- check('binary row contains only cells',
         (to_peano(2,N), binary_row(N,[A,B]), cell(A), cell(B))).

% Run lengths
:- check('run lengths 2,1',
         (to_peano(2,Two), to_peano(1,One),
          run_lengths([on,on,off,on], [Two,One]))).
:- check('run lengths empty row', run_lengths([], [])).
:- check('run lengths all off', run_lengths([off,off], [])).
:- check('run lengths all on',
         (to_peano(3,Three), run_lengths([on,on,on], [Three]))).

% Row candidates
:- check('row candidate [2] in width 3 has two placements',
         (to_peano(3,N), to_peano(2,C),
          findall(R, row_candidate(N,[C],R), Rs), length(Rs,2))).
:- check('row candidate rejects too-long run',
         (to_peano(2,N), to_peano(3,C), \+ row_candidate(N,[C],_))).

% Columns
:- check('heads',
         heads([[on,off],[on,on]], [on,on], [[off],[on]])).
:- check('columns',
         columns([[on,off],[on,on]], [[on,on],[off,on]])).
:- check('cols_type', cols_type([[on,off],[on,on]])).
:- check('match_columns',
         (to_peano(2,Two), to_peano(1,One),
          match_columns([[Two],[One]], [[on,on],[on]]))).

% Full puzzle:
% on off on
% off on off
% on on off
:- check('nonogram known solution',
         (to_peano(3,N),
          clues([[1,1],[1],[2]], RC),
          clues([[1,1],[2],[1]], CC),
          nonogram(N,RC,CC,
                   [[on,off,on],[off,on,off],[on,on,off]]))).
:- check('nonogram has exactly one solution for small puzzle',
         (to_peano(3,N),
          clues([[1,1],[1],[2]], RC),
          clues([[1,1],[2],[1]], CC),
          findall(G, nonogram(N,RC,CC,G), Gs), length(Gs,1))).
:- check('nonogram rejects impossible row clue',
         (to_peano(2,N), to_peano(3,C),
          \+ nonogram(N,[[C]],[],_))).

:- halt.
