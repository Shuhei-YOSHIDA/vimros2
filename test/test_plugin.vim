set viminfo=
set nocompatible
let &runtimepath = getcwd() . ',' . &runtimepath
filetype plugin on
syntax enable
runtime plugin/vimros2.vim
let ws = tempname() . ' ros'
let pkg = ws . '/src/unrelated'
let original = getcwd()
try
  for dir in ['msg', 'include/demo', 'src']
    call mkdir(pkg . '/' . dir, 'p')
  endfor
  call writefile(['<package format="3"><name>geometry_msgs</name><version>0.1.0</version>',
        \ '<description>fixture</description><maintainer email="test@example.org">Test</maintainer>',
        \ '<license>MIT</license><export><build_type>cmake</build_type></export></package>'], pkg . '/package.xml')
  call writefile(['cmake_minimum_required(VERSION 3.16)', 'project(vimros2fixture NONE)',
        \ 'enable_testing()', 'add_test(NAME smoke COMMAND ${CMAKE_COMMAND} -E true)',
        \ 'install(FILES package.xml DESTINATION share/vimros2fixture)'], pkg . '/CMakeLists.txt')
  call writefile(['geometry_msgs/Point[] points'], pkg . '/msg/Path.msg')
  call writefile(['float64 x'], pkg . '/msg/Point.msg')
  call writefile([], pkg . '/src/node.cpp')
  call writefile([], pkg . '/include/demo/node.hpp')
  execute 'lcd ' . fnameescape(ws)
  Roscd geometry_msgs
  call assert_equal(pkg, getcwd())
  setglobal omnifunc=TestComplete
  Rosed geometry_msgs msg/Path.msg
  call assert_equal('ros2interface', &filetype)
  call assert_equal('TestComplete', &omnifunc)
  call assert_equal('ros2Type', synIDattr(synID(1, 1, 1), 'name'))
  call assert_match("RosDefinition", maparg("gd", "n"))
  normal gd
  call assert_equal(pkg . '/msg/Point.msg', expand('%:p'))
  Rosed geometry_msgs src/node.cpp
  RosAlternate
  call assert_equal('node.hpp', expand('%:t'))
  RosAlternate
  call assert_equal('node.cpp', expand('%:t'))
  Roscd
  call assert_equal(pkg, getcwd())
  RosInterface geometry_msgs/msg/Twist
  call assert_match('Vector3', join(getline(1, '$')))
  close
  Rosed std_msgs msg/String.msg
  call assert_match('string data', join(getline(1, '$')))
  Rosed geometry_msgs
  " Avoid overriding the installed package during the build.
  let manifest = readfile(pkg . "/package.xml")
  let manifest[0] = substitute(manifest[0], "geometry_msgs", "vimros2fixture", "")
  call writefile(manifest, pkg . "/package.xml")
  for cmd in ["RosBuild", "RosTest", "RosBuildAll"]
    let parent = win_getid()
    execute cmd
    let job = term_getjob(bufnr())
    let started = reltime()
    while job_status(job) ==# 'run' && reltimefloat(reltime(started)) < 30
      call term_wait(bufnr(), 50)
    endwhile
    if job_status(job) ==# "run"
      call add(v:errors, string(map(range(1,20), "term_getline(bufnr(), v:val)")))
      call add(v:errors, string(readfile(ws . "/log/latest/logger_all.log")[-3:]))
      call job_stop(job)
    endif
    call assert_equal(0, job_info(job).exitval, cmd . string(getline(1, '$')))
    call win_gotoid(parent)
  endfor
  call assert_true(filereadable(ws . '/install/vimros2fixture/share/vimros2fixture/package.xml'))
  call assert_true(filereadable(ws . '/build/vimros2fixture/Testing/Temporary/LastTest.log'))
catch
  call add(v:errors, v:exception . ' at ' . v:throwpoint)
finally
  execute 'lcd ' . fnameescape(original)
  call delete(ws, 'rf')
endtry
if !empty(v:errors)
  for error in v:errors
    echom error
  endfor
  cquit
endif
qa!
