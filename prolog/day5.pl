:- use_module(library(clpfd)).
:- use_module(library(readutil)).
:- use_module(library(dcg/basics)).
:- use_module(library(pcre)).

% Helpers:

number_digits(Number, [Number]) :- Number in 0..9.

number_digits(Number, [Digit|Digits]) :-
    Digit in 0..9,
    Number #> 9,
    Digit #= Number mod 10,
    N1    #= Number // 10,
    number_digits(N1, Digits).


replace_digits(_,_,[],[]).
replace_digits(X,Y,[In|Ins],[Out|Outs]) :-
    '#==>'(In            #= X, Out #= Y),
    '#==>'(In #\= X, Out #= In),
    replace_digits(X,Y,Ins,Outs).


replace(X,Y,In,Out) :-
    number_digits(In,Ins),
    replace_digits(X,Y,Ins,Outs),
    number_digits(Out,Outs).


change_base(0,_,Y) :- Y #= 0.

change_base(X,B,Y) :-
    Y        #> 0,
    X        #\= 0,
    Q        #= X // B,
    R        #= X rem B,
    Y mod 10 #= R,
    change_base(Q,B,Y//10).

% Parsing:

button(Button) -->
    ("["),
    (  (number(X), ("->"), number(Y), { Button = rep(X,Y)})
    ;  (("/"), number(N),             { Button = div(N)})
    ;  (("oct"),                      { Button = oct})
    ;  (number(N),                    { Button = app(N)})
    ;  (("*"), number(N),             { Button = mul(N)})
    ;  (("bksp"),                     { Button = bksp})
    ),
    ("]").


buttons([]) -->
    (call(eos)),
    !.

buttons([Button|Rem]) -->
    blanks,
    button(Button),
    blanks,
    buttons(Rem).

% Button press definitions (all bidirectional)

press(In, app(N), Out) :-
    N in 0..9,
    Out #= In * 10 + N.

press(In, div(N), Out) :- Out #= In div N.
press(In, mul(N), Out) :- Out #= In * N.
press(In, bksp, Out) :- Out   #= In // 10.
press(In, oct, Out) :- change_base(In,8,Out).
press(In, rep(X,Y), Out) :- once(replace(X,Y,In,Out)).


safe_press(In, Button, Out) :-
    [In,Out] ins 0..9999,
    press(In, Button, Out).

% Paths/Reachability:

:- dynamic seen/1.


reachable(_, A, A, P, P, _).
reachable(Allowed, A, B, P, Path, Seen) :-
% label([B]),
    \+ member(B, Seen),
    % \+ seen(B),
    member(Button, Allowed),
    safe_press(X, Button, B),
    % writeln(X-    Button-B),
    union([B],Seen,Seen1),
%    writeln(Seen- Seen1),
%    assertz(seen(X)),
    reachable(Allowed, A, X, [Button|P], Path, Seen1).


part1(Allowed, Sum) :-
% aggregate_all(set(Out), (length(Sol, L), L < 4, reachable(Allowed,0,Out,[],[],_)), Set),
%    retractall(seen(_)),
    length(Sol, L),
    L = 3,
    reachable(Allowed,0,Out,[],[],Sol, []),
    sum(Set, #=, Sum).

% part2(_, Seen, [], Seen).

% part2(Allowed, Seen, [F|Fs], O) :-
%     aggregate_all(
%         set(Out),
%         (Out in 0..9999, path([_], Allowed, F, Out), not(member(Out,Seen))),
%         Reachable
%     ),
%     union(Reachable, Fs, Fs1),
%     union(Reachable, Seen, Seen1),
%     part2(Allowed, Seen1, Fs1, O).

% helper(Buttons, Out, Res) :-
%     once(phrase_from_file(buttons(Buttons), "./inputs/day5", [])),
%     part2(Buttons, [0], [0], Out),
%     sum(Out, #=, Res).

day5(Part, Sum) :-
    member(Part, [part1, part2]),
    once(phrase_from_file(buttons(Allowed), "./test_input", [])),
    (  (Part = part1 -> part1(Allowed, Sum))
    ;  (Part = part2 -> Result = 0)
    ).

    % This file is a bit of a hot mess unfortunately, ill get back to it...
