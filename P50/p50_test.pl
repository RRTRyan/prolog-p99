:- set_prolog_flag(occurs_check,true).
:- ['../P19/p19'].
:- [p50].

to_peano(0, 0).
to_peano(N, s(P)) :- N > 0, M is N - 1, to_peano(M, P).

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

example(Fs) :-
    to_peano(45,A), to_peano(13,B), to_peano(12,C),
    to_peano(16,D), to_peano(9,E), to_peano(5,F),
    Fs = [fr(a,A),fr(b,B),fr(c,C),fr(d,D),fr(e,E),fr(f,F)].

:- check('huffman example has 6 codes',
         (example(Fs), huffman(Fs,Hs), length(Hs,6))).
:- check('huffman example symbols',
         (example(Fs), huffman(Fs,Hs),
          findall(S, member(hc(S,_), Hs), Ss),
          msort(Ss, Sorted), Sorted == [a,b,c,d,e,f])).
:- check('huffman example shortest code for a',
         (example(Fs), huffman(Fs,Hs), member(hc(a,Ca), Hs), length(Ca,1))).
:- check('huffman example all code lengths',
         (example(Fs), huffman(Fs,Hs),
          findall(hc(S,L), (member(hc(S,C),Hs), length(C,L)), Pairs),
          msort(Pairs, [hc(a,1),hc(b,3),hc(c,3),hc(d,3),hc(e,4),hc(f,4)]))).
:- check('huffman single symbol',
         (huffman([fr(a,s(0))], Hs), Hs == [hc(a,[])])).
:- check('huffman two symbols',
         (huffman([fr(a,s(0)),fr(b,s(0))], Hs), length(Hs,2))).

:- halt.
