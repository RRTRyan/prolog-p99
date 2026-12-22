SND3 = ("(ex [n0,p,q]: ?e = [?n0,?p,?q] & succeeds ?a @=< ?n0 & succeeds ?n0 @=< ?b &\n"
        "    succeeds big_even(?n0) & succeeds plus(?p,?q,?n0) &\n"
        "    succeeds is_prime(?p) & succeeds is_prime(?q))")
SND4 = SND3[:-1] + " &\n    succeeds ?lim @< ?p)"
GOLD = ("(all m: succeeds ?a @=< ?m & succeeds ?m @=< ?b & succeeds big_even(?m) =>\n"
        "    (ex [c,d]: succeeds plus(?c,?d,?m) & succeeds is_prime(?c) & succeeds is_prime(?d)))")
TRIPLES = lambda L: "(all e: succeeds member(?e,%s) => (ex [n0,p,q]: ?e = [?n0,?p,?q]))" % L
ADISJ = ("succeeds ?limit @< ?p & ?l = [[?n,?p,?q]|?l1] \\/\n"
         "     fails ?limit @< ?p & ?l = ?l1")
ASOUND = lambda L0, L: ("all e: succeeds member(?e,%s) =>\n"
   "    succeeds member(?e,%s) & (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?limit @< ?p0)") % (L, L0)
ACOMP = lambda L0, L: ("all [n0,p0,q0]: succeeds member([?n0,?p0,?q0],%s) & succeeds ?limit @< ?p0 =>\n"
   "    succeeds member([?n0,?p0,?q0],%s)") % (L0, L)

out.append(r"""
%% ============================================================
%% Part C. goldbach_list/3
%% ============================================================

:- theorem(goldbach_list:sound,
all [a,b,l]: succeeds goldbach_list(?a,?b,?l) =>
  (all e: succeeds member(?e,?l) =>
   %s),
assume(succeeds goldbach_list(?a,?b,?l),
 [def succeeds goldbach_list(?a,?b,?l) by completion,
  exist(r, succeeds range(?a,?b,?r) & succeeds gb_evens(?r,?l),
   [%s by lemma(gb_evens:sound),
    assume(succeeds member(?e,?l),
     [%s,
      exist([n0,p,q],
       ?e = [?n0,?p,?q] & succeeds member(?n0,?r) & succeeds big_even(?n0) &
       succeeds plus(?p,?q,?n0) & succeeds is_prime(?p) & succeeds is_prime(?q),
       [succeeds member(?n0,?r) <=> succeeds ?a @=< ?n0 & succeeds ?n0 @=< ?b
         by theorem(range:member),
        succeeds ?a @=< ?n0 & succeeds ?n0 @=< ?b],
       %s)],
     %s)],
   all e: succeeds member(?e,?l) =>
   %s)],
 all e: succeeds member(?e,?l) =>
 %s)
).
""" % (SND3, SOUND("?r","?l"), SOUNDB("?r"), SND3, SND3, SND3, SND3))

out.append(r"""
:- theorem(goldbach_list:complete,
all [a,b,l,m,g]: succeeds goldbach_list(?a,?b,?l) & succeeds ?a @=< ?m & succeeds ?m @=< ?b &
  succeeds big_even(?m) & succeeds goldbach(?m,?g) => succeeds member([?m|?g],?l),
assume(succeeds goldbach_list(?a,?b,?l) & succeeds ?a @=< ?m & succeeds ?m @=< ?b &
  succeeds big_even(?m) & succeeds goldbach(?m,?g),
 [def succeeds goldbach_list(?a,?b,?l) by completion,
  exist(r, succeeds range(?a,?b,?r) & succeeds gb_evens(?r,?l),
   [succeeds member(?m,?r) <=> succeeds ?a @=< ?m & succeeds ?m @=< ?b
     by theorem(range:member),
    succeeds ?a @=< ?m & succeeds ?m @=< ?b,
    succeeds member(?m,?r),
    %s by lemma(gb_evens:complete),
    succeeds member([?m|?g],?l)],
   succeeds member([?m|?g],?l))],
 succeeds member([?m|?g],?l))
).

:- lemma(goldbach_list:types,
all [a,b,l]: succeeds goldbach_list(?a,?b,?l) => succeeds list(?l) & gr(?l),
assume(succeeds goldbach_list(?a,?b,?l),
 [def succeeds goldbach_list(?a,?b,?l) by completion,
  exist(r, succeeds range(?a,?b,?r) & succeeds gb_evens(?r,?l),
   [succeeds list(?l) by lemma(gb_evens:types),
    gr(?r) by lemma(range:ground),
    gr(?l) by lemma(gb_evens:ground)],
   succeeds list(?l) & gr(?l))],
 succeeds list(?l) & gr(?l))
).

:- theorem(goldbach_list:termination,
all [a,b,l]: succeeds nat(?a) & succeeds nat(?b) => terminates goldbach_list(?a,?b,?l),
assume(succeeds nat(?a) & succeeds nat(?b),
 [terminates range(?a,?b,?r) by lemma(range:termination),
  assume(succeeds range(?a,?b,?r),
   [succeeds nat(?a) & succeeds list(?r) & succeeds ?a @=< ?b by lemma(range:types),
    %s by lemma(range:nat),
    terminates gb_evens(?r,?l) by lemma(gb_evens:termination)],
   terminates gb_evens(?r,?l)),
  terminates (range(?a,?b,?r) & gb_evens(?r,?l)),
  all r: terminates (range(?a,?b,?r) & gb_evens(?r,?l)),
  terminates goldbach_list(?a,?b,?l) by completion],
 terminates goldbach_list(?a,?b,?l))
).

%% Existence, provided Goldbach's conjecture holds on the range.
:- theorem(goldbach_list:existence,
all [a,b]: succeeds nat(?b) & succeeds ?a @=< ?b &
  %s => (ex l: succeeds goldbach_list(?a,?b,?l)),
assume(succeeds nat(?b) & succeeds ?a @=< ?b & %s,
 [ex r: succeeds range(?a,?b,?r) by theorem(range:existence),
  exist(r, succeeds range(?a,?b,?r),
   [succeeds nat(?a) & succeeds list(?r) & succeeds ?a @=< ?b by lemma(range:types),
    %s by lemma(range:nat),
    assume(succeeds member(?m,?r) & succeeds big_even(?m),
     [succeeds member(?m,?r) <=> succeeds ?a @=< ?m & succeeds ?m @=< ?b
       by theorem(range:member),
      succeeds ?a @=< ?m & succeeds ?m @=< ?b,
      succeeds nat(?m),
      ex [c,d]: succeeds plus(?c,?d,?m) & succeeds is_prime(?c) & succeeds is_prime(?d),
      exist([c,d], succeeds plus(?c,?d,?m) & succeeds is_prime(?c) & succeeds is_prime(?d),
       ex g: succeeds goldbach(?m,?g) by theorem(goldbach:complete),
       ex g: succeeds goldbach(?m,?g))],
     ex g: succeeds goldbach(?m,?g)),
    ex l: succeeds gb_evens(?r,?l) by lemma(gb_evens:existence),
    exist(l, succeeds gb_evens(?r,?l),
     [succeeds goldbach_list(?a,?b,?l), ex l: succeeds goldbach_list(?a,?b,?l)],
     ex l: succeeds goldbach_list(?a,?b,?l))],
   ex l: succeeds goldbach_list(?a,?b,?l))],
 ex l: succeeds goldbach_list(?a,?b,?l))
).

:- theorem(goldbach_list:uniqueness,
all [a,b,l1,l2]: succeeds goldbach_list(?a,?b,?l1) & succeeds goldbach_list(?a,?b,?l2) =>
  ?l1 = ?l2,
assume(succeeds goldbach_list(?a,?b,?l1) & succeeds goldbach_list(?a,?b,?l2),
 [def succeeds goldbach_list(?a,?b,?l1) by completion,
  def succeeds goldbach_list(?a,?b,?l2) by completion,
  exist(r1, succeeds range(?a,?b,?r1) & succeeds gb_evens(?r1,?l1),
   exist(r2, succeeds range(?a,?b,?r2) & succeeds gb_evens(?r2,?l2),
    [?r1 = ?r2 by lemma(range:uniqueness),
     succeeds gb_evens(?r1,?l2),
     ?l1 = ?l2 by lemma(gb_evens:uniqueness)],
    ?l1 = ?l2),
   ?l1 = ?l2)],
 ?l1 = ?l2)
).
""" % (COMP("?r","?l"), NATS, GOLD, GOLD, NATS))

out.append(r"""
%% ============================================================
%% Part D. above/3 and goldbach_list/4
%% ============================================================

:- lemma(above:sound,
all [l0,limit,l]: succeeds above(?l0,?limit,?l) => (%s),
induction(
 [all [l0,limit,l]: succeeds above(?l0,?limit,?l) => (%s)],
 [step([limit], [],
   assume(succeeds member(?e,[]), [def succeeds member(?e,[]) by completion, ff],
    succeeds member(?e,[]) & (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?limit @< ?p0)),
   %s),
  step([n,p,q,es,limit,l,l1],
   [%s, %s, succeeds above(?es,?limit,?l1)],
   assume(succeeds member(?e,?l),
    cases(
     succeeds ?limit @< ?p & ?l = [[?n,?p,?q]|?l1],
     [succeeds member(?e,[[?n,?p,?q]|?l1]),
      def succeeds member(?e,[[?n,?p,?q]|?l1]) by completion,
      cases(
       ?e = [?n,?p,?q],
       [succeeds member([?n,?p,?q],[[?n,?p,?q]|?es]),
        succeeds member(?e,[[?n,?p,?q]|?es]),
        ?e = [?n,?p,?q] & succeeds ?limit @< ?p],
       succeeds member(?e,?l1),
       [succeeds member(?e,?es) & (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?limit @< ?p0),
        succeeds member(?e,[[?n,?p,?q]|?es])],
       succeeds member(?e,[[?n,?p,?q]|?es]) &
       (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?limit @< ?p0))],
     fails ?limit @< ?p & ?l = ?l1,
     [succeeds member(?e,?l1),
      succeeds member(?e,?es) & (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?limit @< ?p0),
      succeeds member(?e,[[?n,?p,?q]|?es])],
     succeeds member(?e,[[?n,?p,?q]|?es]) &
     (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?limit @< ?p0)),
    succeeds member(?e,[[?n,?p,?q]|?es]) &
    (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?limit @< ?p0)),
   %s)])
).
""" % (ASOUND("?l0","?l"), ASOUND("?l0","?l"), ASOUND("[]","[]"),
       ASOUND("?es","?l1"), ADISJ, ASOUND("[[?n,?p,?q]|?es]","?l")))

out.append(r"""
:- lemma(above:complete,
all [l0,limit,l]: succeeds above(?l0,?limit,?l) => (%s),
induction(
 [all [l0,limit,l]: succeeds above(?l0,?limit,?l) => (%s)],
 [step([limit], [],
   assume(succeeds member([?n0,?p0,?q0],[]) & succeeds ?limit @< ?p0,
    [def succeeds member([?n0,?p0,?q0],[]) by completion, ff],
    succeeds member([?n0,?p0,?q0],[])),
   %s),
  step([n,p,q,es,limit,l,l1],
   [%s, %s, succeeds above(?es,?limit,?l1)],
   assume(succeeds member([?n0,?p0,?q0],[[?n,?p,?q]|?es]) & succeeds ?limit @< ?p0,
    [def succeeds member([?n0,?p0,?q0],[[?n,?p,?q]|?es]) by completion,
     cases(
      ?n0 = ?n & ?p0 = ?p & ?q0 = ?q,
      cases(
       succeeds ?limit @< ?p & ?l = [[?n,?p,?q]|?l1],
       [succeeds member([?n,?p,?q],[[?n,?p,?q]|?l1]), succeeds member([?n0,?p0,?q0],?l)],
       fails ?limit @< ?p & ?l = ?l1,
       [succeeds ?limit @< ?p, ff],
       succeeds member([?n0,?p0,?q0],?l)),
      succeeds member([?n0,?p0,?q0],?es),
      [succeeds member([?n0,?p0,?q0],?l1),
       cases(
        succeeds ?limit @< ?p & ?l = [[?n,?p,?q]|?l1],
        [succeeds member([?n0,?p0,?q0],[[?n,?p,?q]|?l1]), succeeds member([?n0,?p0,?q0],?l)],
        fails ?limit @< ?p & ?l = ?l1,
        succeeds member([?n0,?p0,?q0],?l),
        succeeds member([?n0,?p0,?q0],?l))],
      succeeds member([?n0,?p0,?q0],?l))],
    succeeds member([?n0,?p0,?q0],?l)),
   %s)])
).
""" % (ACOMP("?l0","?l"), ACOMP("?l0","?l"), ACOMP("[]","[]"),
       ACOMP("?es","?l1"), ADISJ, ACOMP("[[?n,?p,?q]|?es]","?l")))

out.append(r"""
:- lemma(above:termination,
all [l0,limit,l]: succeeds list(?l0) & gr(?l0) & succeeds nat(?limit) =>
  terminates above(?l0,?limit,?l),
[induction(
  [all l0: succeeds list(?l0) => gr(?l0) & succeeds nat(?limit) =>
    (all l: terminates above(?l0,?limit,?l))],
  [step([], [],
    assume(gr([]) & succeeds nat(?limit), terminates above([],?limit,?l) by completion,
     all l: terminates above([],?limit,?l)),
    gr([]) & succeeds nat(?limit) => (all l: terminates above([],?limit,?l))),
   step([y,es],
    [gr(?es) & succeeds nat(?limit) => (all l: terminates above(?es,?limit,?l)),
     succeeds list(?es)],
    assume(gr([?y|?es]) & succeeds nat(?limit),
     [gr(?y), gr(?es),
      all l: terminates above(?es,?limit,?l),
      gr(?limit) by lemma(nat:ground),
      assume(?y = [?n,?p,?q],
       [gr([?n,?p,?q]), gr(?p),
        terminates ?limit @< ?p by lemma(less:termination:1),
        terminates (?limit @< ?p & ?l = [[?n,?p,?q]|?l1]),
        terminates (~ ?limit @< ?p & ?l = ?l1),
        terminates above(?es,?limit,?l1),
        terminates ((?limit @< ?p & ?l = [[?n,?p,?q]|?l1] \/ ~ ?limit @< ?p & ?l = ?l1) &
                    above(?es,?limit,?l1))],
       terminates ((?limit @< ?p & ?l = [[?n,?p,?q]|?l1] \/ ~ ?limit @< ?p & ?l = ?l1) &
                   above(?es,?limit,?l1))),
      all [n,p,q,l1]: ?y = [?n,?p,?q] =>
       terminates ((?limit @< ?p & ?l = [[?n,?p,?q]|?l1] \/ ~ ?limit @< ?p & ?l = ?l1) &
                   above(?es,?limit,?l1)),
      terminates above([?y|?es],?limit,?l) by completion],
     all l: terminates above([?y|?es],?limit,?l)),
    gr([?y|?es]) & succeeds nat(?limit) => (all l: terminates above([?y|?es],?limit,?l)))]),
 assume(succeeds list(?l0) & gr(?l0) & succeeds nat(?limit),
  [gr(?l0) & succeeds nat(?limit) => (all l: terminates above(?l0,?limit,?l)),
   terminates above(?l0,?limit,?l)],
  terminates above(?l0,?limit,?l))]
).

:- lemma(above:existence,
all [l0,limit]: succeeds list(?l0) & %s & succeeds nat(?limit) =>
  (ex l: succeeds above(?l0,?limit,?l)),
[induction(
  [all l0: succeeds list(?l0) => %s & succeeds nat(?limit) =>
    (ex l: succeeds above(?l0,?limit,?l))],
  [step([], [],
    assume(%s & succeeds nat(?limit),
     [succeeds above([],?limit,[]), ex l: succeeds above([],?limit,?l)],
     ex l: succeeds above([],?limit,?l)),
    %s & succeeds nat(?limit) => (ex l: succeeds above([],?limit,?l))),
   step([y,es],
    [%s & succeeds nat(?limit) => (ex l: succeeds above(?es,?limit,?l)),
     succeeds list(?es)],
    assume(%s & succeeds nat(?limit),
     [assume(succeeds member(?e,?es),
       [succeeds member(?e,[?y|?es]), ex [n0,p,q]: ?e = [?n0,?p,?q]],
       ex [n0,p,q]: ?e = [?n0,?p,?q]),
      ex l: succeeds above(?es,?limit,?l),
      succeeds member(?y,[?y|?es]),
      ex [n0,p,q]: ?y = [?n0,?p,?q],
      exist([n0,p,q], ?y = [?n0,?p,?q],
       exist(l1, succeeds above(?es,?limit,?l1),
        [terminates ?limit @< ?p by lemma(less:termination:1),
         succeeds ?limit @< ?p \/ fails ?limit @< ?p,
         cases(
          succeeds ?limit @< ?p,
          [[[?n0,?p,?q]|?l1] = [[?n0,?p,?q]|?l1],
           succeeds above([[?n0,?p,?q]|?es],?limit,[[?n0,?p,?q]|?l1]) by sld,
           succeeds above([?y|?es],?limit,[[?n0,?p,?q]|?l1]),
           ex l: succeeds above([?y|?es],?limit,?l)],
          fails ?limit @< ?p,
          [?l1 = ?l1,
           succeeds above([[?n0,?p,?q]|?es],?limit,?l1) by sld,
           succeeds above([?y|?es],?limit,?l1),
           ex l: succeeds above([?y|?es],?limit,?l)],
          ex l: succeeds above([?y|?es],?limit,?l))],
        ex l: succeeds above([?y|?es],?limit,?l)),
       ex l: succeeds above([?y|?es],?limit,?l))],
     ex l: succeeds above([?y|?es],?limit,?l)),
    %s & succeeds nat(?limit) => (ex l: succeeds above([?y|?es],?limit,?l)))]),
 assume(succeeds list(?l0) & %s & succeeds nat(?limit),
  [%s & succeeds nat(?limit) => (ex l: succeeds above(?l0,?limit,?l)),
   ex l: succeeds above(?l0,?limit,?l)],
  ex l: succeeds above(?l0,?limit,?l))]
).

:- lemma(above:uniqueness,
all [l0,limit,l1,l2]: succeeds above(?l0,?limit,?l1) & succeeds above(?l0,?limit,?l2) =>
  ?l1 = ?l2,
[induction(
  [all [l0,limit,l1]: succeeds above(?l0,?limit,?l1) =>
    (all l2: succeeds above(?l0,?limit,?l2) => ?l1 = ?l2)],
  [step([limit], [],
    assume(succeeds above([],?limit,?l2),
     [def succeeds above([],?limit,?l2) by completion], [] = ?l2),
    all l2: succeeds above([],?limit,?l2) => [] = ?l2),
   step([n,p,q,es,limit,l,l1],
    [all l2: succeeds above(?es,?limit,?l2) => ?l1 = ?l2, %s,
     succeeds above(?es,?limit,?l1)],
    assume(succeeds above([[?n,?p,?q]|?es],?limit,?l2),
     [def succeeds above([[?n,?p,?q]|?es],?limit,?l2) by completion,
      exist(l3,
       (succeeds ?limit @< ?p & ?l2 = [[?n,?p,?q]|?l3] \/
        fails ?limit @< ?p & ?l2 = ?l3) & succeeds above(?es,?limit,?l3),
       [?l1 = ?l3,
        cases(
         succeeds ?limit @< ?p & ?l = [[?n,?p,?q]|?l1],
         cases(
          succeeds ?limit @< ?p & ?l2 = [[?n,?p,?q]|?l3], ?l = ?l2,
          fails ?limit @< ?p & ?l2 = ?l3, [ff], ?l = ?l2),
         fails ?limit @< ?p & ?l = ?l1,
         cases(
          succeeds ?limit @< ?p & ?l2 = [[?n,?p,?q]|?l3], [ff],
          fails ?limit @< ?p & ?l2 = ?l3, ?l = ?l2, ?l = ?l2),
         ?l = ?l2)],
       ?l = ?l2)],
     ?l = ?l2),
    all l2: succeeds above([[?n,?p,?q]|?es],?limit,?l2) => ?l = ?l2)]),
 assume(succeeds above(?l0,?limit,?l1) & succeeds above(?l0,?limit,?l2),
  [all l2: succeeds above(?l0,?limit,?l2) => ?l1 = ?l2, ?l1 = ?l2], ?l1 = ?l2)]
).
""" % ((TRIPLES("?l0"),)*2 + (TRIPLES("[]"),)*2 + (TRIPLES("?es"),) +
       (TRIPLES("[?y|?es]"),)*2 + (TRIPLES("?l0"),)*2 + (ADISJ,)))

out.append(r"""
:- theorem(goldbach_list4:sound,
all [a,b,lim,l]: succeeds goldbach_list(?a,?b,?lim,?l) =>
  (all e: succeeds member(?e,?l) =>
   %s),
assume(succeeds goldbach_list(?a,?b,?lim,?l),
 [def succeeds goldbach_list(?a,?b,?lim,?l) by completion,
  exist(l0, succeeds goldbach_list(?a,?b,?l0) & succeeds above(?l0,?lim,?l),
   [assume(succeeds member(?e,?l),
     [all e: succeeds member(?e,?l) =>
       succeeds member(?e,?l0) & (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?lim @< ?p0)
       by lemma(above:sound),
      succeeds member(?e,?l0) & (ex [n0,p0,q0]: ?e = [?n0,?p0,?q0] & succeeds ?lim @< ?p0),
      all e: succeeds member(?e,?l0) =>
      %s by theorem(goldbach_list:sound),
      %s,
      exist([n0,p,q],
       ?e = [?n0,?p,?q] & succeeds ?a @=< ?n0 & succeeds ?n0 @=< ?b &
       succeeds big_even(?n0) & succeeds plus(?p,?q,?n0) &
       succeeds is_prime(?p) & succeeds is_prime(?q),
       exist([n1,p0,q0], ?e = [?n1,?p0,?q0] & succeeds ?lim @< ?p0,
        [?p = ?p0, succeeds ?lim @< ?p],
        %s),
       %s)],
     %s)],
   all e: succeeds member(?e,?l) =>
   %s)],
 all e: succeeds member(?e,?l) =>
 %s)
).

:- theorem(goldbach_list4:complete,
all [a,b,lim,l,m,p,q]: succeeds goldbach_list(?a,?b,?lim,?l) & succeeds ?a @=< ?m &
  succeeds ?m @=< ?b & succeeds big_even(?m) & succeeds goldbach(?m,[?p,?q]) &
  succeeds ?lim @< ?p => succeeds member([?m,?p,?q],?l),
assume(succeeds goldbach_list(?a,?b,?lim,?l) & succeeds ?a @=< ?m &
  succeeds ?m @=< ?b & succeeds big_even(?m) & succeeds goldbach(?m,[?p,?q]) &
  succeeds ?lim @< ?p,
 [def succeeds goldbach_list(?a,?b,?lim,?l) by completion,
  exist(l0, succeeds goldbach_list(?a,?b,?l0) & succeeds above(?l0,?lim,?l),
   [succeeds member([?m,?p,?q],?l0) by theorem(goldbach_list:complete),
    all [n0,p0,q0]: succeeds member([?n0,?p0,?q0],?l0) & succeeds ?lim @< ?p0 =>
     succeeds member([?n0,?p0,?q0],?l) by lemma(above:complete),
    succeeds member([?m,?p,?q],?l)],
   succeeds member([?m,?p,?q],?l))],
 succeeds member([?m,?p,?q],?l))
).

:- theorem(goldbach_list4:termination,
all [a,b,lim,l]: succeeds nat(?a) & succeeds nat(?b) & succeeds nat(?lim) =>
  terminates goldbach_list(?a,?b,?lim,?l),
assume(succeeds nat(?a) & succeeds nat(?b) & succeeds nat(?lim),
 [terminates goldbach_list(?a,?b,?l0) by theorem(goldbach_list:termination),
  assume(succeeds goldbach_list(?a,?b,?l0),
   [succeeds list(?l0) & gr(?l0) by lemma(goldbach_list:types),
    terminates above(?l0,?lim,?l) by lemma(above:termination)],
   terminates above(?l0,?lim,?l)),
  terminates (goldbach_list(?a,?b,?l0) & above(?l0,?lim,?l)),
  all l0: terminates (goldbach_list(?a,?b,?l0) & above(?l0,?lim,?l)),
  terminates goldbach_list(?a,?b,?lim,?l) by completion],
 terminates goldbach_list(?a,?b,?lim,?l))
).

:- theorem(goldbach_list4:existence,
all [a,b,lim]: succeeds nat(?b) & succeeds ?a @=< ?b & succeeds nat(?lim) &
  %s => (ex l: succeeds goldbach_list(?a,?b,?lim,?l)),
assume(succeeds nat(?b) & succeeds ?a @=< ?b & succeeds nat(?lim) & %s,
 [ex l0: succeeds goldbach_list(?a,?b,?l0) by theorem(goldbach_list:existence),
  exist(l0, succeeds goldbach_list(?a,?b,?l0),
   [succeeds list(?l0) & gr(?l0) by lemma(goldbach_list:types),
    all e: succeeds member(?e,?l0) =>
    %s by theorem(goldbach_list:sound),
    assume(succeeds member(?e,?l0),
     [%s,
      exist([n0,p,q],
       ?e = [?n0,?p,?q] & succeeds ?a @=< ?n0 & succeeds ?n0 @=< ?b &
       succeeds big_even(?n0) & succeeds plus(?p,?q,?n0) &
       succeeds is_prime(?p) & succeeds is_prime(?q),
       ex [n0,p,q]: ?e = [?n0,?p,?q],
       ex [n0,p,q]: ?e = [?n0,?p,?q])],
     ex [n0,p,q]: ?e = [?n0,?p,?q]),
    ex l: succeeds above(?l0,?lim,?l) by lemma(above:existence),
    exist(l, succeeds above(?l0,?lim,?l),
     [succeeds goldbach_list(?a,?b,?lim,?l), ex l: succeeds goldbach_list(?a,?b,?lim,?l)],
     ex l: succeeds goldbach_list(?a,?b,?lim,?l))],
   ex l: succeeds goldbach_list(?a,?b,?lim,?l))],
 ex l: succeeds goldbach_list(?a,?b,?lim,?l))
).

:- theorem(goldbach_list4:uniqueness,
all [a,b,lim,l1,l2]: succeeds goldbach_list(?a,?b,?lim,?l1) &
  succeeds goldbach_list(?a,?b,?lim,?l2) => ?l1 = ?l2,
assume(succeeds goldbach_list(?a,?b,?lim,?l1) & succeeds goldbach_list(?a,?b,?lim,?l2),
 [def succeeds goldbach_list(?a,?b,?lim,?l1) by completion,
  def succeeds goldbach_list(?a,?b,?lim,?l2) by completion,
  exist(k1, succeeds goldbach_list(?a,?b,?k1) & succeeds above(?k1,?lim,?l1),
   exist(k2, succeeds goldbach_list(?a,?b,?k2) & succeeds above(?k2,?lim,?l2),
    [?k1 = ?k2 by theorem(goldbach_list:uniqueness),
     succeeds above(?k1,?lim,?l2),
     ?l1 = ?l2 by lemma(above:uniqueness)],
    ?l1 = ?l2),
   ?l1 = ?l2)],
 ?l1 = ?l2)
).
""" % (SND4, SND3, SND3, SND4, SND4, SND4, SND4, SND4,
       GOLD, GOLD, SND3, SND3))
