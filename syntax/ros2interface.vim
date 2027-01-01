if exists('b:current_syntax')
  finish
endif
syntax match ros2Type /^\s*\zs[A-Za-z][A-Za-z0-9_/]*/
syntax match ros2Separator /^---\s*$/
syntax match ros2Constant /\<[A-Z][A-Z0-9_]*\>\ze\s*=/
syntax match ros2Comment /#.*$/
highlight default link ros2Type Type
highlight default link ros2Separator PreProc
highlight default link ros2Constant Constant
highlight default link ros2Comment Comment
let b:current_syntax = 'ros2interface'
