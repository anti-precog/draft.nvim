; basic
(text) @none
(speech) @markup.italic
(quote) @markup.italic
(asterisk) @label

(paragraph) @spell

; comments
(comment) @string
(comment) @nospell

;(alter) @comment

; context
(context) @comment
(context
 (info) @module)
(context) @nospell

(sub_context) @comment
(sub_context
 (info) @module.builtin
 (#set! conceal " "))
(sub_context
 (label) @comment)

(sub_context) @nospell

; header
(name) @nospell

((prefix) @number
 (#set! conceal ""))

; other
(ERROR) @error
(MISSING) @missing




