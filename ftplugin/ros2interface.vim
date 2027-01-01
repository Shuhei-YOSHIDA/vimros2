if empty(maparg('gd', 'n')) && !get(g:, 'vimros2_no_maps', 0)
  nnoremap <silent><buffer> gd :RosDefinition<CR>
  let b:undo_ftplugin = 'silent! nunmap <buffer> gd'
endif
