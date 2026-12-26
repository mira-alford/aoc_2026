:- use_module(library(dcg/basics)).
:- use_module(library(clpfd)).


parse(Seed, Start, Length) -->
    "Seed:",
    whites,
    string(Seed),
    blanks,
    "Password start:",
    whites,
    integer(Start),
    blanks,
    "Password length:",
    whites,
    integer(Length),
    blanks,
    call(eos),
    !.

step(I,S,Lb,Ub) :-
    S  is round(sqrt(2 * I + 1) - 1),
    Lb is S * (S+1) / 2,
    Ub is (S+1) * (S+2) / 2.

copies(I, J) :-
    step(I, S, Lb, Ub),
    D  is I - Lb,
    J  is 2 * S - D.


copies_seed(I, J, Threshold) :-
    copies(I, J),
    J < Threshold.

copies_seed(I, K, Threshold) :-
    copies(I, J_),
    J_ >= Threshold,
    J is J_ - Threshold,
    copies_seed(J, K, Threshold).


extract(Seed, Start, 0, []).
extract(Seed, Start, Size, [C|Phrase]) :-
    length(Seed, T),
    Start >= T,
    Start0 is Start - T,
    copies_seed(Start0, Ci, T),
    nth0(Ci, Seed, C),
    Start1 is Start + 1,
    Size1  is Size - 1,
    once(extract(Seed, Start1, Size1, Phrase)).


day8(Part, Result) :-
    member(Part, [part1, part2]),
    % File = "test_input",
    File = "./inputs/day8",
    once(phrase_from_file(parse(Seed, Start, Length), File, [])),
    (  (Part = part1 -> S is Start - 1)
    ;  (Part = part2 -> S is Start - 1 + 100000000000000)
    ),
    extract(Seed, S, Length, R),
    string_chars(Result, R).
