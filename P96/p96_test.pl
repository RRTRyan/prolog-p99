:- set_prolog_flag(occurs_check,true).
:- [p96].

check(Name, Goal) :-
    (   call(Goal)
    ->  format("~w  OK~n", [Name])
    ;   format("~w  FAIL~n", [Name])
    ).

:- check('occurs check is on', \+ (X = [a|X])).

% letter/1
:- check('letter lower a', letter(a)).
:- check('letter lower z', letter(z)).
:- check('letter upper A', letter('A')).
:- check('letter upper Z', letter('Z')).
:- check('letter rejects digit', \+ letter('1')).
:- check('letter rejects underscore', \+ letter('_')).
:- check('letter has 52 members',
         (findall(C, letter(C), Cs), length(Cs, 52))).

% digit/1
:- check('digit 0', digit('0')).
:- check('digit 5', digit('5')).
:- check('digit 9', digit('9')).
:- check('digit rejects letter', \+ digit(a)).
:- check('digit rejects underscore', \+ digit('_')).
:- check('digit has 10 members',
         (findall(C, digit(C), Cs), length(Cs, 10))).

% identifier/1 -- accepted identifiers
:- check('single lowercase letter', identifier([a])).
:- check('single uppercase letter', identifier(['Z'])).
:- check('letters only', identifier([a,b,c])).
:- check('mixed-case letters', identifier(['A','b','C'])).
:- check('letters and digits', identifier([a,'1','2',z])).
:- check('underscore between letters', identifier([a,'_',b])).
:- check('underscore before digit', identifier([a,'_','1'])).
:- check('multiple underscores separated', identifier([a,'_',b,'_',c])).
:- check('underscore and digit later', identifier([a,'_',b,'_','2'])).
:- check('long identifier',
         identifier([m,y,'_',i,d,e,n,t,i,f,i,e,r,'_','2'])).

% identifier/1 -- rejected identifiers
:- check('empty rejected', \+ identifier([])).
:- check('leading digit rejected', \+ identifier(['1',a])).
:- check('leading underscore rejected', \+ identifier(['_',a])).
:- check('trailing underscore rejected', \+ identifier([a,'_'])).
:- check('double underscore rejected', \+ identifier([a,'_','_',b])).
:- check('hyphen rejected', \+ identifier([a,'-',b])).
:- check('non-letter first rejected', \+ identifier([a,b,c,'?'])).
:- check('underscore only rejected', \+ identifier(['_'])).

% ident_tail/2
:- check('ok empty tail', ident_tail(ok, [])).
:- check('ok letter tail', ident_tail(ok, [a,b])).
:- check('ok underscore tail', ident_tail(ok, ['_',b])).
:- check('need letter tail', ident_tail(need, [b])).
:- check('need digit tail', ident_tail(need, ['7'])).
:- check('need empty rejected', \+ ident_tail(need, [])).
:- check('need underscore rejected', \+ ident_tail(need, ['_',b])).
:- check('need hyphen rejected', \+ ident_tail(need, ['-',b])).

% Semantic checks: accepted strings are flat lists of character atoms
:- check('accepted identifier is a list of atoms',
         (identifier([a,'_',b,'1']),
          is_list([a,'_',b,'1']))).
:- check('accepted identifier is ground',
         (identifier([a,'_',b,'1']), ground([a,'_',b,'1']))).

:- halt.
