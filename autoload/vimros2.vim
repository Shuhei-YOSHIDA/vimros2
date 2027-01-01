function! s:query(argv) abort
  let lines = systemlist(join(map(copy(a:argv), 'shellescape(v:val)')) . ' 2>&1')
  if v:shell_error
    throw 'vimros2: ' . join(lines, "\n")
  endif
  return lines
endfunction

function! s:start() abort
  return empty(expand('%:p')) || &buftype !=# '' ? getcwd() : expand('%:p:h')
endfunction

function! s:package() abort
  let file = findfile('package.xml', escape(s:start(), ' ,;') . ';')
  if empty(file)
    throw 'vimros2: package.xml not found'
  endif
  return fnamemodify(file, ':p:h')
endfunction

function! s:workspace() abort
  if exists('g:vimros2_workspace')
    return substitute(fnamemodify(g:vimros2_workspace, ':p'), '/$', '', '')
  endif
  for start in [s:start(), getcwd()]
    let dir = start
    if dir =~# "^/opt/ros/"
      continue
    endif
    while dir !=# '/'
      if isdirectory(dir . '/src') && !filereadable(dir . '/package.xml')
        return dir
      endif
      let dir = fnamemodify(dir, ':h')
    endwhile
  endfor
  return ''
endfunction

function! s:path(name) abort
  if empty(a:name)
    return s:package()
  endif
  if a:name !~# '^[A-Za-z][A-Za-z0-9_-]*$'
    throw 'vimros2: Invalid package name'
  endif
  let ws = s:workspace()
  if !empty(ws) && executable('colcon')
    let rows = s:query(['colcon', '--log-base', '/dev/null', 'list', '--base-paths', ws . '/src'])
    for row in rows
      let fields = split(row, "\t")
      if len(fields) >= 2 && fields[0] ==# a:name
        return substitute(fnamemodify(fields[1], ':p'), '/$', '', '')
      endif
    endfor
  endif
  let paths = s:query(['ros2', 'pkg', 'prefix', '--share', a:name])
  if empty(paths) || !isdirectory(paths[-1])
    throw 'vimros2: Package not found: ' . a:name
  endif
  return paths[-1]
endfunction

function! vimros2#cd(name) abort
  execute 'lcd ' . fnameescape(s:path(a:name))
endfunction

function! s:open(cmd, file) abort
  if !filereadable(a:file)
    throw 'vimros2: File not found: ' . a:file
  endif
  execute a:cmd . ' ' . fnameescape(a:file)
endfunction

function! vimros2#edit(cmd, name, ...) abort
  let modes = {'Rosed':'edit', 'SpRosed':'split', 'VspRosed':'vsplit', 'TabRosed':'tabedit'}
  let file = a:0 ? join(a:000, ' ') : 'package.xml'
  call s:open(modes[a:cmd], s:path(a:name) . '/' . file)
endfunction

function! vimros2#alternate() abort
  let extensions = expand('%:e') =~# '^h' ? ['cpp','cc','cxx','c'] : ['hpp','h','hh','hxx']
  let root = s:package()
  for ext in extensions
    let files = globpath(escape(root, ' ,'), '**/' . escape(expand('%:t:r'), '*?[]') . '.' . ext, 0, 1)
    if !empty(files)
      return s:open('edit', files[0])
    endif
  endfor
  throw 'vimros2: No matching source or header'
endfunction

function! vimros2#definition() abort
  let type = matchstr(getline('.'), '^\s*\zs[A-Za-z0-9_/]\+')
  let parts = split(type, '/')
  if type !~# '^\%([a-zA-Z][a-zA-Z0-9_]*/\)\?\%(msg/\)\?[A-Z][A-Za-z0-9_]*$'
    throw 'vimros2: Expected a message field'
  endif
  let root = len(parts) == 1 ? s:package() : s:path(parts[0])
  call s:open('edit', root . '/msg/' . parts[-1] . '.msg')
endfunction

function! vimros2#show(args) abort
  let lines = s:query(['ros2'] + a:args)
  botright new
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
  call setline(1, lines)
  if a:args[0] ==# 'interface'
    setlocal syntax=ros2interface
  endif
  setlocal nomodified nomodifiable
  nnoremap <silent><buffer> q :close<CR>
endfunction

function! vimros2#term(argv, cwd) abort
  if !executable(a:argv[0])
    throw 'vimros2: Missing executable: ' . a:argv[0]
  endif
  if has('nvim')
    botright new
    call termopen(a:argv, {'cwd': a:cwd})
    startinsert
  else
    call term_start(a:argv, {'cwd': a:cwd})
  endif
endfunction

function! vimros2#colcon(action, all) abort
  let ws = s:workspace()
  if empty(ws) || !isdirectory(ws . '/src')
    throw 'vimros2: Set g:vimros2_workspace to a workspace containing src/'
  endif
  let args = ['colcon', a:action]
  if !a:all
    let pkg = s:package()
    if stridx(pkg . '/', ws . '/src/') != 0
      throw 'vimros2: Package outside workspace'
    endif
    let names = s:query(['colcon', '--log-base', '/dev/null', 'list', '--paths', pkg, '--names-only'])
    if len(names) != 1
      throw 'vimros2: Cannot identify package'
    endif
    let args += ['--packages-select', names[0]]
  endif
  if a:action ==# 'build'
    let args += ['--symlink-install', '--cmake-args', '-DCMAKE_EXPORT_COMPILE_COMMANDS=ON']
  endif
  " Avoid nested PTYs in colcon while preserving its exit status.
  call vimros2#term(['bash', '-o', 'pipefail', '-c', '"$@" 2>&1 | cat', 'vimros2'] + args, ws)
endfunction
