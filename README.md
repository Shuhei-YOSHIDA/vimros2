# vimros2

Navigate ROS 2 packages, inspect message definitions, and run colcon builds
from Vim. vimros2 prefers packages in your source tree over installed copies.

Tested on Ubuntu 24.04 with Vim 9.1 (`+terminal`), ROS 2 Jazzy, Bash, colcon,
and CMake.

## Installation

To install [vimros2 from GitHub](https://github.com/Shuhei-YOSHIDA/vimros2)
with [vim-plug](https://github.com/junegunn/vim-plug), add these lines
between `call plug#begin()` and `call plug#end()` in your `~/.vimrc`:

```vim
Plug 'Shuhei-YOSHIDA/vimros2'

" Optional language server support for code completion
Plug 'prabirshrestha/vim-lsp'
Plug 'mattn/vim-lsp-settings'
```

Enable filetype plugins and syntax highlighting after `call plug#end()`:

```vim
filetype plugin on
syntax enable
```

Reload your configuration with `:source $MYVIMRC`, run `:PlugInstall`, and
quit Vim.

## Quick start

Source ROS 2 and your workspace overlay before starting Vim. Replace
`~/ros2_ws` with your workspace path.

```bash
source /opt/ros/jazzy/setup.bash
cd ~/ros2_ws
[ ! -f install/setup.bash ] || source install/setup.bash
vim
```

Run `:Rosed geometry_msgs msg/Twist.msg` and press `gd` on the
`Vector3 linear` line to open `Vector3.msg`. To see the expanded definition
of the installed interface, run `:RosInterface geometry_msgs/msg/Twist`.
Press `q` to close the result.

## Commands

### Navigate packages and interfaces

| Command | Action |
| --- | --- |
| `:Roscd` | Change the current window's working directory to the package containing the active file. |
| `:Roscd geometry_msgs` | Change to the named package. |
| `:Rosed geometry_msgs msg/Twist.msg` | Open a package-relative path. Omit the path to open `package.xml`. |
| `:SpRosed`, `:VspRosed`, `:TabRosed` | Use the same arguments as `:Rosed` to open a horizontal split, vertical split, or tab. |
| `:RosAlternate` or `:A` | Switch between a source file and its matching header in the same package. |
| `:RosDefinition` or `gd` | Open the message type on the current line of a `.msg`, `.srv`, or `.action` file. |
| `:RosInterface geometry_msgs/msg/Twist` | Show an installed interface with nested fields expanded. |

### Build, test, and run

| Command | Action |
| --- | --- |
| `:RosBuild` | Build only the package containing the active file. |
| `:RosBuildAll` | Build the entire workspace. |
| `:RosTest` | Run tests for the current package. |
| `:RosRun demo_nodes_cpp talker` | Start a node. |
| `:RosLaunch my_pkg robot.launch.py` | Run a launch file. |
| `:RosTopicEcho /chatter` | Stream messages from a topic. |
| `:RosTfEcho map base_link` | Stream the transform between two frames. |

These commands run in a terminal buffer. Press Ctrl-C in the terminal to
stop a running process.

### Inspect the ROS graph

Use `:RosTopicList`, `:RosNodeList`, `:RosServiceList`, `:RosActionList`, or
`:RosParamList` to list resources. Run `:RosNodeInfo /talker` to inspect a
specific node. These queries run synchronously. Press `q` to close the results.

## Configuration

vimros2 looks for a workspace containing `src/` by walking up from the
active file's directory, then from Vim's working directory. It searches
`colcon list` first and falls back to `ros2 pkg prefix --share`. Use
`:Rosed` to open interface files before building the package.

To override workspace detection or disable the default shortcuts, add
either setting to `~/.vimrc`:

```vim
let g:vimros2_workspace = expand('~/ros2_ws')
let g:vimros2_no_maps = 1  " Skip gd and :A
```

Python, XML, and YAML launch files use Vim's standard filetypes. vimros2
treats Xacro and URDF files as XML.

## C++ completion

vimros2 leaves `omnifunc` unchanged. Use `vim-lsp` and `vim-lsp-settings`
with clangd for C++ completion.

Builds use `--symlink-install` and `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON`.
If clangd cannot find `compile_commands.json`, point it to the package's
build directory in a `.clangd` file at the package root:

```yaml
CompileFlags:
  CompilationDatabase: /absolute/path/to/ros2_ws/build/my_pkg
```

See [AGENTS.md](AGENTS.md) for development and testing instructions.

## Acknowledgments

Thank you to the authors and contributors of [taketwo/vim-ros](https://github.com/taketwo/vim-ros)
for creating such a useful Vim plugin for ROS 1 development. Its approach to
navigating packages and exploring message definitions inspired vimros2.
