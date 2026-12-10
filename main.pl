:- use_module(console).
:- use_module(sudoku).
:- use_module(tictactoe).

:- initialization(main, main).

main :- main_menu.

main_menu :-
    menu_choice('Prolog Puzzle Arcade\n\n== Main menu ==',
                ["1"-'Play Sudoku', "2"-'Play Tic-Tac-Toe', "3"-'Sudoku Solver', "0"-'Quit'], Choice),
    (   Choice == "0"
    ->  writeln('Goodbye!')
    ;   (   Choice == "1" -> play_sudoku
        ;   Choice == "2" -> play_tictactoe
        ;   sudoku_menu
        ),
        main_menu
    ).
