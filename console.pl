:- module(console, [prompt_line/2]).

:- use_module(library(readutil)).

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
