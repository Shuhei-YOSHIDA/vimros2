# Repository Guidelines

vimros2 supports ROS 2 development in Vim. Delegate completion to
`vim-lsp` and `vim-lsp-settings`. Preserve user-defined mappings and
`omnifunc` settings.

## Project Structure

- Register Ex commands in `plugin/vimros2.vim`. Keep startup lightweight.
- Implement workspace discovery, package navigation, and CLI execution in
  `autoload/vimros2.vim`. Prefer source packages over installed copies.
- Use `ftdetect/` for file types, `ftplugin/` for buffer-local behavior, and
  `syntax/` for highlighting. Document command changes in `README.md`.
- Build temporary package fixtures in `test/test_plugin.vim`. Keep generated
  build, install, and log directories outside the repository.

## Development and Testing

The plugin loads directly from Vim's runtime path. From the repository root,
run these commands in Bash with Vim 9.1, ROS 2 Jazzy, colcon, and CMake installed.

```bash
source /opt/ros/jazzy/setup.bash
vim -Nu NONE --cmd 'set loadplugins runtimepath^=.' -c 'filetype plugin on' -c 'syntax on'
vim -Nu NONE -i NONE -n -es -X -S test/test_plugin.vim
```

Use the interactive session to try `:RosInterface geometry_msgs/msg/Twist`.
The headless test runs real colcon builds and CTest in a temporary workspace.
Add `-V1` for failure details. Name new scripts `test/test_<feature>.vim`,
use Vim assertions, and exit with `cquit` on failure. Cover paths containing
spaces, installed-package fallback, and preservation of LSP settings.
No coverage threshold is configured.

## Coding Style

Use two spaces per level, script-local helpers such as `s:workspace()`, and
`vimros2#` for public autoload functions. Pass argument lists to terminal
jobs and escape filenames with `fnameescape()` in Ex commands.

## Commits and Pull Requests

No Git history was available to establish a convention. Use short imperative
subjects such as `Prefer source packages in Roscd`. Describe the behavior
change, link related issues, and report the Vim version, ROS distribution,
and checks run. Include screenshots for highlighting changes.
