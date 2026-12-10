:- use_module(library(plunit)).
:- use_module(sudoku).
:- use_module(tictactoe).

:- begin_tests(sudoku).

test(example_has_one_solution) :-
    example_grid(Puzzle),
    findall(Grid, solve_grid(Puzzle, Grid), [Solution]),
    Solution = [[5,3,4,6,7,8,9,1,2]|_],
    last(Solution, [3,4,5,2,8,6,1,7,9]).

test(box_conflict, [fail]) :-
    example_grid([First,[6,_|Tail]|Rows]),
    solve_grid([First,[6,5|Tail]|Rows], _).

test(ambiguous) :-
    length(Blank, 9), maplist(=(0), Blank),
    length(Puzzle, 9), maplist(=(Blank), Puzzle),
    once(findnsols(2, Grid, solve_grid(Puzzle, Grid), [A,B])),
    A \== B.

test(mixed_blanks_and_spaces) :-
    parse_row("5 3 . . 7 0 0 0 0", [5,3,0,0,7,0,0,0,0]).
test(short_row, [fail]) :- parse_row(".3.", _).
test(invalid_character, [fail]) :- parse_row("1234x6789", _).

test(player_can_fill_then_erase) :-
    sudoku:warmup_grid(Start),
    sudoku:apply_move(Start, Start, 1, 3, 4, moved(Next)),
    Next = [[5,3,4|_]|_],
    sudoku:apply_move(Start, Next, 1, 3, 0, moved(Start)).

test(clue_is_locked) :-
    sudoku:warmup_grid(Start),
    sudoku:apply_move(Start, Start, 1, 1, 0, error(_)).

test(rejects_wrong_digit) :-
    sudoku:warmup_grid(Start),
    sudoku:apply_move(Start, Start, 1, 3, 5, error(_)).

test(accepts_alternative_solution_for_custom_grid) :-
    sudoku:warmup_grid(Start),
    once(solve_grid(Start, Solution)),
    maplist(maplist(remove_one_two), Solution, Puzzle),
    sudoku:apply_move(Puzzle, Puzzle, 1, 8, 2, moved(_)),
    sudoku:apply_move(Puzzle, Puzzle, 1, 8, 1, moved(_)).

remove_one_two(N, Blank) :- ( memberchk(N, [1,2]) -> Blank = 0 ; Blank = N ).

:- end_tests(sudoku).

:- begin_tests(tictactoe).

test(takes_win) :-
    best_move([x,x,empty,o,o,empty,empty,empty,empty], x, Move), Move == 3.
test(blocks_loss) :-
    best_move([x,x,empty,empty,o,empty,empty,empty,empty], o, Move), Move == 3.
test(stops_after_win, [fail]) :-
    best_move([x,o,empty,x,o,empty,x,empty,empty], o, _).

% Follow the AI's chosen move and branch over every legal human reply.
test(ai_cannot_lose, [forall(member(AI, [x,o]))]) :-
    length(Board, 9), maplist(=(empty), Board),
    safe_game(Board, x, AI).

safe_game(Board, Turn, AI) :-
    (   winner(Board, Winner) -> Winner == AI
    ;   \+ memberchk(empty, Board) -> true
    ;   tictactoe:other(Turn, NextTurn),
        (   Turn == AI
        ->  best_move(Board, Turn, Position),
            tictactoe:move(Board, Turn, Position, Next),
            safe_game(Next, NextTurn, AI)
        ;   forall(tictactoe:move(Board, Turn, _, Next), safe_game(Next, NextTurn, AI))
        )
    ).

:- end_tests(tictactoe).
