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
;(section) @operator

; Poziom 1
(group
  [
    (section)
    (end_section)
  ] @markup.heading.1)

; Poziom 2
(group
  (group
    [
      (section)
      (end_section)
    ] @markup.heading.2))

; Poziom 3
(group
  (group
    (group
      [
        (section)
        (end_section)
      ] @markup.heading.3)))

; Poziom 4
(group
  (group
    (group
      (group
        [
          (section)
          (end_section)
        ] @markup.heading.4))))

; Poziom 5
(group
  (group
    (group
      (group
        (group
          [
            (section)
            (end_section)
          ] @markup.heading.5)))))

; Poziom 6 (i głębiej)
(group
  (group
    (group
      (group
        (group
          (group
            [
              (section)
              (end_section)
            ] @markup.heading.6))))))


;(section
; (info) @markup.heading)
(section) @nospell

; context
(end_section) @markup.heading
(end_section) @nospell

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

; other
(ERROR) @error
(MISSING) @missing

