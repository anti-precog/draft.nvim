; story
(text) @none
(speech) @markup.italic
(quote) @markup.italic
(asterisk) @markup.strong
(paragraph) @spell

; title
(name) @nospell
((prefix) @number
 (#set! conceal ""))

; section
(section) @operator
(section
 (info) @markup.heading)
(section) @nospell

; context
(context) @comment
(context) @nospell

; note
(note) @comment
(note
 (info) @comment.warning)
(note) @nospell

; hide_note
(hide_note) @constant
(hide_note
 (info) @comment
 (#set! conceal ""))
(note) @nospell

; label
(label) @comment
(label) @nospell

; other
(ERROR) @error
(MISSING) @missing

