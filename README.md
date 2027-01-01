# vimros2

ROS 2 のパッケージ移動、インターフェース参照、ビルドを Vim から実行できます。
Ubuntu 24.04、Vim 9.1（+terminal）、ROS 2 Jazzy、Bash、colcon、CMake で検証しています。

## 導入

vim-plug を使う場合は、次の行を `plug#begin()` と `plug#end()` の間に追加します。

```vim
Plug 'prabirshrestha/vim-lsp'
Plug 'mattn/vim-lsp-settings'
Plug '~/GIT/vimros2'
```

`:PlugInstall` 後、ファイルタイプ別の設定と構文表示を有効にしてください。

```vim
filetype plugin on
syntax enable
" 自動検出を使わない場合
" let g:vimros2_workspace = expand('~/ros2_ws')
" gd と :A を追加しない場合
" let g:vimros2_no_maps = 1
```

Vim の起動前に ROS 2 の環境を読み込みます。

```bash
source /opt/ros/jazzy/setup.bash
cd ~/ros2_ws
[ ! -f install/setup.bash ] || source install/setup.bash
vim
```

## 操作例

| コマンド | 動作 |
| --- | --- |
| `:Roscd` | 編集中の package.xml があるディレクトリへ移動（ウィンドウ単位） |
| `:Roscd geometry_msgs` | 指定パッケージへ移動 |
| `:Rosed geometry_msgs msg/Twist.msg` | ファイルを開く。パス省略時は package.xml |
| `:SpRosed` / `:VspRosed` / `:TabRosed` | 同じ引数で水平分割、垂直分割、タブに開く |
| `:RosAlternate` / `:A` | 同一パッケージ内の同名ヘッダとソースを切り替える |
| `:RosDefinition` / `gd` | msg、srv、action の現在行にあるメッセージ型の定義へ移動 |
| `:RosInterface geometry_msgs/msg/Twist` | インストール済みの型を展開して表示。q で閉じる |
| `:RosBuild` / `:RosBuildAll` | 現在のパッケージのみ、または全体をビルド |
| `:RosTest` | 現在のパッケージのテストを実行 |
| `:RosRun demo_nodes_cpp talker` | ノードを実行 |
| `:RosLaunch my_pkg robot.launch.py` | launch ファイルを実行 |
| `:RosTopicEcho /chatter` / `:RosTfEcho map base_link` | トピックや TF を端末に表示 |
| `:RosNodeInfo /talker` | ノードの詳細を表示 |

一覧は `:RosTopicList`、`:RosNodeList`、`:RosServiceList`、`:RosActionList`、
`:RosParamList` で表示します。参照系の CLI は同期実行です。
ビルドやノードは端末で実行し、連続実行は Ctrl-C で停止できます。

## ワークスペースと補完

編集中のファイル、次に作業ディレクトリから親をたどり、src/ のある
ワークスペースを探します。パッケージ検索は colcon list のソースを優先し、
見つからなければ ros2 pkg prefix --share を使います。
未ビルドの型は RosInterface ではなく Rosed で開いてください。

ビルドには --symlink-install と -DCMAKE_EXPORT_COMPILE_COMMANDS=ON を指定します。
C++ の補完は vim-lsp と vim-lsp-settings で clangd を設定してください。
必要ならパッケージ直下の .clangd に次のように指定します。

```yaml
CompileFlags:
  CompilationDatabase: /absolute/path/to/ros2_ws/build/my_pkg
```

vimros2 は omnifunc を変更しません。Python、XML、YAML の launch ファイルは
Vim 標準のファイルタイプを使用し、xacro と urdf は XML として扱います。
テストの実行方法は [AGENTS.md](AGENTS.md) を参照してください。
