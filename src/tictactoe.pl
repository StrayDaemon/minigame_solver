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
    menu_choice('== Tic-Tac-Toe AI ==',
                ["x"-'Play as X (first)', "o"-'Play as O (second)', "0"-'Main menu'], Choice),
    (   Choice == "0" -> true
    ;   atom_string(Human, Choice), length(Board, 9), maplist(=(empty), Board),
        turn(Board, x, Human, 1, none, none)
    ).

turn(Board, Mark, Human, Start, Last, Message) :-
    (   round_result(Board, Human, Result)
    ->  draw_game(Board, Human, Last, Message, none), result_line(Result), continue_screen
    ;   Mark \== Human
    ->  best_move(Board, Mark, Position),
        move(Board, Mark, Position, Next),
        format(string(Reply), 'AI chooses ~d.', [Position]),
        turn(Next, Human, Human, Start, Position, ai(Reply))
    ;   interactive_screen
    ->  pick_cell(3, select, Start, draw_game(Board, Human, Last, Message), Pos, Key),
        ( Key == quit -> true ; place_mark(Board, Human, Pos, Last) )
    ;   draw_game(Board, Human, Last, Message, none), human_move(Board, Human, Last)
    ).

round_result(Board, Human, Result) :-
    ( winner(Board, Winner) -> ( Winner == Human -> Result = 'You win!' ; Result = 'AI wins.' )
    ; \+ memberchk(empty, Board), Result = 'Draw.' ).

draw_game(Board, Human, Last, Message, Cursor) :-
    new_screen,
    ( interactive_screen -> writeln('Arrows move    Enter places your mark    Q leaves')
    ; writeln('Choose an empty square by its number. Enter q to leave the game.') ),
    other(Human, Computer),
    upcase_atom(Human, HumanLabel), upcase_atom(Computer, ComputerLabel),
    write('Key:  '), ink(accent, HumanLabel), write(' you    '),
    ink(computer, ComputerLabel), write(' computer    1-9 open    '),
    ink(accent, '> <'), write(' cursor    '), ink(latest, '[ ]'), writeln(' last move'),
    print_board(Board, Human, Cursor, Last), notice(Message).

human_move(Board, Mark, Last) :-
    prompt_line('Your move (1-9): ', Line),
    (   memberchk(Line, [eof, "q"]) -> true
    ;   string_chars(Line, [Digit]), char_code(Digit, Code), between(49, 57, Code),
        Position is Code - 48
    ->  place_mark(Board, Mark, Position, Last)
    ;   turn(Board, Mark, Mark, none, Last, 'Choose an empty square numbered 1-9.')
    ).

place_mark(Board, Mark, Position, Last) :-
    ( move(Board, Mark, Position, Next)
    -> other(Mark, AI), turn(Next, AI, Mark, Position, Position, none)
    ;  turn(Board, Mark, Mark, Position, Last, 'That square is occupied. Choose an empty square.') ).

print_board(Board, Human, Cursor, Last) :-
    nl,
    forall(nth1(Position, Board, Mark),
           ( square_label(Mark, Human, Position, Role, Text),
             marked_cell(Position, Cursor, Last, Role, Text),
             ( Position == 9 -> nl
             ; 0 =:= Position mod 3 -> nl, writeln('-----+-----+-----')
             ; write('|') ) )), nl.

square_label(empty, _, Position, plain, Position) :- !.
square_label(Mark, Human, _, Role, Label) :-
    upcase_atom(Mark, Label),
    ( Mark == Human -> Role = accent ; Role = computer ).
