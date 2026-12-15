:- use_module(library(clpfd)).
:- use_module(library(readutil)).
:- use_module(library(dcg/basics)).
:- use_module(library(pcre)).

% Parsing:

:- dynamic wire/2.
:- dynamic light/1.


list(_, [Adj]) --> number(Adj).

list(N, [Adj|Adjs]) -->
    number(Adj),
    ",",
    list(N, Adjs).


lines -->
    (call(eos)),
    !.

lines -->
    number(N),
    "-",
    list(N,Adjs),
    "\n",
% add wires:
    {forall(member(Adj, Adjs), assertz(wire(N,Adj)))},
    lines.


load(File) :-
    retractall(wire(_,_)),
    retractall(light(_)),
    once(phrase_from_file(lines, File, [])),
    forall(adj(A,B), (light(A) -> true ; assertz(light(A)))).

% Adjacency Rule:

adj(A,B) :-
    wire(A,B)
            ; wire(B,A).

% adj(A,empty(e,A)) :- edge(A).
% adj(A,empty(c1,A)) :- corner(A).
% adj(A,empty(c2,A)) :- corner(A).


% pad_adj(A,B)                    :- adj(A,B).
% pad_adj(empty(_,A), empty(_,B)) :- adj(A,B).

neighbours(N,Count) :-
    aggregate_all(set(A), adj(N,A), S),
    length(S,Count).

corner(N) :- neighbours(N,2).

edge(N) :- neighbours(N,3).

% pad_adj(A,empty(corner,A,0))                 :- corner(A).
% pad_adj(A,empty(corner,A,0))                 :- corner(A).
% pad_adj(A,empty(corner,A,1))                 :- corner(A).
% pad_adj(A,empty(corner,A,1))                 :- corner(A).
% pad_adj(A,empty(edge,A,0))                   :- edge(A).
% pad_adj(A,empty(edge,A,0))                   :- edge(A).
% pad_adj(empty(corner,A,0),empty(corner,A,1)) :- corner(A).
% pad_adj(empty(corner,A,0),empty(corner,A,1)) :- corner(A).
% pad_adj(empty(),B) :-
% pad_adj(empty(),B) :-

%     .
%     .

% square(A,B,C,D) :-
% square(A,B,C,D) :-
%     adj(A,B),
%     adj(A,B),
%     adj(B,C),
%     adj(B,C),
%     adj(C,D),
%     adj(C,D),
%     adj(D,A),
%     adj(D,A),
%     A \= C,
%     A \= C,
%     B \= D.
%     B \= D.

% step(Prev,Mid,Next) :-
% step(Prev,Mid,Next) :-
%     square(Prev,A,Mid,B),
%     square(Prev,A,Mid,B),
%     square(Mid,C,Next,D),
%     square(Mid,C,Next,D),
%     C\=A,
%     C\=A,
%     C\=B,
%     C\=B,
%     D\=A,
%     D\=A,
%     D\=B.
%     D\=B.

% dims(N) :-
% dims(N) :-
%     aggregate_all(count, light(_), Count),
%     aggregate_all(count, light(_), Count),
%     N * N #= Count,
%     N * N #= Count,
%     N     #>= 0.
%     N     #>= 0.

% line(Fst,Snd,L,Line) :-
% line(Fst,Snd,L,Line) :-
%     \+ step(Fst,Snd,_),
%     \+ step(Fst,Snd,_),
%     append([Snd,Fst],L,Line),
%     append([Snd,Fst],L,Line),
%     write(Line).
%     write(Line).

% line(Fst,Snd,L,Line) :-
% line(Fst,Snd,L,Line) :-
%     step(Fst,Snd,Next),
%     step(Fst,Snd,Next),
%     line(Snd,Next,[Fst|L],Line).
%     line(Snd,Next,[Fst|L],Line).

% part1(Result) :-
% part1(Result) :-
%     dims(Dims),
%     dims(Dims),
%     once(corner(Corner)),
%     once(corner(Corner)),
%     square(Corner,_,Next,_),
%     square(Corner,_,Next,_),
%     once(line(Corner,Next,[],Line)),
%     once(line(Corner,Next,[],Line)),
%     M is (Dims - 1) // 2,
%     M is (Dims - 1) // 2,
%     nth0(M,Line,Result). :-
%     nth0(M,Line,Result).

% dynamic coord/3.

all_different([]).
all_different([X|Xs]) :-
    maplist(dif(X), Xs),
    all_different(Xs).


line(Fst, Snd, Thrd) :- neighbourhood([_,[Fst,Snd,Thrd],_]).

edge_helper(A,B) :-
    adj(A,B),
    (  edge(A)
    ;  edge(B)
    ).


square([[UL,UR],[BL,BR]]) :-
    adj(UL,UR),
    adj(UR,BR),
    adj(BR,BL),
    adj(BL,UL),
    UL \= BR,
    UR \= BL.

square([[A,none],[none,none]]) :- corner(A).
square([[none,A],[none,none]]) :- corner(A).
square([[none,none],[A,none]]) :- corner(A).
square([[none,none],[none,A]]) :- corner(A).
square([[none,none],[A,B]]) :- edge_helper(A,B).
square([[A,B],[none,none]]) :- edge_helper(A,B).
square([[none,A],[none,B]]) :- edge_helper(A,B).
square([[A,none],[B,none]]) :- edge_helper(A,B).

% none_rows([R0,_,R2]) :-
%     include(member(none),[R0,R2],NRows),
%     length(NRows,N),
%     N < 2.

% none_cols(Rows) :-
%     transpose(Rows,T),
%     none_cols(T).

neighbours_set(N,Ns) :-
    Goal = (square([[A,B],[C,D]]), S = [A,B,C,D], member(N,S), member(O,S), O \= N),
    aggregate_all(set(O), Goal, Ns).

neighbourhood(M) :-
    M    = [[UL,UM,UR],[ML,MM,MR],[BL,BM,BR]],
    MM \= none,
    square([[UL,UM],[ML,MM]]),
    square([[UM,UR],[MM,MR]]),
    square([[ML,MM],[BL,BM]]),
    square([[MM,MR],[BM,BR]]),
    neighbours_set(MM,Neighbours),
    forall(member(Neighbour,Neighbours), member(Neighbour,[UL,UM,UR,ML,MR,BL,BM,BR])),
    include(dif(none),[UL,UM,UR,ML,MM,MR,BL,BM,BR],Inc),
    all_different(Inc).

    % forall(member(Neighbour,[UL,UM,UR,ML,MR,BL,BM,BR]), member(Neighbour,Neighbours)),

path(Pattern, Fst, Snd, L, Line) :-
    \+ call(Pattern, Fst, Snd, Thrd),
    append([Snd,Fst],L,Line).

path(Pattern, Fst, Snd, L, Line) :-
    call(Pattern, Fst, Snd, Thrd),           % Pull out the next one.
    path(Pattern, Snd, Thrd, [Fst|L], Line).

% axis(Fst,Snd,L,L) :-
%     adj(Fst,Snd),
%     adj(Snd,Thrd),
%     \+ (
%         adj(Fst,Bad),
%         adj(Bad,Thrd)
%     ).

% axis(Fst,Snd,L,Line) :-
%     adj(Fst,Snd),
%     adj(Snd,Thrd),
%     \+ (
%         adj(Fst,Bad),
%         adj(Bad,Thrd)
%     ),
%     axis(Fst,Snd,[Thrd|L],Line).

% % fill_x(A, B, N, Y) :-
% %     writeln(A),
% %     corner(B),
% %     !,
% %     assertz(coord(A,N,Y)),
% %     assertz(coord(A,N+1,Y)).

% % fill_x(A, B, N, Y) :-
% %     \+ corner(B),
% %     adj(B,C),
% %     A \= C,
% %     (  edge(C)
% %     ;  corner(C)
% %     ),
% %     writeln(A),
% %     M is N + 1,
% %     write(A,N,Y),
% %     !,
% %     fill_x(B, C, M, Y).


% % fill_y(A,B,N) :-
% %     corner(B),
% %     !,
% %     square(A,B,C,D),
% %     fill_x(A,D,0,N),
% %     fill_x(B,C,0,N+1).

% % fill_y(A,B,N) :-
% %     writeln("y:"-   N),
% %     \+ corner(B),
% %     adj(B,C),
% %     A \= C,
% %     (  edge(C)
% %     ;  corner(C)
% %     ),
% %     writeln("Here"- [A,B,C]),
% %     M is N + 1,
% %     square(A,B,C,D),
% %     !,
% %     fill_x(A,D,0,N),
% %     fill_y(B,C,M).


% % gen_coordinates(Corner,A,B) :-
% %     once(corner(Corner)),
% %     adj(Corner,A),
% %     adj(Corner,B),
% %     A > B,
% %     !,
% %    fill_y(Corner,A,0).

day6(Part, Result) :-
    member(Part, [part1, part2]),
    load("./test_input"),
    (Part=part1 -> once(part1(Result))).
