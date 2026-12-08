; basic
(text) @none
(speech) @string
(quote) @string
(asterisk) @label
(paragraph) @spell

; section
(section) @operator
(section
 (info) @label)
(section) @nospell

; context
(context) @operator
(context
 (info) @label
 (#set! conceal ""))
(context) @nospell

; label
(label) @comment
(label) @nospell

; header
(name) @nospell
((prefix) @number
 (#set! conceal ""))

; other
(ERROR) @error
(MISSING) @missing




