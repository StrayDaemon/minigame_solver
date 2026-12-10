:- module(tictactoe, [play_tictactoe/0, best_move/3, winner/2]).

:- use_module(console).
:- use_module(library(lists)).
:- use_module(library(aggregate)).

other(x, o).
other(o, x).

line(1,2,3).
line(4,5,6).
line(7,8,9).
line(1,4,7).
line(2,5,8).
line(3,6,9).
line(1,5,9).
line(3,5,7).

winner(Board, Mark) :-
    line(A, B, C),
    nth1(A, Board, Mark), Mark \== empty,
    nth1(B, Board, Mark), nth1(C, Board, Mark), !.

move(Board, Mark, Position, Next) :-
    nth1(Position, Board, empty, Rest),
    nth1(Position, Next, Mark, Rest).

% Scores are relative to the player to move. Negating the opponent's
% best score implements minimax. Cache scores for repeated positions.
:- table score/3.

score(Board, _, Score) :-
    winner(Board, _), !,
    include(==(empty), Board, Free),
    length(Free, Count),
    Score is -1 - Count.
score(Board, _, 0) :- \+ memberchk(empty, Board), !.
score(Board, Mark, Score) :-
    aggregate_all(max(Value), move_score(Board, Mark, _, Value), Score).

move_score(Board, Mark, Position, Value) :-
    move(Board, Mark, Position, Next),
    other(Mark, Opponent),
    score(Next, Opponent, Reply),
    Value is -Reply.

best_move(Board, Mark, Position) :-
    \+ winner(Board, _),
    score(Board, Mark, Best),
    member(Position, [5,1,3,7,9,2,4,6,8]),
    move_score(Board, Mark, Position, Best), !.

play_tictactoe :-
    nl, writeln('== Tic-Tac-Toe AI =='),
    prompt_line('Play as X (first) or O (second), or q for the main menu: ', Choice),
    (   memberchk(Choice, [eof, "q"])
    ->  true
    ;   memberchk(Choice-Human, ["x"-x, "o"-o])
    ->  length(Board, 9), maplist(=(empty), Board),
        writeln('Choose an empty square by its number. Enter q to leave the game.'),
        turn(Board, x, Human)
    ;   writeln('Enter X, O, or q.'), play_tictactoe
    ).

turn(Board, Mark, Human) :-
    print_board(Board),
    (   winner(Board, Winner)
    ->  ( Winner == Human -> writeln('You win!') ; writeln('AI wins.') )
    ;   \+ memberchk(empty, Board)
    ->  writeln('Draw.')
    ;   Mark == Human
    ->  ( human_move(Board, Mark, Next) -> other(Mark, AI), turn(Next, AI, Human) ; true )
    ;   best_move(Board, Mark, Position),
        format('AI chooses ~d.~n', [Position]),
        move(Board, Mark, Position, Next),
        turn(Next, Human, Human)
    ).

human_move(Board, Mark, Next) :-
    prompt_line('Your move (1-9): ', Line),
    \+ memberchk(Line, [eof, "q"]),
    (   string_chars(Line, [Digit]), char_code(Digit, Code), between(49, 57, Code),
        Position is Code - 48, move(Board, Mark, Position, Next)
    ->  true
    ;   writeln('Choose an empty square numbered 1-9.'), human_move(Board, Mark, Next)
    ).

print_board(Board) :-
    nl, maplist(square_label, Board, [1,2,3,4,5,6,7,8,9], [A,B,C,D,E,F,G,H,I]),
    format(' ~w | ~w | ~w~n---+---+---~n ~w | ~w | ~w~n---+---+---~n ~w | ~w | ~w~n~n',
           [A,B,C,D,E,F,G,H,I]).

square_label(empty, N, N).
square_label(x, _, 'X').
square_label(o, _, 'O').
