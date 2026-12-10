:- module(console, [prompt_line/2, new_screen/0, menu_choice/3, notice/1, continue_screen/0,
                    ink/2, result_line/1]).

:- use_module(library(readutil)).
:- use_module(library(ansi_term), [ansi_format/3]).
:- if(current_prolog_flag(windows, true)).
:- use_module(library(process)).
:- endif.

interactive_screen :-
    stream_property(user_input, tty(true)),
    stream_property(user_output, tty(true)).

new_screen :-
    ( interactive_screen -> flush_output, clear_terminal ; true ).

:- if(current_prolog_flag(windows, true)).
clear_terminal :-
    getenv('ComSpec', Cmd),
    process_create(Cmd, ['/d', '/c', cls], []).
:- else.
clear_terminal :-
    format('\e[H\e[2J').
:- endif.

continue_screen :-
    ( interactive_screen -> prompt_line('Press Enter to continue. ', _) ; true ).

% ansi_format also falls back to plain text when output is redirected.
ink(Role, Text) :-
    palette(Role, Color),
    paint([bold, fg(Color)], Text).

paint(Attributes, Text) :-
    ( getenv('NO_COLOR', Value), Value \== ''
    -> write(Text)
    ;  ansi_format(Attributes, '~w', [Text])
    ).

palette(accent, cyan).
palette(computer, yellow).
palette(warning, red).
palette(result, green).
palette(latest, magenta).

notice(none) :- !.
notice(ai(Message)) :- !, ink(computer, Message), nl.
notice(Message) :- ink(warning, '[!] '), writeln(Message).

result_line(Message) :- ink(result, '[OK] '), writeln(Message).

menu_choice(Title, Options, Choice) :-
    (   interactive_screen -> interactive_menu(Title, Options, Choice)
    ;   line_menu(Title, Options, none, Choice)
    ).

line_menu(Title, Options, Message, Choice) :-
    new_screen,
    ink(accent, Title), nl,
    forall(member(Key-Label, Options), ( ink(accent, Key), format('  ~w~n', [Label]) )),
    notice(Message),
    prompt_line('Choose an option: ', Input),
    (   memberchk(Input, [eof, "q"]) -> Choice = "0"
    ;   memberchk(Input-_, Options) -> Choice = Input
    ;   line_menu(Title, Options, 'Choose one of the keys shown.', Choice)
    ).

:- if(current_prolog_flag(windows, true)).
% Windows console arrow keys are key events, which get_single_char/1 skips.
% Read them in the same console until Enter or Q returns control to the game.
interactive_menu(Title, Options, Choice) :-
    Script = "$ErrorActionPreference = 'Stop'
              do {
                  $key = [Console]::ReadKey($true).Key.ToString()
                  [Console]::WriteLine($key)
              } until ($key -in 'Enter','Q')",
    setup_call_cleanup(
        process_create(path(powershell), ['-NoLogo','-NoProfile','-Command',Script],
                       [stdout(pipe(Keys))]),
        arrow_menu(Title, Options, Keys, 0, Choice),
        close(Keys)).

menu_key(Keys, Key) :-
    read_line_to_string(Keys, Name),
    ( Name == "UpArrow" -> Key = up
    ; Name == "DownArrow" -> Key = down
    ; Name == "Enter" -> Key = select
    ; memberchk(Name, ["Q",end_of_file]) -> Key = quit
    ; Key = ignored ).
:- else.
interactive_menu(Title, Options, Choice) :-
    with_tty_raw(arrow_menu(Title, Options, user_input, 0, Choice)).

menu_key(Stream, Key) :-
    get_code(Stream, Code),
    ( Code =:= 27 -> escape_key(Stream, Key)
    ; memberchk(Code, [10,13]) -> Key = select
    ; memberchk(Code, [-1,4,81,113]) -> Key = quit
    ; Key = ignored ).

escape_key(Stream, Key) :-
    (   wait_for_input([Stream], [Stream], 0.1), get_code(Stream, Prefix),
        memberchk(Prefix, [91,79]), wait_for_input([Stream], [Stream], 0.1),
        get_code(Stream, Direction), memberchk(Direction-Key, [65-up,66-down])
    ->  true
    ;   Key = ignored ).
:- endif.

arrow_menu(Title, Options, Keys, Index, Choice) :-
    new_screen, ink(accent, Title), nl, nl,
    forall(nth0(I, Options, _-Label),
           ( I == Index -> format(atom(Row), '  >  ~w~t~36|', [Label]), paint([bg(cyan),fg(black)], Row), nl
           ; format('     ~w~n', [Label]) )),
    nl, writeln('Up / Down to move    Enter to select    Q to leave'), flush_output,
    repeat, menu_key(Keys, Key), Key \== ignored, !,
    (   Key == select -> nth0(Index, Options, Choice-_)
    ;   Key == quit -> Choice = "0"
    ;   length(Options, Count),
        ( Key == up -> Delta = -1 ; Delta = 1 ),
        Next is (Index + Delta) mod Count,
        arrow_menu(Title, Options, Keys, Next, Choice)
    ).

% Return a trimmed, lowercase string, or the atom eof when input closes.
prompt_line(Prompt, Reply) :-
    write(Prompt),
    flush_output,
    read_line_to_string(user_input, Raw),
    (   Raw == end_of_file
    ->  Reply = eof
    ;   normalize_space(string(Trimmed), Raw),
        string_lower(Trimmed, Reply)
    ).
