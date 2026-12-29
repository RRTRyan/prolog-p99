:- set_prolog_flag(occurs_check,true).
:- [p91].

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

from_peano(0, 0).
from_peano(s(P), N) :-
    from_peano(P, N1),
    N is N1 + 1.

:- check('occurs check is on', \+ (X = s(X))).

% one_apart/2 and two_apart/2
:- check('one_apart forward', one_apart(0, s(0))).
:- check('one_apart backward', one_apart(s(0), 0)).
:- check('one_apart rejects equal', \+ one_apart(0, 0)).
:- check('one_apart rejects two apart', \+ one_apart(0, s(s(0)))).
:- check('two_apart forward', two_apart(0, s(s(0)))).
:- check('two_apart backward', two_apart(s(s(0)), 0)).
:- check('two_apart rejects one apart', \+ two_apart(0, s(0))).

% on_board/2
:- check('on_board corner 1/1 on 3x3',
         (to_peano(3, N), to_peano(1, One),
          on_board(N, One/One))).
:- check('on_board far corner 3/3 on 3x3',
         (to_peano(3, N), on_board(N, N/N))).
:- check('on_board rejects coordinate 0',
         (to_peano(3, N), \+ on_board(N, 0/s(0)))).
:- check('on_board rejects coordinate N+1',
         (to_peano(3, N), to_peano(4, Four),
          \+ on_board(N, Four/s(0)))).

% knight_step/4 and jump/3
:- check('knight_step one-two',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          knight_step(One, One, Two, Three))).
:- check('knight_step two-one',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          knight_step(One, One, Three, Two))).
:- check('knight_step rejects one-one',
         (to_peano(1, One), to_peano(2, Two),
          \+ knight_step(One, One, Two, Two))).
:- check('jump 1/1 to 2/3 on 4x4',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          to_peano(3, Three), jump(N, One/One, Two/Three))).
:- check('jump 1/1 to 3/2 on 4x4',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          to_peano(3, Three), jump(N, One/One, Three/Two))).
:- check('jump rejects straight move',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          \+ jump(N, One/One, One/Two))).
:- check('jump rejects off-board destination',
         (to_peano(3, N), to_peano(1, One), to_peano(2, Two),
          to_peano(4, Four), \+ jump(N, One/One, Two/Four))).
:- check('jump rejects off-board source',
         (to_peano(3, N), to_peano(2, Two), to_peano(3, Three),
          \+ jump(N, 0/0, Two/Three))).

% distinct/1 and adjacent/3
:- check('distinct empty', distinct([])).
:- check('distinct three', distinct([a,b,c])).
:- check('distinct rejects duplicate', \+ distinct([a,b,a])).
:- check('adjacent middle', adjacent([a,b,c], b, c)).
:- check('adjacent first pair', adjacent([a,b,c], a, b)).
:- check('adjacent rejects non-neighbours', \+ adjacent([a,b,c], a, c)).

% jump_chain/2
:- check('jump_chain singleton',
         (to_peano(4, N), to_peano(1, One), jump_chain(N, [One/One]))).
:- check('jump_chain two squares',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          to_peano(3, Three), jump_chain(N, [One/One, Two/Three]))).
:- check('jump_chain three squares',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          to_peano(3, Three), jump_chain(N, [One/One, Two/Three, Three/One]))).
:- check('jump_chain rejects illegal link',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          \+ jump_chain(N, [One/One, One/Two, Two/Two]))).

% range/2, row/3, pairs/3, board/2
:- check('range 0', range(0, [])).
:- check('range 3',
         (to_peano(3, N), to_peano(2, Two), to_peano(1, One),
          range(N, [N, Two, One]))).
:- check('row fixed X',
         (to_peano(1, One), to_peano(2, Two),
          row(One, [Two, One], [One/Two, One/One]))).
:- check('pairs 2x2',
         (to_peano(2, Two), to_peano(1, One),
          pairs([Two, One], [Two, One],
                [Two/Two, Two/One, One/Two, One/One]))).
:- check('board 2x2',
         (to_peano(2, Two), to_peano(1, One),
          board(Two, [Two/Two, Two/One, One/Two, One/One]))).
:- check('board size is N*N',
         (to_peano(3, N), board(N, B), length(B, 9), distinct(B))).

% tour_from/4 and knights_tour/2
:- check('tour_from empty remaining',
         (to_peano(1, One), tour_from(One, [], One/One, []))).
:- check('tour_from one step',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          to_peano(3, Three),
          tour_from(N, [Two/Three], One/One, [Two/Three]))).
:- check('tour_from rejects illegal step',
         (to_peano(4, N), to_peano(1, One), to_peano(2, Two),
          \+ tour_from(N, [One/Two], One/One, [One/Two]))).
:- check('knights_tour 1x1',
         (to_peano(1, One), knights_tour(One, [One/One]))).
:- check('knights_tour 2x2 has no tour',
         (to_peano(2, Two), \+ knights_tour(Two, _))).
:- check('knights_tour 3x3 has no tour',
         (to_peano(3, Three), \+ knights_tour(Three, _))).

% Repeated library predicates used in proofs
:- check('nat 3', (to_peano(3, N), nat(N))).
:- check('plus 1 + 2 = 3',
         (to_peano(1, One), to_peano(2, Two), to_peano(3, Three),
          plus(One, Two, Three))).
:- check('times 2 * 3 = 6',
         (to_peano(2, Two), to_peano(3, Three), to_peano(6, Six),
          times(Two, Three, Six))).
:- check('list proper', list([a,b,c])).
:- check('list rejects improper list', \+ list([a|a])).
:- check('member present', member(b, [a,b,c])).
:- check('member absent', \+ member(d, [a,b,c])).
:- check('append 2 + 1',
         append([a,b], [c], [a,b,c])).
:- check('delete one occurrence',
         delete(b, [a,b,c,b], [a,c,b])).

:- halt.
