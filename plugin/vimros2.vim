if exists('g:loaded_vimros2')
  finish
endif
let g:loaded_vimros2 = 1

command! -nargs=? Roscd call vimros2#cd(<q-args>)
for s:cmd in ['Rosed', 'SpRosed', 'VspRosed', 'TabRosed']
  execute 'command! -nargs=+ ' . s:cmd . ' call vimros2#edit("' . s:cmd . '", <f-args>)'
endfor
command! RosAlternate call vimros2#alternate()
command! RosDefinition call vimros2#definition()
command! -nargs=1 RosInterface call vimros2#show(['interface', 'show', <q-args>])
for s:kind in ['Topic', 'Node', 'Service', 'Action', 'Param']
  execute 'command! Ros' . s:kind . 'List call vimros2#show(["' . tolower(s:kind) . '", "list"])'
endfor
command! -nargs=1 RosNodeInfo call vimros2#show(['node', 'info', <q-args>])
command! RosBuild call vimros2#colcon('build', 0)
command! RosBuildAll call vimros2#colcon('build', 1)
command! RosTest call vimros2#colcon('test', 0)
command! -nargs=+ RosRun call vimros2#term(['ros2', 'run', <f-args>], getcwd())
command! -nargs=+ RosLaunch call vimros2#term(['ros2', 'launch', <f-args>], getcwd())
command! -nargs=+ RosTopicEcho call vimros2#term(['ros2', 'topic', 'echo', <f-args>], getcwd())
command! -nargs=+ RosTfEcho call vimros2#term(['ros2', 'run', 'tf2_ros', 'tf2_echo', <f-args>], getcwd())

if exists(':A') == 0 && !get(g:, 'vimros2_no_maps', 0)
  command A RosAlternate
endif
