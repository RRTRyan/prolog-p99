:- set_prolog_flag(occurs_check,true).
:- [p97].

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

peano_row([], []).
peano_row([N|Ns], [P|Ps]) :-
    to_peano(N, P),
    peano_row(Ns, Ps).

peano_grid([], []).
peano_grid([R|Rs], [P|Ps]) :-
    peano_row(R, P),
    peano_grid(Rs, Ps).

puzzle([
 [0,0,4,8,0,0,0,1,7],
 [6,7,0,9,0,0,0,0,0],
 [5,0,8,0,3,0,0,0,4],
 [3,0,0,7,4,0,1,0,0],
 [0,6,9,0,0,0,7,8,0],
 [0,0,1,0,6,9,0,0,5],
 [1,0,0,0,8,0,3,0,6],
 [0,0,0,0,0,6,0,9,1],
 [2,4,0,0,0,1,5,0,0]]).

solution([
 [9,3,4,8,2,5,6,1,7],
 [6,7,2,9,1,4,8,5,3],
 [5,1,8,6,3,7,9,2,4],
 [3,2,5,7,4,8,1,6,9],
 [4,6,9,1,5,3,7,8,2],
 [7,8,1,2,6,9,4,3,5],
 [1,9,7,5,8,2,3,4,6],
 [8,5,3,4,7,6,2,9,1],
 [2,4,6,3,9,1,5,7,8]]).

:- check('occurs check is on', \+ (X = s(X))).

% Finite tables
:- check('digit 0', digit(0)).
:- check('digit 9', (to_peano(9,N), digit(N))).
:- check('digit 10 fails', (to_peano(10,N), \+ digit(N))).
:- check('next_band 0->1', next_band(0,s(0))).
:- check('next_band 2->0', (to_peano(2,N), next_band(N,0))).
:- check('box_cols first triple',
         box_cols(0,0,s(0),s(s(0)))).
:- check('box_cols last triple',
         (to_peano(8,J), to_peano(6,A), to_peano(7,B), to_peano(8,C),
          box_cols(J,A,B,C))).

% Indexed lookup
:- check('cell_at first',
         (to_peano(1,One), cell_at(0,[One,s(0)],One))).
:- check('cell_at third',
         (to_peano(2,Two), to_peano(3,Three),
          cell_at(Two,[s(0),Two,Three],Three))).

% Solver
:- check('sudoku solves statement puzzle',
         (puzzle(P), peano_grid(P,PP), sudoku(PP,_))).
:- check('sudoku matches published solution',
         (puzzle(P), solution(S),
          peano_grid(P,PP), peano_grid(S,SS),
          sudoku(PP,SS))).
:- check('solution passes validator',
         (solution(S), peano_grid(S,SS), digits(D), valid_board(D,SS))).
:- check('solution preserves clues',
         (puzzle(P), solution(S),
          peano_grid(P,PP), peano_grid(S,SS), agrees(PP,SS))).
:- check('altered board fails validator',
         (solution(S),
          S = [[_|R1]|Rest],
          Bad = [[3|R1]|Rest],
          peano_grid(Bad,BB),
          digits(D),
          \+ valid_board(D,BB))).

% Structural helpers
:- check('transpose nine rows',
         (solution(S), peano_grid(S,SS),
          transpose(SS,Cols), length(Cols,9))).
:- check('boxes nine groups',
         (solution(S), peano_grid(S,SS),
          boxes(SS,Bs), length(Bs,9))).

:- halt.
