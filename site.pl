:- use_module(library(dom)).
show_page(_) :- get_by_id(main, E), set_html(E, '<h1>Hello there!</h1>').
