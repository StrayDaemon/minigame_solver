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
    ( getenv('NO_COLOR', Value), Value \== ''
    -> write(Text)
    ;  ansi_format([bold, fg(Color)], '~w', [Text])
    ).

palette(accent, cyan).
palette(computer, yellow).
palette(warning, red).
palette(result, green).

notice(none) :- !.
notice(ai(Message)) :- !, ink(computer, Message), nl.
notice(Message) :- ink(warning, '[!] '), writeln(Message).

result_line(Message) :- ink(result, '[OK] '), writeln(Message).

menu_choice(Title, Options, Choice) :-
    menu_choice(Title, Options, none, Choice).

menu_choice(Title, Options, Message, Choice) :-
    new_screen,
    ink(accent, Title), nl,
    forall(member(Key-Label, Options), ( ink(accent, Key), format('  ~w~n', [Label]) )),
    notice(Message),
    prompt_line('Choose a number: ', Input),
    (   memberchk(Input, [eof, "q"]) -> Choice = "0"
    ;   memberchk(Input-_, Options) -> Choice = Input
    ;   menu_choice(Title, Options, 'Choose one of the numbers shown.', Choice)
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
