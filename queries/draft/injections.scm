((footer
   (lang) @injection.language
   (content) @injection.content)
 (#gsub! @injection.language "^md$" "markdown"))
