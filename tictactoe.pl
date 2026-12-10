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

play_tictactoe :- choose_side(none).

choose_side(Message) :-
    new_screen, ink(accent, '== Tic-Tac-Toe AI =='), nl,
    notice(Message),
    prompt_line('Play as X (first) or O (second), or q for the main menu: ', Choice),
    (   memberchk(Choice, [eof, "q"])
    ->  true
    ;   memberchk(Choice-Human, ["x"-x, "o"-o])
    ->  length(Board, 9), maplist(=(empty), Board),
        turn(Board, x, Human, none)
    ;   choose_side('Enter X, O, or q.')
    ).

turn(Board, Mark, Human, Message) :-
    (   Mark \== Human, \+ winner(Board, _), memberchk(empty, Board)
    ->  best_move(Board, Mark, Position),
        move(Board, Mark, Position, Next),
        format(string(Reply), 'AI chooses ~d.', [Position]),
        turn(Next, Human, Human, ai(Reply))
    ;   new_screen,
        writeln('Choose an empty square by its number. Enter q to leave the game.'),
        other(Human, Computer),
        upcase_atom(Human, HumanLabel), upcase_atom(Computer, ComputerLabel),
        write('Key:  '), ink(accent, HumanLabel), write(' you    '),
        ink(computer, ComputerLabel), writeln(' computer    1-9 open square'),
        print_board(Board, Human), notice(Message),
        (   winner(Board, Winner)
        ->  ( Winner == Human -> result_line('You win!') ; result_line('AI wins.') ), continue_screen
        ;   \+ memberchk(empty, Board) -> result_line('Draw.'), continue_screen
        ;   human_move(Board, Human)
        )
    ).

human_move(Board, Mark) :-
    prompt_line('Your move (1-9): ', Line),
    (   memberchk(Line, [eof, "q"]) -> true
    ;   string_chars(Line, [Digit]), char_code(Digit, Code), between(49, 57, Code),
        Position is Code - 48, move(Board, Mark, Position, Next)
    ->  other(Mark, AI), turn(Next, AI, Mark, none)
    ;   turn(Board, Mark, Mark, 'Choose an empty square numbered 1-9.')
    ).

print_board(Board, Human) :-
    nl,
    forall(nth1(Position, Board, Mark),
           ( write(' '), print_square(Mark, Human, Position),
             ( Position == 9 -> nl
             ; 0 =:= Position mod 3 -> nl, writeln('---+---+---')
             ; write(' |') ) )), nl.

print_square(empty, _, Position) :- !, write(Position).
print_square(Mark, Human, _) :-
    upcase_atom(Mark, Label),
    ( Mark == Human -> ink(accent, Label) ; ink(computer, Label) ).
