" vim: set fdm=marker :
scriptencoding utf-8

" 基本設定 {{{
set tabstop=2
set shiftwidth=2
set expandtab
set report=0
set showmatch
set autoindent
set cindent
set ignorecase
set smartcase
set	backup
set relativenumber " カーソルからの相対位置を表示
set number
set wrap  " 折り返し表示

set noincsearch
set nohlsearch
set backspace=0	" バックスペースの動作をviと同様にする
set wildmenu	" 補完候補を表示する
set modeline	" モードライン(各ファイル毎の設定)を有効にする
set modelines=5	" モードラインを探す行数
set laststatus=2	" 常にステータスラインを表示する
set ruler		" カーソルの位置を常に表示
set scrolloff=0 " 指定した行数だけ余裕を持ってスクロールさせる(0の場合は、余裕を持たせない)

set conceallevel=0 " テキストを通常通り表示する。(例えば、json開いたときにダブルクォートを表示させるとか、markdownでアンダースコアを常に表示させるとか)
set helplang=ja,en " ヘルプの言語設定

if !has("unix")
  set matchpairs=(:),{:},[:],【:】 " %でジャンプする対のペアの設定(defaultは `(:),{:},[:]` )
end

set showcmd " ビジュアルモードで選択中の文字数や行数を右下に表示する

syntax enable

if has("unix")
  "set shell=/bin/zsh
  " -i: .zshrcを読み込ませる。aliasなどが使用できる
  " +m: ジョブ制御を切る。-i だけだと zsh が端末の前面プロセスを奪ったまま終わり、
  "     CUI の vim が背後扱いになって suspend される(例: qfixhowm のメニュー Ctrl-c ,, の grep)
  set shell=/bin/zsh\ -i\ +m
endif

" Reload vimrc
if !exists("*ReloadVimrc")
  function ReloadVimrc()
    :source $MYVIMRC
    call LightlineReload()
  endfunction
  command! ReloadVimrc call ReloadVimrc()
endif

" mac {{{
if !exists('g:vscode')
  if has("mac")
    set ambiwidth=double
  endif
endif
" }}}
" }}}
" 拡張基本設定 {{{
"" Home Directory配下のvim設定関連のパス {{{
let my_vim_path = '~/.vim'
"" }}}
" C-u {{{
inoremap <C-U> <C-U>
" }}}
" ステータスライン {{{
set statusline=%<%f\ %m%r%h%w%{'['.(&fenc!=''?&fenc:&enc).']['.&ff.']'}%=%l,%c%V%8P
" }}}
" 文字コード関連設定  {{{
set encoding=utf-8
set fileencodings=utf-8,cp932,euc-jp,sjis,latin1
" When do not include Japanese, use encoding for fileencoding. " {{{
function! s:ReCheck_FENC()
  let is_multi_byte = search("[^\x01-\x7e]", 'n', 100, 100)
  if &fileencoding =~# 'iso-2022-jp' && !is_multi_byte
    let &fileencoding = &encoding
  endif
endfunction
" }}}
" }}}
" tabstop、shiftwidthの簡易切替 {{{
function! ChangeTsSw()
	let value = input("ts sw value: ")
  let &ts = value
  let &sw = value
  let &softtabstop = value
endfunction

nnoremap ,ts :<C-u>call ChangeTsSw()<CR>
" }}}
" 折り畳みの表示フォーマットの設定 {{{
set foldtext=FoldCCtext()
set foldcolumn=0
set fillchars=vert:\|

nnoremap <C-Q>f :call MyToggleFoldcolumn()<CR>

function! MyToggleFoldcolumn()
	if	0 == &foldcolumn
		set foldcolumn=8
	else
		set foldcolumn=0
	end
endfunction
" }}}
" インクリメンタルサーチ&サーチハイライトをトグルさせる設定 {{{
function! MyToggleSearchEffect()
	if	0 == &incsearch
		setlocal incsearch
		echo "incsearch on"
	else
		setlocal noincsearch
		echo "incsearch off"
	end

	if	0 == &hlsearch
		setlocal hlsearch
		echo "hlsearch on"
	else
		setlocal nohlsearch
		echo "hlsearch off"
	end
endfunction

nnoremap <silent> ,,s :<C-u>call MyToggleSearchEffect()<CR>
" }}}
" カーソル位置強調をトグルさせる設定 {{{
function! MyToggleCursorHighlight()
	if	0 == &cursorline
		setlocal cursorline
	else
		setlocal nocursorline
	end

	if	0 == &cursorcolumn
		setlocal cursorcolumn
	else
		setlocal nocursorcolumn
	end
endfunction

nnoremap <silent> ,,c :<C-u>call MyToggleCursorHighlight()<CR>
" }}}
" Spell check機能をトグルさせる設定 {{{
function! MyToggleSpellCheck()
	if	0 == &spell
		setlocal spell
		echo "spell on"
	else
		setlocal nospell
		echo "spell off"
	end
endfunction

nnoremap <silent> ,,p :<C-u>call MyToggleSpellCheck()<CR>
" }}}
" rtputil.vimの設定(bundle以下のpluginを読込むプラグイン。なるべく上の方に記載しておく) {{{
call rtputil#bundle()
" }}}
" ペーストした直後のテキストをビジュアルモードで選択する {{{
nnoremap <expr> gp '`[' . strpart(getregtype(), 0, 1) . '`]'
" }}}
"" PATHの設定 {{{
if has("mac")
  let s:extra_paths = [
    \ $HOME . '/bin',
    \ $HOME . '/bin/mac',
    \ $HOME . '/bin/personal',
    \ $HOME . '/.local/share/mise/shims',
    \ $HOME . '/.local/bin',
    \ '/usr/local/bin',
    \ '/usr/local/mysql/bin',
    \ '/opt/local/bin',
    \ '/opt/homebrew/bin',
    \ '/sbin',
    \ '/usr/sbin',
    \ ]
  let $PATH = join(s:extra_paths, ':') . ':' . $PATH
elseif has("unix")
  let s:extra_paths = [
    \ $HOME . '/bin',
    \ $HOME . '/bin/ubuntu',
    \ $HOME . '/bin/personal',
    \ $HOME . '/.local/share/mise/shims',
    \ $HOME . '/.local/bin',
    \ '/usr/local/bin',
    \ '/usr/local/mysql/bin',
    \ '/opt/X11/bin',
    \ '/opt/local/bin',
    \ '/sbin',
    \ '/usr/sbin',
    \ ]
  let $PATH = join(s:extra_paths, ':') . ':' . $PATH
endif
"" }}}
" gui用runtimepathの追加 {{{
if has("unix")
	if has('gui')
	  :set runtimepath+=~/.vim/gui
	endif
endif
" }}}
" set list時にTABを分かりやすく表示する {{{
set listchars=tab:>-,trail:*,nbsp:%,extends:>,precedes:<,eol:$
" }}}
" Visual mode での * {{{
" visual modeで選択している文字列を「*」で検索する(http://vim-users.jp/2009/11/hack104/)
"   これは、レジスタvを退避せずに破壊しているので注意。
vnoremap <silent> * "vy/\V<C-r>=substitute(escape(@v,'\/'),"\n",'\\n','g')<CR><CR>
" }}}
" 行分割コマンド {{{
command! -nargs=1 -range=% SplitLineCharacter :call SplitLineCharacter(<q-args>, <line1>, <line2>)
command! -nargs=0 -range=% SplitLinePunctuation :call SplitLineCharacter("、。，．", <line1>, <line2>)
command! -nargs=0 -range=% SplitLineJpPunctuation :call SplitLineCharacter("、。", <line1>, <line2>)
command! -nargs=0 -range=% SplitLineEnPunctuation :call SplitLineCharacter("，．", <line1>, <line2>)

function! SplitLineCharacter(chars, start, end)
	let run = printf('%d,%ds/[%s]/&\r/g', a:start, a:end, a:chars)
	execute run
endfunction
" }}}
" 電卓 {{{
vnoremap <silent> <C-c> "vy`>a=<C-r>=string(eval(@v))<CR>

inoremap <silent> <C-C> <C-R>=MiniCalculator()<CR>

function! MiniCalculator()
	let calc_formula = input("Calculate: ")
	return calc_formula . "=" . string(eval(calc_formula))
endfunction
" }}}
" Omni補完のユーザーリスト補完を<C-g>に割り当て {{{
inoremap <C-g> <C-x><C-o>
" }}}
" 矢印キーを見た目移動に設定 {{{
nmap <up>    gk
nmap <down>  gj
nmap <home>  g0
nmap <end>   g$
" }}}
" バックアップファイルを削除 {{{
function! s:DeleteBackupFiles()
	call s:DeleteBackupFilesCore( ['.*~', '*~', '.DS_Store'] )
endfunction

command! -nargs=0 DeleteBackupFiles :call s:DeleteBackupFiles()

function! s:DeleteBackupFilesCore(glob_list)
	let target = []
	let i = 0
	while i < len(a:glob_list)
		let glob_pattern = a:glob_list[i]

		let globout = glob(glob_pattern) . "\n"
		while globout != ''
			" Process one file at a time
			let name = strpart(globout, 0, stridx(globout, "\n"))

			" Remove the extracted file name
			let globout = strpart(globout, stridx(globout, "\n") + 1)

			if name == ''
				continue
			endif

			call add(target, name)
		endwhile

		let i = i + 1
	endwhile

	call s:DeleteFilelist(target)
endfunction

function! s:DeleteFilelist(list)
	let target = a:list

	let num = len(target)
	if 0 == num
		echo "No target file"
		return
	endif

	echo "The deleted file is shown."
	let j = 0
	while j < num
		echo target[j]
		let j = j + 1
	endwhile
	let yn = input("OK? (y or n) -> ")
	echo "\n"
	"echo yn

	if "y" == yn
		let j = 0
		while j < len(target)
			call delete(target[j])
			"call delete(expand(target[j]))
			"echo(target[j])
			let j = j + 1
		endwhile
		echo "Deleted!!"
		return
	endif
	echo "Canceled."
endfunction
" }}}
" C-W関連で思いもよらない動作になるキー定義をnopにする {{{
" ↓「:wq」と同じだと思われる
nnoremap <C-W><C-Q> nop
" }}}
" current-fileのディレクトリにcd {{{
function! CdCurrentFile()
  exe 'lcd %:h'
endfunction
nnoremap ,cdf :<C-U>call CdCurrentFile()<CR>
" }}}
" project-localのrootにcd {{{
function! CdProjectRoot()
  let path = unite#sources#projectlocal#helper#projectlocal_root()
  exe 'lcd ' . path
endfunction
nnoremap ,cdp :<C-U>call CdProjectRoot()<CR>
" }}}
" MultipleUrlOpener {{{
vnoremap <C-W><C-U> :<C-U>'<,'>!multiple_url_opener.rb<CR>u
" }}}
" SearchAcross {{{
vnoremap <C-W><C-D> "vy:<C-u>!multiple_searcher.rb -d <C-r>v<CR><CR>
vnoremap <C-W><C-W><C-W> "vy:<C-u>!multiple_searcher.rb -a <C-r>v<CR><CR>
" }}}
" terminal modeの設定{{{
tmap <C-W>[ <C-W>N " terminal-normalモードへの移行キーをscreenぽいキーバインドを追加

nnoremap ,vv :<C-U>vert terminal<CR>
nnoremap ,vs :<C-U>terminal<CR>
" }}}
" ファイル・URL のユーティリティ {{{
" ┌──────────────┬──────────────────────────────────────────────────────────────────┐
" │     キー     │                               動作                               │
" ├──────────────┼──────────────────────────────────────────────────────────────────┤
" │ <C-W><C-Y>   │ 今のファイルのパス / file URI / リンクを選んでコピー             │
" │ ,,o          │ カーソル下(ビジュアルは選択範囲)のファイル / URL / リンクを開く  │
" └──────────────┴──────────────────────────────────────────────────────────────────┘
" ,,o の対象(この順で判定): Markdown リンク [t](dest) → 自動リンク <scheme://...>
"   → 参照リンク [t][ref] / [ref] → scheme://... → ファイル名(:行(:列) 付き可)
" ファイルは新しいタブで開く。ディレクトリは netrw、テキスト以外は外部アプリ。存在しなければエラー
" 外部アプリのファイルは拡張子ごとに1回の open にまとめ、URL は1件ずつ。前の open が終わってから次を出す

" URLエンコード(英数字と -_.~/ 以外をUTF-8のバイト単位で %XX に変換)
function! s:UrlEncode(str) abort
  let l:result = ''
  for l:i in range(strlen(a:str))
    let l:c = a:str[l:i]
    if l:c =~# '[A-Za-z0-9_.~/-]'
      let l:result .= l:c
    else
      let l:result .= printf('%%%02X', char2nr(l:c, 0))
    endif
  endfor
  return l:result
endfunction

" %XX をバイトとして戻す
function! s:UrlDecode(str) abort
  if a:str !~# '%\x\x'
    return a:str
  endif
  return eval('"' . substitute(escape(a:str, '\"'), '%\(\x\x\)', '\\x\1', 'g') . '"')
endfunction

function! s:FileUtilError(msg) abort
  echohl ErrorMsg | echo a:msg | echohl None
endfunction

" --- <C-W><C-Y>: コピー ---
" [表記, コピーする文字列] の一覧
function! s:FileRefs() abort
  let l:path = resolve(expand('%:p'))
  let l:label = escape(fnamemodify(l:path, ':t'), '\[]')
  let l:uri = 'file://' . s:UrlEncode(l:path)
  " スペースや括弧を含むときだけ < > で囲む(CommonMark)
  let l:dest = l:path =~# '[[:space:]()<>]' ? '<' . escape(l:path, '<>') . '>' : l:path
  return [
    \ ['ファイルパス', l:path],
    \ ['file URI', l:uri],
    \ ['絶対パスファイルリンク(absolute path)', printf('[%s](%s)', l:label, l:dest)],
    \ ['file URIリンク', printf('[%s](%s)', l:label, l:uri)],
    \ ]
endfunction

function! s:CopyText(text) abort
  call setreg('"', a:text)
  if has('clipboard')
    call setreg('+', a:text)
  endif
  redraw
  echo 'Copied: ' . a:text
endfunction

function! s:CopyFileRefSink(line) abort
  let l:i = str2nr(matchstr(a:line, '^\d\+')) - 1
  if l:i >= 0 && l:i < len(s:file_refs)
    call s:CopyText(s:file_refs[l:i][1])
  endif
endfunction

function! s:CopyFileRef() abort
  if empty(expand('%'))
    call s:FileUtilError('copy: ファイル名のないバッファです')
    return
  endif
  let s:file_refs = s:FileRefs()
  let l:items = map(copy(s:file_refs), '(v:key + 1) . ". " . v:val[0] . ": " . v:val[1]')
  if exists('*fzf#run') && exists('*fzf#wrap')
    call fzf#run(fzf#wrap({
      \ 'source':  l:items,
      \ 'sink':    function('s:CopyFileRefSink'),
      \ 'options': ['--prompt=Copy> ', '--layout=reverse', '--height=~50%', '--cycle'],
      \ }))
  else
    let l:n = inputlist(['Copy:'] + l:items)
    if l:n >= 1 && l:n <= len(l:items)
      call s:CopyFileRefSink(l:items[l:n - 1])
    endif
  endif
endfunction

" --- ,,o: 開く ---
let s:open_external_exts = [
  \ 'pdf', 'png', 'jpg', 'jpeg', 'gif', 'webp', 'bmp', 'tif', 'tiff', 'heic', 'svg', 'ico',
  \ 'mp4', 'mov', 'm4v', 'avi', 'mkv', 'webm', 'mp3', 'm4a', 'wav', 'flac', 'aac',
  \ 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'key', 'numbers', 'pages',
  \ 'zip', 'gz', 'tgz', 'bz2', 'xz', '7z', 'rar', 'dmg',
  \ ]

" 外部アプリで開く。同じ拡張子は1回の open、URL は1件ずつ。キューで直列に実行する
" (open を同時に複数出すと QuickTime などが1件だけ開く)
let s:open_queue = []
let s:open_pump_active = 0

function! s:IsExternalOpen(path) abort
  return !isdirectory(a:path) && index(s:open_external_exts, tolower(fnamemodify(a:path, ':e'))) >= 0
endfunction

" kind は 'url' か 'file'。ファイルを複数渡すのは macOS の open だけ
function! s:SingleOpenCommand(kind, target) abort
  if has('mac')
    return a:kind ==# 'url' ? ['open', a:target] : ['open', '--', a:target]
  elseif get(s:, 'is_termux', 0) || exists('$TERMUX_VERSION')
    return [a:kind ==# 'url' ? 'termux-open-url' : 'termux-open', a:target]
  endif
  return ['xdg-open', a:target]
endfunction

" items は {'kind':'url'/'file', 'target':..., 'ext':拡張子}。出現順を保ち、同じ拡張子は先の open に足す
" a:1 が 1 のとき拡張子でまとめる。省略時は MacVim (has('mac')) だけまとめる
function! s:CoalesceExternalOpens(items, ...) abort
  let l:batch = get(a:, 1, has('mac'))
  let l:cmds = []
  let l:ext_at = {}
  for l:it in a:items
    if l:it.kind ==# 'url' || !l:batch
      call add(l:cmds, s:SingleOpenCommand(l:it.kind, l:it.target))
    elseif has_key(l:ext_at, l:it.ext)
      call add(l:cmds[l:ext_at[l:it.ext]], l:it.target)
    else
      let l:ext_at[l:it.ext] = len(l:cmds)
      call add(l:cmds, ['open', '--', l:it.target])
    endif
  endfor
  return l:cmds
endfunction

function! s:EnqueueOpenCommands(cmds) abort
  if empty(a:cmds)
    return
  endif
  call extend(s:open_queue, a:cmds)
  if !s:open_pump_active
    let s:open_pump_active = 1
    call s:OpenExternalPump()
  endif
endfunction

" キューの先頭を1つ実行し、終了したら次へ。引数は exit_cb の (job, status)
function! s:OpenExternalPump(...) abort
  while !empty(s:open_queue)
    let l:cmd = remove(s:open_queue, 0)
    if !executable(l:cmd[0])
      call s:FileUtilError('open: ' . l:cmd[0] . ' が見つかりません')
      continue
    endif
    let l:args = l:cmd[1:]
    if get(l:args, 0, '') ==# '--'
      let l:args = l:args[1:]
    endif
    echo 'open: ' . join(l:args, ' ')
    if has('job')
      try
        call job_start(l:cmd, {'stoponexit': '', 'exit_cb': function('s:OpenExternalPump')})
      catch
        call s:FileUtilError('open: ' . l:cmd[0] . ' を起動できません')
        continue
      endtry
      return
    endif
    call system(join(map(copy(l:cmd), 'shellescape(v:val)')) . ' >/dev/null 2>&1')
  endwhile
  let s:open_pump_active = 0
endfunction

function! s:OpenExternal(target, kind) abort
  call s:EnqueueOpenCommands([s:SingleOpenCommand(a:kind, a:target)])
endfunction

" str 中の pat の全一致を [matchlist, 開始, 終了](0始まりのバイト位置・終了は含まない)で返す
function! s:AllMatches(str, pat) abort
  let l:res = []
  let l:start = 0
  while 1
    let l:pos = matchstrpos(a:str, a:pat, l:start)
    if l:pos[1] < 0
      return l:res
    endif
    call add(l:res, [matchlist(a:str, a:pat, l:pos[1]), l:pos[1], l:pos[2]])
    let l:start = max([l:pos[2], l:pos[1] + 1])
  endwhile
endfunction

" 参照リンクの定義 [ref]: dest を今のバッファから集める(キーは小文字)
function! s:RefDefinitions() abort
  let l:defs = {}
  for l:line in getline(1, '$')
    let l:m = matchlist(l:line, '^ \{0,3}\[\([^]]\+\)\]:\s*\(<[^>]*>\|\S\+\)')
    if !empty(l:m) && !has_key(l:defs, tolower(l:m[1]))
      let l:defs[tolower(l:m[1])] = s:MdUnescape(l:m[2])
    endif
  endfor
  return l:defs
endfunction

" Markdown のバックスラッシュエスケープ(\[ など)を戻す
function! s:MdUnescape(str) abort
  return substitute(a:str, '\\\([[:punct:]]\)', '\1', 'g')
endfunction

" URL 末尾の句読点と対になっていない閉じ括弧を外す
function! s:TrimUrl(url) abort
  let l:url = a:url
  while !empty(l:url)
    let l:last = l:url[-1:]
    if l:last =~# '[.,;:!?''"*]'
      let l:url = l:url[:-2]
    elseif l:last ==# ')' && count(l:url, ')') > count(l:url, '(')
      let l:url = l:url[:-2]
    elseif l:last ==# ']' && count(l:url, ']') > count(l:url, '[')
      let l:url = l:url[:-2]
    else
      break
    endif
  endwhile
  return l:url
endfunction

let s:open_scheme_pat = '[A-Za-z][A-Za-z0-9+.-]*://'
" Markdown の宛先: <...> か、空白を含まず1段の括弧を許す文字列。後ろに "タイトル" を許す
let s:md_dest_pat = '\(<[^<>]*>\|\%([^()[:space:]]\|([^()[:space:]]*)\)\+\)\%(\s\+"[^"]*"\)\='

" 1行の中のリンクを全部拾う。要素は {'s': 開始, 'e': 終了, 'pri': 優先度, 'cands': 試す文字列}
" pri: 1=インラインリンク 2=自動リンク 3=参照リンク 4=scheme:// (ここまでは明示的なリンク)
"      5=引用符の中 6=\ エスケープの空白を含む名前 7=isfname の文字を : でつないだもの 8=その : 区切りの部分
function! s:LinksInLine(line, defs) abort
  let l:items = []
  for [l:m, l:s, l:e] in s:AllMatches(a:line, '\[\%([^]\\]\|\\.\)*\](' . s:md_dest_pat . ')')
    call add(l:items, {'s': l:s, 'e': l:e, 'pri': 1, 'cands': [s:MdUnescape(l:m[1])]})
  endfor
  for [l:m, l:s, l:e] in s:AllMatches(a:line, '<\(' . s:open_scheme_pat . '[^<>[:space:]]*\)>')
    call add(l:items, {'s': l:s, 'e': l:e, 'pri': 2, 'cands': [l:m[1]]})
  endfor
  " [text][ref] / [ref][] / [ref]。定義があるものだけ
  for [l:m, l:s, l:e] in s:AllMatches(a:line, '\[\(\%([^]\\]\|\\.\)\+\)\]\%(\[\([^]]*\)\]\)\=')
    let l:key = tolower(empty(l:m[2]) ? l:m[1] : l:m[2])
    if has_key(a:defs, l:key)
      call add(l:items, {'s': l:s, 'e': l:e, 'pri': 3, 'cands': [a:defs[l:key]]})
    endif
  endfor
  " ASCII の空白以外。日本語が続いていてもそこで切る
  for [l:m, l:s, l:e] in s:AllMatches(a:line, s:open_scheme_pat . '\%([!-~]\&[^<>"`]\)*')
    call add(l:items, {'s': l:s, 'e': l:e, 'pri': 4, 'cands': [s:TrimUrl(l:m[0])]})
  endfor
  for l:q in ['"', "'"]
    for [l:m, l:s, l:e] in s:AllMatches(a:line, l:q . '\([^' . l:q . ']\+\)' . l:q)
      call add(l:items, {'s': l:s, 'e': l:e, 'pri': 5, 'cands': [l:m[1]]})
    endfor
  endfor
  let l:fc = '\%(\f\|\\ \)'
  for [l:m, l:s, l:e] in s:AllMatches(a:line, l:fc . '\+\%(:' . l:fc . '\+\)*')
    if l:m[0] =~# '\\ '
      call add(l:items, {'s': l:s, 'e': l:e, 'pri': 6, 'cands': [substitute(l:m[0], '\\ ', ' ', 'g')]})
    endif
  endfor
  for [l:m, l:s, l:e] in s:AllMatches(a:line, '\f\+\%(:\f\+\)*')
    call add(l:items, {'s': l:s, 'e': l:e, 'pri': 7, 'cands': [l:m[0]]})
    if l:m[0] =~# ':'
      for [l:p, l:ps, l:pe] in s:AllMatches(l:m[0], '\f\+')
        call add(l:items, {'s': l:s + l:ps, 'e': l:s + l:pe, 'pri': 8, 'cands': [l:p[0]]})
      endfor
    endif
  endfor
  return l:items
endfunction

" カーソル位置の候補(試す順)。明示的なリンクの上ならそれだけ
function! s:CandsAtCursor() abort
  let l:col = col('.') - 1
  let l:items = filter(s:LinksInLine(getline('.'), s:RefDefinitions()), 'v:val.s <= l:col && l:col < v:val.e')
  call sort(l:items, {a, b -> a.pri - b.pri})
  if empty(l:items)
    return []
  elseif l:items[0].pri <= 4
    return l:items[0].cands
  endif
  let l:cands = []
  for l:it in l:items
    let l:cands += l:it.cands
  endfor
  return uniq(l:cands)
endfunction

" 行の中で開く対象(重なりは優先度の高いものを採り、出現順に並べる)
function! s:LinksToOpen(line, defs) abort
  let l:items = sort(s:LinksInLine(a:line, a:defs), {a, b -> a.pri != b.pri ? a.pri - b.pri : a.s - b.s})
  let l:taken = []
  for l:it in l:items
    if l:it.pri == 8 || !empty(filter(copy(l:taken), 'l:it.s < v:val.e && v:val.s < l:it.e'))
      continue
    endif
    " ファイル名は / を含むか ~/ ./ で始まるものだけ
    if l:it.pri == 7 && l:it.cands[0] !~# '/'
      continue
    endif
    call add(l:taken, l:it)
  endfor
  return sort(l:taken, {a, b -> a.s - b.s})
endfunction

" v で1行の中だけを選んだときの文字列。それ以外は ''
function! s:VisualText() abort
  if visualmode() !=# 'v' || line("'<") != line("'>")
    return ''
  endif
  let l:s = getline("'<")
  let l:c1 = col("'<") - 1
  let l:c2 = col("'>") - 1
  let l:end = l:c2 + strlen(matchstr(l:s[l:c2 :], '.'))
  return trim(l:s[l:c1 : l:end - 1])
endfunction

" ~ と $VAR / ${VAR} だけを展開する(ワイルドカードは展開しない)
function! s:ExpandPath(p) abort
  let l:p = substitute(a:p, '^\~\ze\%(/\|$\)', '\=$HOME', '')
  return substitute(l:p, '\$\%(\(\w\+\)\|{\(\w\+\)}\)',
    \ '\=getenv(submatch(1) . submatch(2)) is v:null ? submatch(0) : getenv(submatch(1) . submatch(2))', 'g')
endfunction

" p を実在のパスに解決する(相対パスは今のファイルのディレクトリ → カレントの順)。なければ ''
function! s:ResolvePath(p) abort
  let l:p = s:ExpandPath(a:p)
  if empty(l:p)
    return ''
  endif
  if l:p =~# '^/'
    let l:cands = [l:p]
  else
    let l:cands = []
    if !empty(expand('%'))
      call add(l:cands, expand('%:p:h') . '/' . l:p)
    endif
    call add(l:cands, getcwd() . '/' . l:p)
  endif
  for l:c in l:cands
    if filereadable(l:c) || isdirectory(l:c)
      return simplify(l:c)
    endif
  endfor
  return ''
endfunction

" 見出しのスラッグ(GitHub 風: 小文字化・ASCII 記号を除く・空白を - に)
function! s:HeadingSlug(text) abort
  let l:t = tolower(trim(a:text))
  let l:t = substitute(l:t, '[!"#$%&''()*+,./:;<=>?@\[\\\]^`{|}~]', '', 'g')
  return substitute(l:t, '\s', '-', 'g')
endfunction

function! s:JumpHeading(frag) abort
  let l:want = s:HeadingSlug(a:frag)
  for l:lnum in range(1, line('$'))
    let l:m = matchlist(getline(l:lnum), '^#\{1,6}\s\+\(.\{-}\)\s*#*\s*$')
    if !empty(l:m) && s:HeadingSlug(l:m[1]) ==# l:want
      call cursor(l:lnum, 1)
      return
    endif
  endfor
  echohl WarningMsg | echo 'open: 見出しが見つかりません: #' . a:frag | echohl None
endfunction

function! s:OpenPath(path, lnum, cnum, frag) abort
  if isdirectory(a:path)
    execute 'tabedit ' . fnameescape(a:path)
    return
  endif
  if s:IsExternalOpen(a:path)
    call s:OpenExternal(a:path, 'file')
    return
  endif
  execute 'tabedit ' . fnameescape(a:path)
  if a:lnum > 0
    call cursor(a:lnum, a:cnum > 0 ? a:cnum : 1)
  elseif !empty(a:frag)
    call s:JumpHeading(a:frag)
  endif
endfunction

" 文字列 target を開く対象に解決する
" {'kind': 'url', 'url': ...} / {'kind': 'path', 'path': ..., 'lnum', 'cnum', 'frag'}。見つからなければ {}
function! s:ResolveTarget(target) abort
  let l:t = trim(a:target)
  if l:t =~# '^<.*>$'
    let l:t = substitute(l:t[1:-2], '\\\([<>]\)', '\1', 'g')
  endif
  if empty(l:t)
    return {}
  endif
  " file:// はファイルとして扱う
  if l:t =~? '^file://'
    let l:rest = substitute(l:t, '\c^file://\%(localhost\)\=', '', '')
    let l:path = s:UrlDecode(substitute(l:rest, '#.*', '', ''))
    if filereadable(l:path) || isdirectory(l:path)
      return {'kind': 'path', 'path': l:path, 'lnum': 0, 'cnum': 0, 'frag': s:UrlDecode(matchstr(l:rest, '#\zs.*'))}
    endif
    return {}
  endif
  if l:t =~# '^' . s:open_scheme_pat
    return {'kind': 'url', 'url': l:t}
  endif
  " ファイル: そのまま → :行(:列) を外す → #見出し を外す → 末尾の日本語を外す。それぞれ %XX を戻した形も試す
  let l:tries = [[l:t, 0, 0, '']]
  let l:m = matchlist(l:t, '^\(.\{-1,}\):\(\d\+\)\%(:\(\d\+\)\)\=$')
  if !empty(l:m)
    call add(l:tries, [l:m[1], str2nr(l:m[2]), str2nr(l:m[3]), ''])
  endif
  let l:m = matchlist(l:t, '^\([^#]\+\)#\(.*\)$')
  if !empty(l:m)
    call add(l:tries, [l:m[1], 0, 0, l:m[2]])
  endif
  " 「foo.mdを参照」のように日本語が続いている場合
  let l:ascii = substitute(l:t, '[^\x01-\x7f]\+$', '', '')
  if l:ascii !=# l:t && !empty(l:ascii)
    call add(l:tries, [l:ascii, 0, 0, ''])
  endif
  for l:decode in [0, 1]
    for [l:p, l:lnum, l:cnum, l:frag] in l:tries
      let l:path = s:ResolvePath(l:decode ? s:UrlDecode(l:p) : l:p)
      if !empty(l:path)
        return {'kind': 'path', 'path': l:path, 'lnum': l:lnum, 'cnum': l:cnum, 'frag': l:decode ? s:UrlDecode(l:frag) : l:frag}
      endif
    endfor
  endfor
  return {}
endfunction

function! s:OpenResolved(r) abort
  if a:r.kind ==# 'url'
    call s:OpenExternal(a:r.url, 'url')
  else
    call s:OpenPath(a:r.path, a:r.lnum, a:r.cnum, a:r.frag)
  endif
endfunction

" 候補を順に試し、最初に解決できたものを開く
function! s:OpenFirst(cands) abort
  if empty(a:cands) || empty(trim(a:cands[0]))
    call s:FileUtilError('open: 対象がありません')
    return
  endif
  for l:c in a:cands
    let l:r = s:ResolveTarget(l:c)
    if !empty(l:r)
      call s:OpenResolved(l:r)
      return
    endif
  endfor
  call s:FileUtilError('open: 見つかりません: ' . trim(a:cands[0]))
endfunction

" 範囲の各行のリンクを全部開く(出現順・重複は1つに)
function! s:OpenLinesInRange(l1, l2) abort
  let l:defs = s:RefDefinitions()
  let l:targets = []
  let l:seen = {}
  let l:missing = []
  for l:lnum in range(a:l1, a:l2)
    let l:line = getline(l:lnum)
    let l:found = 0
    for l:it in s:LinksToOpen(l:line, l:defs)
      let l:r = s:ResolveTarget(l:it.cands[0])
      if empty(l:r)
        " 明示的なリンクだけ「見つからない」に数える(引用符やファイル名らしき文字列は黙って捨てる)
        if l:it.pri <= 4 && index(l:missing, l:it.cands[0]) < 0
          call add(l:missing, l:it.cands[0])
        endif
        continue
      endif
      let l:found = 1
      let l:key = l:r.kind ==# 'url' ? l:r.url : l:r.path
      if !has_key(l:seen, l:key)
        let l:seen[l:key] = 1
        call add(l:targets, l:r)
      endif
    endfor
    " 開けるものがなく、行全体が実在するパスなら(空白を含むパスの一覧用)
    if !l:found && !empty(trim(l:line))
      let l:r = s:ResolveTarget(l:line)
      if !empty(l:r) && l:r.kind ==# 'path' && !has_key(l:seen, l:r.path)
        let l:seen[l:r.path] = 1
        call add(l:targets, l:r)
      endif
    endif
  endfor
  if len(l:targets) > s:open_confirm_over
    redraw
    if input(printf('%d件開きます。よろしいですか? (y/[n]): ', len(l:targets))) !=# 'y'
      redraw
      echo 'open: 中止しました'
      return
    endif
  endif
  let l:external = []
  for l:r in l:targets
    if l:r.kind ==# 'url'
      call add(l:external, {'kind': 'url', 'target': l:r.url})
    elseif s:IsExternalOpen(l:r.path)
      call add(l:external, {'kind': 'file', 'target': l:r.path, 'ext': tolower(fnamemodify(l:r.path, ':e'))})
    else
      call s:OpenPath(l:r.path, l:r.lnum, l:r.cnum, l:r.frag)
    endif
  endfor
  call s:EnqueueOpenCommands(s:CoalesceExternalOpens(l:external))
  redraw
  let l:msg = printf('開いた: %d件 / 見つからない: %d件', len(l:targets), len(l:missing))
  if !empty(l:missing)
    let l:msg .= ' (' . join(l:missing[:2], ', ') . (len(l:missing) > 3 ? ', …' : '') . ')'
  endif
  echo 'open: ' . l:msg
endfunction

" これより多く開くときは確認する
let s:open_confirm_over = 10

function! s:OpenUnderCursor(visual) abort
  if !a:visual
    call s:OpenFirst(s:CandsAtCursor())
    return
  endif
  " v で1行の中だけを選んだときは、選んだ文字列そのものを開く
  let l:text = s:VisualText()
  if !empty(l:text)
    call s:OpenFirst([l:text])
  else
    call s:OpenLinesInRange(line("'<"), line("'>"))
  endif
endfunction

nnoremap <C-W><C-Y> :<C-U>call <SID>CopyFileRef()<CR>
nnoremap <silent> ,,o :<C-U>call <SID>OpenUnderCursor(0)<CR>
xnoremap <silent> ,,o :<C-U>call <SID>OpenUnderCursor(1)<CR>
" }}}
" セッション保存・復元（明示実行のみ） {{{
" ~/.session.vim/ 配下に YYYY-MM-DD_HH:MM:SS[_コメント].vim（ローカルTZ）で保存。終了時・起動時の自動はしない
" 保存時に任意コメント可。復元・削除は常に選択式。一覧は新しい順（先頭＝最新）
set sessionoptions=blank,buffers,curdir,folds,help,tabpages,winsize,winpos
let s:session_dir = expand('~/.session.vim')

function! s:SessionStamp() abort
  return strftime('%Y-%m-%d_%H:%M:%S')
endfunction

function! s:SessionSanitizeComment(comment) abort
  let l:c = substitute(a:comment, '[\r\n\t]', ' ', 'g')
  let l:c = substitute(l:c, '[/\\:*?"<>|]', '', 'g')
  let l:c = substitute(l:c, '\s\+', '_', 'g')
  let l:c = substitute(l:c, '^_\+\|_\+$', '', 'g')
  return l:c
endfunction

function! s:SessionNewPath(...) abort
  let l:stamp = s:SessionStamp()
  let l:comment = s:SessionSanitizeComment(get(a:, 1, ''))
  let l:base = l:stamp . (empty(l:comment) ? '' : '_' . l:comment)
  let l:path = s:session_dir . '/' . l:base . '.vim'
  let l:i = 1
  while filereadable(l:path)
    let l:path = s:session_dir . '/' . l:base . '_' . l:i . '.vim'
    let l:i += 1
  endwhile
  return l:path
endfunction

function! s:SessionList() abort
  if !isdirectory(s:session_dir)
    return []
  endif
  let l:files = glob(s:session_dir . '/*.vim', 0, 1)
  call sort(l:files)
  call reverse(l:files)
  return l:files
endfunction

function! s:SessionPathByName(name) abort
  let l:path = s:session_dir . '/' . a:name
  return filereadable(l:path) ? l:path : ''
endfunction

function! s:SessionSave() abort
  if !isdirectory(s:session_dir)
    call mkdir(s:session_dir, 'p')
  endif
  let l:comment = input('Session comment (optional): ')
  redraw
  let l:path = s:SessionNewPath(l:comment)
  execute 'mksession!' fnameescape(l:path)
  echo 'Session saved: ' . l:path
endfunction

function! s:SessionLoadFrom(path) abort
  if !filereadable(a:path)
    echoerr 'Session file not found: ' . a:path
    return
  endif
  execute 'source' fnameescape(a:path)
  echo 'Session loaded: ' . a:path
endfunction

function! s:SessionLoadSink(name) abort
  let l:path = s:SessionPathByName(a:name)
  if empty(l:path)
    echoerr 'Session not found: ' . a:name
    return
  endif
  call s:SessionLoadFrom(l:path)
endfunction

function! s:SessionLoad() abort
  let l:files = s:SessionList()
  if empty(l:files)
    echo 'No sessions'
    return
  endif
  let l:names = map(copy(l:files), 'fnamemodify(v:val, ":t")')
  if exists('*fzf#run') && exists('*fzf#wrap')
    call fzf#run(fzf#wrap({
      \ 'source': l:names,
      \ 'sink': function('s:SessionLoadSink'),
      \ 'options': ['--prompt=SessionLoad> ', '--layout=reverse', '--height=~50%', '--cycle', '--no-multi'],
    \ }))
  else
    let l:n = inputlist(['Sessions:'] + map(copy(l:names), 'printf("%d. %s", v:key + 1, v:val)'))
    if l:n >= 1 && l:n <= len(l:files)
      call s:SessionLoadFrom(l:files[l:n - 1])
    endif
  endif
endfunction

function! s:SessionClearSink(names) abort
  if empty(a:names)
    return
  endif
  let l:deleted = 0
  for l:name in a:names
    let l:path = s:SessionPathByName(l:name)
    if !empty(l:path) && delete(l:path) == 0
      let l:deleted += 1
    endif
  endfor
  echo printf('Deleted %d session(s)', l:deleted)
endfunction

function! s:SessionClear() abort
  let l:files = s:SessionList()
  if empty(l:files)
    echo 'No sessions'
    return
  endif
  let l:names = map(copy(l:files), 'fnamemodify(v:val, ":t")')
  if exists('*fzf#run') && exists('*fzf#wrap')
    call fzf#run(fzf#wrap({
      \ 'source': l:names,
      \ 'sink*': function('s:SessionClearSink'),
      \ 'options': ['--prompt=SessionClear> ', '--layout=reverse', '--height=~50%', '--cycle', '--multi'],
    \ }))
  else
    let l:n = inputlist(['Delete session:'] + map(copy(l:names), 'printf("%d. %s", v:key + 1, v:val)'))
    if l:n >= 1 && l:n <= len(l:files)
      call s:SessionClearSink([l:names[l:n - 1]])
    endif
  endif
endfunction

command! SessionSave call s:SessionSave()
command! SessionLoad call s:SessionLoad()
command! SessionClear call s:SessionClear()
" }}}
" コマンドパレット {{{
" ,<Space>(カンマ + スペース)で主なキーを、キーか機能名で絞り込んで実行する(ビジュアルモードから開くとビジュアル用だけ)
" 一覧は [キー(マッピングの表記), モード(n / x), 機能名]。増やすときはここに1行足す
" 割り当てのないキーは一覧に出さない
" キーの代わりにコマンドを実行するときは キーを '' にし、4つ目に {'run': Exコマンド, 'when': 表示する条件の式} を書く
" サブメニューは キーを '' にし、4つ目に {'menu': 名前} を書く。中身は s:palette_menus[名前] に同じ形式で並べる
" サブメニューの中にも 'menu' の項目を置ける(何段でも)。中に出せる項目がないサブメニューは一覧に出さない
let s:palette_menus = {
  \ 'session': [
  \   ['', 'n', 'セッションを保存 SessionSave', {'run': 'SessionSave'}],
  \   ['', 'n', 'セッションを復元 SessionLoad', {'run': 'SessionLoad', 'when': '!empty(s:SessionList())'}],
  \   ['', 'n', 'セッションを選択削除 SessionClear', {'run': 'SessionClear', 'when': '!empty(s:SessionList())'}],
  \ ],
  \ 'utilities': [
  \   [',cdf', 'n', 'このウィンドウのカレントディレクトリを開いているファイルの場所に(lcd)'],
  \   [',cdp', 'n', 'このウィンドウのカレントディレクトリをプロジェクトのルートに(lcd)'],
  \   ['<C-W><C-U><C-T>', 'n', '開いているファイルを utf-8 で開き直す'],
  \   ['<C-W><C-W><C-R>', 'n', 'ウィンドウのサイズを変える WinResizer'],
  \   ['<C-W><C-W><C-G>', 'n', 'GUI のウィンドウのサイズを変える WinResizer'],
  \   ['', 'n', 'リモートリポジトリ(GitHub など)の今の行の URL をコピー YankRemoteURL', {'run': 'YankRemoteURL', 'when': 'exists(":YankRemoteURL") == 2'}],
  \ ],
  \ }
let s:palette_items = [
  \ ['<C-W><C-E>', 'n', '開いているファイルを外部アプリで開く'],
  \ ['<C-W><C-Y>', 'n', '開いているファイルのパス・リンクをコピー'],
  \ [',,o', 'n', 'カーソル下のファイル/URL/リンクを開く'],
  \ [',,o', 'x', '選択範囲のファイル/URL/リンクを開く'],
  \ [',vb', 'n', 'Vestibulet ブックマークを開く', {'when': 'has("mac") && filereadable(s:VestibuletVbAbs())'}],
  \ [',vr', 'n', 'Vestibulet 関連項目を開く', {'when': 'has("mac") && filereadable(s:VestibuletVbAbs())'}],
  \ ['', 'n', 'session ...', {'menu': 'session'}],
  \ ['', 'n', 'utilities ...', {'menu': 'utilities'}],
  \ ]

" --- ここから下は dotfiles / portable-dotfiles で共通 ---
" <C-W><C-E> → Ctrl+W Ctrl+E
function! s:PaletteLabel(key) abort
  return trim(substitute(a:key, '<C-\(\a\)>', '\="Ctrl+" . toupper(submatch(1)) . " "', 'g'))
endfunction

" items のうち今のモードで出す項目(キーは割り当てがあるもの、'when' は条件を満たすもの、'menu' は中に出せる項目があるもの)
" a:1 は中身を調べている途中のサブメニューの名前(互いに開き合うサブメニューで止まらないように)
function! s:PaletteEntries(mode, items, ...) abort
  let l:seen = get(a:, 1, [])
  let l:res = []
  for l:it in a:items
    let l:opt = get(l:it, 3, {})
    if l:it[1] !=# a:mode
      continue
    elseif empty(l:it[0]) ? !has_key(l:opt, 'run') && !has_key(l:opt, 'menu') : empty(maparg(l:it[0], a:mode))
      continue
    elseif has_key(l:opt, 'when') && !eval(l:opt.when)
      continue
    elseif has_key(l:opt, 'menu') && (index(l:seen, l:opt.menu) >= 0
          \ || empty(s:PaletteEntries(a:mode, get(s:palette_menus, l:opt.menu, []), l:seen + [l:opt.menu])))
      continue
    endif
    call add(l:res, l:it)
  endfor
  return l:res
endfunction

" 直前の fzf 確定(Enter)などが typeahead に残ると、次の fzf の最初のキーが無視されることがあるので捨てる
function! s:PaletteFlushKeys() abort
  while getchar(0)
  endwhile
endfunction

" timer 経由で開いた fzf は startinsert が効かず Terminal-Normal のままになり、最初のキーが「挿入開始」に食われることがある
" feedkeys('i') はコールバック復帰後に効くので、そのときだけ使う(,Space 直開きでは使わない)
let s:palette_need_insert = 0
function! s:PaletteEnsureInsert() abort
  if !s:palette_need_insert
    return
  endif
  let s:palette_need_insert = 0
  call s:PaletteFlushKeys()
  if &filetype ==# 'fzf'
    call feedkeys('i', 'n')
  endif
endfunction

function! s:PaletteExec(cmd, ...) abort
  call s:PaletteFlushKeys()
  execute a:cmd
  call s:PaletteEnsureInsert()
endfunction

" 選んだ項目を実行する。キーは押したのと同じように送る(ビジュアルは gv で選択し直してから)
" コマンドとサブメニューは fzf を閉じて元のウィンドウに戻ってから実行する(開く)
" 遅延は前の fzf の teardown と Enter の食い残り対策
function! s:PaletteRun(mode, item) abort
  let l:opt = get(a:item, 3, {})
  if has_key(l:opt, 'menu')
    let s:palette_need_insert = 1
    call timer_start(20, function('s:Palette', [a:mode, s:palette_path + [l:opt.menu]]))
    return
  elseif has_key(l:opt, 'run')
    let s:palette_need_insert = 1
    call timer_start(20, function('s:PaletteExec', [l:opt.run]))
    return
  endif
  if a:mode ==# 'x'
    call feedkeys('gv', 'n')
  endif
  call feedkeys(eval('"' . substitute(escape(a:item[0], '\"'), '<', '\\<', 'g') . '"'), 'm')
endfunction

function! s:PaletteSink(line) abort
  let l:i = str2nr(matchstr(a:line, '^\d\+'))
  if l:i >= 1 && l:i <= len(s:palette_current)
    call s:PaletteRun(s:palette_mode, s:palette_current[l:i - 1])
  endif
endfunction

" a:1 は開くサブメニューの名前の並び(['utilities'] なら utilities。省略で一番上)
function! s:Palette(mode, ...) abort
  call s:PaletteFlushKeys()
  let s:palette_mode = a:mode
  let s:palette_path = get(a:, 1, [])
  let l:items = empty(s:palette_path) ? s:palette_items : get(s:palette_menus, s:palette_path[-1], [])
  let s:palette_current = s:PaletteEntries(a:mode, l:items)
  let l:title = join(['palette'] + s:palette_path, '/')
  if empty(s:palette_current)
    let s:palette_need_insert = 0
    echo l:title . ': 使えるキーがありません'
    return
  endif
  " キーの列の幅は 16 か、一番長いキーに合わせる
  let l:w = max([16] + map(copy(s:palette_current), 'strwidth(s:PaletteLabel(v:val[0]))'))
  let l:lines = map(copy(s:palette_current), 'printf("%d\t%-*s %s", v:key + 1, l:w, s:PaletteLabel(v:val[0]), v:val[2])')
  if exists('*fzf#run') && exists('*fzf#wrap')
    call fzf#run(fzf#wrap({
      \ 'source':  l:lines,
      \ 'sink':    function('s:PaletteSink'),
      \ 'options': ['--prompt=' . l:title . '> ', '--layout=reverse', '--height=~50%', '--cycle', '--no-multi',
      \              '--delimiter=' . "\t", '--with-nth=2..'],
      \ }))
    call s:PaletteEnsureInsert()
  else
    let s:palette_need_insert = 0
    let l:n = inputlist([l:title . ':'] + map(copy(l:lines), 'substitute(v:val, "\t", ". ", "")'))
    if l:n >= 1 && l:n <= len(l:lines)
      call s:PaletteSink(l:lines[l:n - 1])
    endif
  endif
endfunction

nnoremap <silent> ,<Space> :<C-u>call <SID>Palette('n')<CR>
xnoremap <silent> ,<Space> :<C-u>call <SID>Palette('x')<CR>
" }}}
" Vestibuletブックマーク (,vb) {{{
" データ取得と開く処理は共通コマンド vb (bin/mac/vb) に寄せ、ここは fzf の表示と選んだ後の開き方だけを持つ
" 一覧の行はTSV: id kind 名前 パス/URL 関連数 利用可 ブックマーク タグ 最終アクセス パス URL 関連注記
function! s:VestibuletVbAbs() abort
  let l:p = exepath('vb')
  if empty(l:p)
    let l:p = expand('~/bin/mac/vb')
  endif
  return l:p
endfunction

function! s:VestibuletSink(lines) abort
  if empty(a:lines)
    return
  endif
  " --expect を使うと1行目は押したキー (Ctrl-T/Ctrl-V/Ctrl-Y、Enterなら '') が来る
  let l:key = ''
  let l:selected = a:lines
  if len(a:lines) >= 2
    let l:key = a:lines[0]
    let l:selected = a:lines[1:]
  endif
  if empty(l:selected)
    return
  endif
  let l:vb = s:VestibuletVbAbs()
  if l:key !=# 'ctrl-y' && len(l:selected) > get(s:, 'open_confirm_over', 10)
    redraw
    if input(printf('%d件開きます。よろしいですか? (y/[n]): ', len(l:selected))) !=# 'y'
      redraw
      echomsg 'open: 中止しました'
      return
    endif
  endif
  if l:key ==# 'ctrl-y'
    let l:texts = []
    for l:line in l:selected
      if empty(l:line)
        continue
      endif
      let l:f = split(l:line, "\t", 1)
      if len(l:f) < 5
        continue
      endif
      let l:text = !empty(get(l:f, 9, '')) ? l:f[9] : (!empty(get(l:f, 10, '')) ? l:f[10] : l:f[3])
      if !empty(l:text)
        call add(l:texts, l:text)
      endif
    endfor
    if empty(l:texts)
      return
    endif
    call system(shellescape(l:vb) . ' copy-text', join(l:texts, "\n"))
    if v:shell_error
      echohl ErrorMsg | echomsg 'vb: コピーに失敗しました' | echohl None
    else
      echomsg len(l:texts) . ' 件コピーしました'
    endif
    return
  endif
  let l:external_cmds = []
  for l:line in l:selected
    if empty(l:line)
      continue
    endif
    let l:f = split(l:line, "\t", 1)
    if len(l:f) < 5
      continue
    endif
    let l:id = l:f[0]
    let l:kind = l:f[1]
    let l:pou = l:f[3]
    let l:avail = get(l:f, 5, '0')
    let l:path = get(l:f, 9, '')
    let l:url = get(l:f, 10, '')
    " フォルダだけ :edit 系で開き(既定のExplorerに任せる)、それ以外は Vestibulet に委ねる
    if l:kind ==# 'folder' && l:avail ==# '1' && !empty(l:path) && isdirectory(l:path)
      if l:key ==# 'ctrl-t'
        execute 'tabedit ' . fnameescape(l:path)
      elseif l:key ==# 'ctrl-v'
        execute 'vsplit ' . fnameescape(l:path)
      else
        execute 'edit ' . fnameescape(l:path)
      endif
    elseif !empty(l:id)
      call add(l:external_cmds, [l:vb, 'open', l:id, 'default'])
    elseif !empty(l:path) && filereadable(l:path)
      " ディレクトリ内の一覧 (idなし): テキストは Vim で、それ以外は標準アプリで開く
      let l:mime = trim(system('file -b --mime-type ' . shellescape(l:path)))
      if !v:shell_error && (l:mime =~# '^text/' || index(['application/json', 'application/xml', 'application/javascript', 'application/x-sh'], l:mime) >= 0)
        if l:key ==# 'ctrl-t'
          execute 'tabedit ' . fnameescape(l:path)
        elseif l:key ==# 'ctrl-v'
          execute 'vsplit ' . fnameescape(l:path)
        else
          execute 'edit ' . fnameescape(l:path)
        endif
      else
        call add(l:external_cmds, ['open', l:path])
      endif
    elseif !empty(l:path) && isdirectory(l:path)
      call add(l:external_cmds, ['open', l:path])
    endif
  endfor
  if !empty(l:external_cmds)
    call s:EnqueueOpenCommands(l:external_cmds)
  endif
endfunction

function! s:Vestibulet() abort
  " exists() は autoload を読み込まないため、ファイルの有無も併せて見る
  if !exists('*fzf#run') && empty(globpath(&runtimepath, 'autoload/fzf.vim'))
    echohl ErrorMsg | echomsg 'fzf がありません' | echohl None
    return
  endif
  let l:vb = s:VestibuletVbAbs()
  if !filereadable(l:vb)
    echohl ErrorMsg | echomsg 'vb が見つかりません: ' . l:vb | echohl None
    return
  endif
  let l:qvb = shellescape(l:vb)
  let l:opts = [
    \ '--prompt=[VESTIBULET BOOKMARK] ',
    \ '--header=Ctrl-R: 関連 / Ctrl-B: ブックマーク / Alt-→: 入る / Alt-←: 戻る / Ctrl-Y: コピー',
    \ '--layout=reverse',
    \ '--height=~60%',
    \ '--cycle',
    \ '--tiebreak=index',
    \ '--multi',
    \ '--delimiter=' . "\t",
    \ '--with-nth=3,4,12',
    \ '--expect=ctrl-t,ctrl-v,ctrl-y',
    \ '--bind=alt-right:transform(' . l:qvb . ' enter-actions {10})',
    \ '--bind=alt-left:transform(' . l:qvb . ' back-actions)',
    \ '--bind=ctrl-r:transform(' . l:qvb . ' related-actions {1})',
    \ '--bind=ctrl-b:transform(' . l:qvb . ' bookmark-actions)',
    \ '--preview=' . l:qvb . ' preview {1} {10}',
    \ '--preview-window=right:45%:wrap',
    \ ]
  call fzf#run(fzf#wrap({
    \ 'source': l:qvb . ' list',
    \ 'sink*': function('s:VestibuletSink'),
    \ 'options': l:opts,
    \ }))
endfunction

" カレントバッファ (ファイル/ディレクトリ) に関連する項目を開く (,vr)
" 第1候補=開いているパス、第2候補=その親 (無名バッファ等はカレントディレクトリ)。
" 関連が無ければ空の一覧が開き、Ctrl-B でブックマーク一覧に切り替えられる。
function! s:VestibuletRelated() abort
  if !exists('*fzf#run') && empty(globpath(&runtimepath, 'autoload/fzf.vim'))
    echohl ErrorMsg | echomsg 'fzf がありません' | echohl None
    return
  endif
  let l:vb = s:VestibuletVbAbs()
  if !filereadable(l:vb)
    echohl ErrorMsg | echomsg 'vb が見つかりません: ' . l:vb | echohl None
    return
  endif
  let l:bufpath = expand('%:p')
  let l:candidates = []
  if !empty(l:bufpath) && (filereadable(l:bufpath) || isdirectory(l:bufpath))
    call add(l:candidates, l:bufpath)
    call add(l:candidates, fnamemodify(l:bufpath, ':h'))
  else
    call add(l:candidates, getcwd())
  endif
  let l:rows = []
  for l:candidate in l:candidates
    let l:out = system(shellescape(l:vb) . ' related-path ' . shellescape(l:candidate))
    if !v:shell_error && !empty(trim(l:out))
      let l:rows = split(trim(l:out), "\n")
      break
    endif
  endfor
  let l:qvb = shellescape(l:vb)
  let l:header = empty(l:rows)
    \ ? '関連項目なし (Ctrl-B: ブックマーク一覧)'
    \ : 'Ctrl-B: ブックマーク一覧 / Ctrl-R: 関連を再表示 / Alt-→: 入る / Alt-←: 戻る / Ctrl-Y: コピー'
  let l:opts = [
    \ '--prompt=[VESTIBULET RELATED] ',
    \ '--header=' . l:header,
    \ '--layout=reverse',
    \ '--height=~60%',
    \ '--cycle',
    \ '--tiebreak=index',
    \ '--multi',
    \ '--delimiter=' . "\t",
    \ '--with-nth=3,4,12',
    \ '--expect=ctrl-t,ctrl-v,ctrl-y',
    \ '--bind=alt-right:transform(' . l:qvb . ' enter-actions {10})',
    \ '--bind=alt-left:transform(' . l:qvb . ' back-actions)',
    \ '--bind=ctrl-r:transform(' . l:qvb . ' related-actions {1})',
    \ '--bind=ctrl-b:transform(' . l:qvb . ' bookmark-actions)',
    \ '--preview=' . l:qvb . ' preview {1} {10}',
    \ '--preview-window=right:45%:wrap',
    \ ]
  call fzf#run(fzf#wrap({
    \ 'source': l:rows,
    \ 'sink*': function('s:VestibuletSink'),
    \ 'options': l:opts,
    \ }))
endfunction

if has('mac')
  nnoremap <silent> ,vb :<C-u>call <SID>Vestibulet()<CR>
  nnoremap <silent> ,vr :<C-u>call <SID>VestibuletRelated()<CR>
endif
" }}}
" 開いているファイルをVSCodeなどいくつかのアプリケーションをfzfで選択的に開く {{{
if has("mac")
  " s:UrlEncode は「ファイル・URL のユーティリティ」で定義
  function! OpenWithEditor()
    let l:file = expand('%:p')

    " アプリの追加・変更はここだけ(書いた順に一覧表示される)
    let l:apps = [
      \ ['VSCode',  'code '        . shellescape(l:file)],
      \ ['Bokuchi', 'open -a Bokuchi ' . shellescape(l:file)],
      \ ['MacVimRemoteTab', 'open -a MacVimRemoteTab ' . shellescape(l:file)],
      \ ['Vestibulet Filer', 'open ' . shellescape('vestibulet://filer/open?path=' . s:UrlEncode(l:file))],
      \ ['Vestibulet Shelf', 'vestibulet shelf add --show ' . shellescape(l:file)],
      \ ['Vestibulet OpenRouter(ask)', 'vestibulet open-router ask ' . shellescape(l:file)],
    \ ]
    let l:cmds = {}
    for [l:name, l:cmd] in l:apps
      let l:cmds[l:name] = l:cmd
    endfor

    call fzf#run(fzf#wrap({
      \ 'source':  map(copy(l:apps), 'v:val[0]'),
      \ 'sink':    {choice -> system(l:cmds[choice])},
      \ 'options': ['--prompt=Open with> ', '--layout=reverse', '--height=~50%', '--cycle'],
    \ }))
  endfunction

  nnoremap <C-W><C-E> :<C-U>call OpenWithEditor()<CR>
endif
" }}}
" utf8で開きなおす {{{
nnoremap <C-W><C-U><C-T> :<C-U>e ++enc=utf8<CR>
" }}}
" 行番号表示関連 {{{
" 行番号のトグル: number と nonumber をトグル
nnoremap ,,n :set number!<CR>
" 相対行番号のトグル: relativenumber と norelativenumber をトグル
nnoremap ,,r :set relativenumber!<CR>
" relativenumber でカーソルより上(LineNrAbove)と下(LineNrBelow)の行番号を、目立たない程度に色分けする
" GUI は LineNr の文字色に orange(上)/cyan(下)を 4 割混ぜ、背景は LineNr と同じ。端末は 256 色のくすんだ色
" (violet は LineNr の青みがかった灰色に近く見分けにくいので、上は暖色・下は寒色にしている)
" 端末では LineNr の文字色(既定の 130)が上の 137 と近く見分けにくいので、LineNr の ctermfg だけ変える(GUI の色は変えない)
" 色は端末の solarized の 10 番(base01)。0〜15 番は端末の配色の色が出るので dark / light のどちらでも見える
" (240 などの 256 色の番号は固定の色なので、dark では暗すぎ、light ではまぶしくなる。iTerm の Solarized 配色が前提)
" カラースキームの読み込み・background の切替・起動完了で色が初期化されることがあるので、そのたびに付け直す
let s:linenr_tint = {'Above': ['#cb4b16', 137], 'Below': ['#2aa198', 109]}
let s:linenr_cterm_fg = 10
function! s:LineNrTint() abort
  let l:id = synIDtrans(hlID('LineNr'))
  let l:fg = synIDattr(l:id, 'fg#', 'gui')
  let l:bg = synIDattr(l:id, 'bg#', 'gui')
  let l:cbg = synIDattr(l:id, 'bg', 'cterm')
  execute 'highlight LineNr ctermfg=' . s:linenr_cterm_fg
  if l:fg !~# '^#\x\{6}$'
    let l:fg = &background ==# 'light' ? '#93a1a1' : '#586e75'
  endif
  for [l:pos, l:c] in items(s:linenr_tint)
    let l:mix = '#' . join(map(range(3), {_, i -> printf('%02x', float2nr(round(
      \ str2nr(l:fg[1 + i * 2 : 2 + i * 2], 16) * 0.6 + str2nr(l:c[0][1 + i * 2 : 2 + i * 2], 16) * 0.4)))}), '')
    execute 'highlight LineNr' . l:pos . ' guifg=' . l:mix . ' guibg=' . (l:bg =~# '^#\x\{6}$' ? l:bg : 'NONE')
      \ . ' ctermfg=' . l:c[1] . ' ctermbg=' . (empty(l:cbg) ? 'NONE' : l:cbg)
  endfor
endfunction
augroup MyLineNrTint
  autocmd!
  autocmd ColorScheme * call s:LineNrTint()
  autocmd OptionSet background call s:LineNrTint()
  autocmd VimEnter * call s:LineNrTint()
augroup END
call s:LineNrTint()
" }}}
" wrap表示関連 {{{
" wrap設定のトグル: wrap と nowrap をトグル
nnoremap ,,w :set wrap!<CR>

set breakindentopt=shift:2 " デフォルトは2にしておく

function! ToggleBreakIndent()
  if &breakindent
    set nobreakindent
    set showbreak=
  else
    " 現在のshift値を取得（設定がなければ0をデフォルトに）
    let current = matchstr(&breakindentopt, 'shift:\zs\d\+')
    let current = empty(current) ? '0' : current

    let value = input("break indent shift value (current: " . current . "): ")

    set breakindent
    set showbreak=↪\ 

    if value =~ '^\d\+$'
      let &breakindentopt = "shift:" . value
    elseif empty(value)
      " 空入力なら現状維持
      let &breakindentopt = "shift:" . current
    else
      echo "\nInvalid value. Keeping current (" . current . ")."
      let &breakindentopt = "shift:" . current
    endif
  endif
endfunction
nnoremap ,,b :call ToggleBreakIndent()<CR>
" }}}
" 色々 {{{
" C-a,C-xで8進数を削除する
set nrformats-=octal
" Kでvimのヘルプを検索するようにする。mac,linuxのデフォルトは「man -s」。詳細は「help K」で。
set keywordprg=:help

" パスワード生成スクリプトの実行
command! -nargs=0 MakePasswd :r!make_passwd.rb -s

augroup MyEtcAuGroup
  autocmd!

  " デフォルトvimrc_exampleのtextwidth設定上書き
  autocmd FileType text setlocal textwidth=0

  " 常に開いているファイルのディレクトリに移動する
  "autocmd BufReadPost *   execute ":lcd " . expand("%:p:h")
  autocmd BufReadPost * if expand("%") != "" && !isdirectory(expand("%:p")) | execute ":lcd " . expand("%:p:h") | endif

  " makeやgrep使用時にマッチしたファイルがあったらQuickFixを開くようにする
  autocmd QuickfixCmdPost make,grep,grepadd,vimgrep cw
augroup END
" }}}
" for Termux {{{
" 判定条件は bin/common/modules_for_shell/platform.sh の is_termux と揃えている
let s:is_termux = exists('$TERMUX_VERSION')
      \ || $PREFIX =~# 'com\.termux'
      \ || isdirectory('/data/data/com.termux')

if s:is_termux
  " eskkの変換処理やstty、tput、echo などの端末に触る処理などで vim が suspend されないようにする
  set shell=sh
endif

" }}}
" }}}
" filetype設定 {{{
let g:plantuml_executable_script="plantuml"

function! MyPhpSettings()
  set tabstop=4
  set shiftwidth=4
  set autoindent
endfunction

function! MyJsSettings()
  set tabstop=2
  set shiftwidth=2
  set autoindent
endfunction
"
augroup MyFiletypeAuGroup
  autocmd!
  autocmd BufNewFile,BufRead *.rb set tabstop=2 shiftwidth=2

  autocmd BufNewFile,BufRead *.slim set filetype=slim
  autocmd BufNewFile,BufRead *.scala set filetype=scala
  autocmd BufNewFile,BufRead *.sbt set filetype=scala
  autocmd BufNewFile,BufRead *.twig set filetype=html
  autocmd BufNewFile,BufRead *.es6 set filetype=javascript
  autocmd BufNewFile,BufRead *.ejs set filetype=ejs
  autocmd BufNewFile,BufRead *.dart set filetype=dart

  autocmd BufRead,BufNewFile,BufReadPre *.coffee set filetype=coffee
  autocmd BufNewFile,BufRead *.swift set filetype=swift

  autocmd BufNewFile,BufRead *.pu set filetype=plantuml
  autocmd BufNewFile,BufRead *.uml set filetype=plantuml
  autocmd BufNewFile,BufRead *.plantuml set filetype=plantuml
  autocmd Filetype plantuml let &l:makeprg=g:plantuml_executable_script . " " .  fnameescape(expand("%"))

  autocmd BufRead,BufNewFile *.md set filetype=markdown
  autocmd BufRead,BufNewFile *.mkd set filetype=markdown

  autocmd BufNewFile,BufRead *.vue set filetype=vue

  autocmd BufNewFile,BufRead *.ts set filetype=typescript
  "autocmd FileType typescript setlocal completeopt-=menu

  autocmd FileType go setlocal noexpandtab ts=4 sw=4

  autocmd BufNewFile,BufRead *.kt setfiletype kotlin
  autocmd BufNewFile,BufRead *.kts setfiletype kotlin

  autocmd BufNewFile,BufRead *.bats setfiletype sh

  autocmd BufNewFile,BufRead *.prisma setfiletype graphql
  autocmd BufNewFile,BufRead *.graphql setfiletype graphql
  autocmd BufNewFile,BufRead *.graphqls setfiletype graphql
  autocmd BufNewFile,BufRead *.gql setfiletype graphql

  autocmd FileType *php* call MyPhpSettings()
  autocmd FileType *javascript* call MyJsSettings()
augroup END
" }}}
" 使用しているvim scriptの設定 {{{
" vim-plugの設定 {{{
" Install vim-plug if not found
if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
    \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
endif

" Run PlugInstall if there are missing plugins
autocmd VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)'))
  \| PlugInstall --sync | source $MYVIMRC
\| endif


function! SetupRtputil(info)
  call system('mkdir -p ~/.vim/autoload')
  call system('cp -a ~/.vim/plugged/vim-rtputil/autoload/* ~/.vim/autoload/.')
endfunction

call plug#begin()

Plug 'thinca/vim-rtputil', { 'commit': 'c477b17e45f6e975ee54102468e9e1f5cd0dffa8', 'do': function('SetupRtputil') }
Plug 'eidera/BlockDiff', { 'commit': 'eadaf191c18b6a05e398ab42ca7183908fa27d05' }
Plug 'mileszs/ack.vim', { 'commit': '36e40f9ec91bdbf6f1adf408522a73a6925c3042' } " ag用
Plug 'junegunn/fzf', { 'tag': 'v0.71.0', 'do': { -> fzf#install() } }
Plug 'itchyny/lightline.vim', { 'commit': '6c283f8df85aa7219fa4096a6ed4ff45d48aa9e1' }
Plug 'mattn/vim-maketable', { 'commit': 'd72e73f333c64110524197ec637897bd1464830f' }
Plug 'simeji/winresizer', { 'commit': '299076f7f79e2e2f7706b2dfacbb3c074ce53257' }
Plug 'junegunn/vim-easy-align', { 'tag': '2.10.0' }
Plug 'thinca/vim-fontzoom', { 'commit': 'b411334b6abaaf07380521d8446a59553fc7f57f' }
Plug 'tpope/vim-surround', {'commit': '3d188ed2113431cf8dac77be61b842acb64433d9' }
Plug 'tpope/vim-fugitive', {'commit': '3b753cf8c6a4dcde6edee8827d464ba9b8c4a6f0' }
Plug 'kana/vim-operator-user', {'tag': '0.1.0' }
Plug 'tyru/operator-camelize.vim', {'commit': '1d029632bc7ba28a8ecf59274d2b958046348611' }
Plug 'deris/vim-rengbang', { 'commit': 'e8c58cade2208b90dca989abfa9bcf1d79c4e931' }
Plug 'Omochice/yank-remote-url.vim', { 'commit': '6b6d604ae7bf974d0733340f4d4338491dacab0d' }
Plug 'aklt/plantuml-syntax', {'commit': '9d4900aa16674bf5bb8296a72b975317d573b547' }
Plug 'supermomonga/projectlocal.vim', { 'commit': '4cc075b8be68f843d78e6a4cbbe4eaa1ecb1a31d' }
Plug 'vim-scripts/MultipleSearch', { 'tag': '1.3' }
Plug 'preservim/nerdtree', { 'commit': '690d061b591525890f1471c6675bcb5bdc8cdff9' }
Plug 'Shougo/vimfiler.vim', {'commit': '69d5bc6070d5b3ff4e73719d970bae50a71d2c67' }
Plug 'Shougo/vimproc.vim', { 'tag': 'ver.10.0', 'do': 'make' }

Plug 'vim-jp/vimdoc-ja', {'commit': 'ee16ecb8f802287302ff0317e52e27c274c16194' }
Plug 'altercation/vim-colors-solarized', {'commit': '528a59f26d12278698bb946f8fb82a63711eec21' }
Plug 'fuenor/qfixhowm', {'commit': '14d0a3414f69b3a06ba3616bdd53ca4dbcfc6106' }
Plug 'mattn/vim-sonictemplate', {'commit': '050450414ca69885df7c26936821d74678ff4904' }

" Unite
Plug 'Shougo/unite.vim', { 'commit': '0ccb3f7988d61a9a86525374be97360bd20db6bc' }
Plug 'Shougo/neomru.vim', { 'commit': 'd9b92f73f7d9158e803d72f2baeb7da9ea30040e' }
Plug 'Shougo/unite-outline', { 'commit': '1c0f9c80b9d76421f697be161819106b91c151f3' }
Plug 'osyo-manga/unite-quickfix', { 'commit': 'f9b8d5f95ff2536abca1e81bd67dc740e5ee24a6' }
Plug 'Shougo/tabpagebuffer.vim', { 'commit': '4d95c3e6fa5ad887498f4cbe486c11e39d4a1fbc' }
Plug 'eidera/unite-projectlocal', { 'commit': '64621dac7a6bc67bc589b2436ea5972101b12238' }
Plug 'eidera/unite-bm', { 'commit': '13ff0716d9708992812a279b0e3b8b2474e5f0e2' }

" Document
Plug 'habamax/vim-asciidoctor', { 'commit': 'd45364d662489e0ffcad0e2bc6f41c859ba58799' }
Plug 'plasticboy/vim-markdown', { 'commit': '1bc9d0cd8e1cc3e901b0a49c2b50a843f1c89397' }

" Language
Plug 'Quramy/tsuquyomi', { 'commit': 'e1afca562d46907bf63270157c88b7ec8f66e46b' }
Plug 'leafgarland/typescript-vim', { 'commit': '4740441db1e070ef8366c888c658000dd032e4cb' }
Plug 'derekwyatt/vim-scala', { 'commit': '7657218f14837395a4e6759f15289bad6febd1b4' }
Plug 'posva/vim-vue', { 'commit': '6ae8fa751fbe4c6605961d2309f8326873fa40a6' }
Plug 'jparise/vim-graphql', { 'tag': 'v1.6' }
Plug 'udalov/kotlin-vim', { 'commit': '53fe045906df8eeb07cb77b078fc93acda6c90b8' }
Plug 'dart-lang/dart-vim-plugin', { 'commit': 'dd74e59c50e29896483a87373743136f2cbd24e7' }
Plug 'nikvdp/ejs-syntax', { 'commit': '0e704c523dacfda547215b5936067869e79103c4' }
Plug 'toyamarinyon/vim-swift', { 'commit': '85025c4af417b5462831935dd7c2d57e4a5559bd' }
Plug 'slim-template/vim-slim', { 'commit': 'a0a57f75f20a03d5fa798484743e98f4af623926' }
Plug 'kchmck/vim-coffee-script', { 'commit': '28421258a8dde5a50deafbfc19cd9873cacfaa79' }

if s:is_termux
  Plug 'vim-skk/eskk.vim', { 'commit': '131a290d5305b9bf06426cfe32065f97e23d471c' }
endif

call plug#end()

" }}}
" ProjectLocalの設定 {{{
let g:projectlocal#projectfile       = get(g:, 'projectlocal#projectfile', '.projectfile')
let g:projectlocal#ignore_targets    = ['\~$', '^\.idea', '/app/cache/', '/submodules/'] " 無視するパスパターン(ファイル一覧を取得後に間引く)
let g:projectlocal#ignore_top_directories = ['/vendor', '/node_modules'] " プロジェクトルート直下にあるディレクトリのうち検索対象としないディレクトリを指定すると高速になる。(ファイル一覧の取得対象から外れる)

" 入力されたファイルタイプのリストを書き出す
function! MakeProjectFileCore(filetypes)
	call writefile(a:filetypes, g:projectlocal#projectfile)
endfunction
" }}}
" fzfの設定 {{{
" ref:
"   https://github.com/junegunn/fzf/blob/master/README-VIM.md
"   https://github.com/junegunn/fzf.vim
set rtp+=~/.fzf

"let g:fzf_layout = { 'up': '35%' }
" }}}
" unite.vimの設定 {{{
" 入力モードで開始する
" let g:unite_enable_start_insert=1

" 大文字小文字を区別しない
let g:unite_enable_ignore_case = 1
let g:unite_enable_smart_case = 1

" grep検索
nnoremap <silent> ,g  :<C-u>Unite grep:. -buffer-name=search-buffer<CR>

" unite grep に ag(The Silver Searcher) を使う
if executable('ag')
  let g:unite_source_grep_command = 'ag'
  let g:unite_source_grep_default_opts = '--nogroup --nocolor --column'
  let g:unite_source_grep_recursive_opt = ''
endif

"call unite#set_profile('action', 'context', {'start_insert' : 1})
" Set "-no-quit" automatically in grep unite source.
call unite#set_profile('source/grep', 'context', {'no_quit' : 1})
call unite#set_profile('source/quickfix', 'context', {'no_quit' : 1})

" qfixhowm 更新日時順で表示するための設定
call unite#custom_source('qfixhowm', 'sorters', ['sorter_qfixhowm_updatetime', 'sorter_reverse'])

" Unite関連基本キーマップ {{{
" バッファ一覧
" nnoremap <silent> ,ab :<C-u>Unite buffer<CR>
nnoremap <silent> ,ab :<C-u>Unite buffer_tab<CR>

"nnoremap <silent> ,ao :<C-u>Unite buffer<CR>

" ファイル一覧
nnoremap <silent> ,af :<C-u>UniteWithBufferDir -buffer-name=files file<CR>
" レジスタ一覧
"nnoremap <silent> ,ar :<C-u>Unite -buffer-name=register register<CR>
"" 最近使用したファイル一覧
"nnoremap <silent> ,am :<C-u>Unite file_mru<CR>
" 最近使用したファイル一覧
"nnoremap <silent> ,am :<C-u>Unite bookmark file_mru<CR>
nnoremap <silent> ,am :<C-u>Unite file_mru<CR>
" bookmarkと最近使用したファイル一覧
nnoremap <silent> ,an :<C-u>Unite bookmark file_mru<CR>
" window一覧
nnoremap <silent> ,aw :<C-u>Unite window<CR>
" 常用セット
"nnoremap <silent> ,au :<C-u>Unite buffer file_mru<CR>
" 全部乗せ
nnoremap <silent> ,aa :<C-u>UniteWithBufferDir -buffer-name=files buffer file_mru bookmark file<CR>

" Resume
nnoremap <silent> ,ar :<C-u>UniteResume<CR>

"nnoremap <silent> ,ag :<C-u>Unite quickfix -auto-preview<CR>

nnoremap <silent> ,ac :<C-u>Unite command<CR>

" unite-outlineの設定
nnoremap <silent> ,ao :<C-U>Unite outline<CR>
" バッファ内の全ての行を表示
nnoremap <silent> ,al :<C-u>Unite lines<CR>
" snippetを表示
""nnoremap <silent> ,as :<C-u>Unite snipmate<CR>
"nnoremap <silent> ,as :<C-u>Unite snippet<CR>

" コマンドランチャーの呼び出し
nnoremap <silent> ,a<Space> :<C-u>Unite menu:alias<CR>

" qfixhowm
nnoremap <silent> ,ah :<C-u>Unite qfixhowm:nocache<CR>
" }}}
" ファイル種別毎のキーマップ定義 {{{
augroup MyUniteAuGroup
  autocmd!

  " ウィンドウを分割して開く
  autocmd FileType unite nnoremap <silent> <buffer> <expr> <C-j> unite#do_action('split')
  autocmd FileType unite inoremap <silent> <buffer> <expr> <C-j> unite#do_action('split')
  " ウィンドウを縦に分割して開く
  autocmd FileType unite nnoremap <silent> <buffer> <expr> <C-l> unite#do_action('vsplit')
  autocmd FileType unite inoremap <silent> <buffer> <expr> <C-l> unite#do_action('vsplit')
  " ESCキーを2回押すと終了する
  autocmd FileType unite nnoremap <silent> <buffer> <ESC><ESC> q
  autocmd FileType unite inoremap <silent> <buffer> <ESC><ESC> <ESC>q
augroup END
" }}}

" UniteBookMarkAddで追加したディレクトリをUnite bookmarkで開くときのアクションのデフォルトをVimfilerにする。
call unite#custom_default_action('source/bookmark/directory' , 'vimfiler')

" migemoで絞り込みをする
if has('migemo')
  " 遅いのでmigemoで絞り込みを削除
  "call unite#filters#matcher_default#use('matcher_migemo')
endif
" 特定のソースに対して、matcherを変更する場合(例えば、migemoではなく通常の検索にする)
"call unite#custom_source('buffer', 'matchers', 'matcher_glob')

" unite-menuの設定(ランチャーのようなもの) {{{
if !exists("g:unite_source_menu_menus")
   let g:unite_source_menu_menus = {}
endif

" alias {{{
let s:commands = {
\   'description' : 'alias',
\ }

" コマンドを登録
if has("mac")
	let s:commands.candidates = {
	\	"awesome"     : "!open ~/OmniPresence/awesome.ooutline",
	\	"chrome"    : "!open -a 'Google Chrome'",
	\	"edge"      : "!open -a 'Microsoft Edge'",
	\	"vivalid"   : "!open -a Vivaldi",
	\	"safari"    : "!open -a safari",
	\	"iterm"     : "!open -a iterm",
	\	"slack"     : "!open -a slack",
	\	"sequel"    : "!open -a 'Sequel Pro'",
	\	"paw"       : "!open -a Paw",
	\	"memo"      : "!open -a notes",
	\	"numbers"   : "!open -a numbers",
	\	"itunes"    : "!open -a itunes",
	\	"firefox"   : "!open -a firefox",
	\	"omnifocus" : "!open -a omnifocus",
	\	"omnioutliner" : "!open -a 'omnioutliner professional'",
	\	"omniplan"  : "!open -a omniplan",
	\	"home"      : "VimFiler ~",
	\ }
endif

" 上記で登録したコマンドを評価する関数
" 最終的にこれで評価した結果が unite に登録される
function s:commands.map(key, value)
   return {
\       'word' : a:key,
\       'kind' : 'command',
\       'action__command' : a:value,
\ }
endfunction

let g:unite_source_menu_menus["alias"] = deepcopy(s:commands)
unlet s:commands
" }}}
" }}}
" 簡単なunite source定義 {{{
" lines {{{
" 参考 : http://d.hatena.ne.jp/thinca/20101105/1288896674
let s:unite_source = {
  \   'name': 'lines',
  \ }

function! s:unite_source.gather_candidates(args, context)
  let path = expand('#:p')
  "let lines = getbufline('#', 1, '$')
  let lines = getbufline('%', 1, '$')
  let format = '%' . strlen(len(lines)) . 'd: %s'
  return map(lines, '{
    \   "word": printf(format, v:key + 1, v:val),
    \   "source": "lines",
    \   "kind": "jump_list",
    \   "action__path": path,
    \   "action__line": v:key + 1,
    \ }')
endfunction

call unite#define_source(s:unite_source)
unlet s:unite_source
" }}}
" }}}
" }}}
" unite projectlocalの設定 {{{
function! ProjectlocalSetting()
	nnoremap <buffer><C-W><C-R>tp :<C-U>Unite projectlocal/root<CR>
	nnoremap <buffer><C-W><C-G> :<C-U>call SearchInProject()<CR>
endfunction

function! ToggleProjectLocal()
  let types = split(&filetype, '\.')
  let on_off_flag = 1 " 0はOFF、1はON
  let newTypes = {}
  for t in types
    if t == 'projectlocal'
      let on_off_flag = 0
      continue
    endif
    if t == 'project'
      continue
    endif
    let newTypes[t] = 1
  endfor
  if 1 == on_off_flag
    let newTypes['project'] = 1
    let newTypes['projectlocal'] = 1
  endif
  let result = join(keys(newTypes), '.')
  let &filetype = result
endfunction
nnoremap <C-W><C-P><C-L> :<C-U>call ToggleProjectLocal()<CR>

function! SearchInProject()
  let path = b:projectlocal_root_dir . '/*'
  let run = 'Unite grep:' . path . ' -buffer-name=search-buffer<CR>'
  exe run
endfunction

augroup MyProjectLocalAuGroup
  autocmd!

	autocmd FileType *projectlocal* call ProjectlocalSetting()
	autocmd FileType *projectlocal* set autoindent
augroup END

function! MakeProjectFileForProjectlocal()
	call MakeProjectFileCore(["projectlocal"])
endfunction
command! -nargs=0 MakeProjectFileForProjectlocal :call MakeProjectFileForProjectlocal()
" }}}
" unite bmの設定 {{{
nnoremap <C-W><C-R>oo :<C-U>Unite bm/list<CR>
" }}}
" nerdtreeの設定 {{{
let g:NERDTreeHijackNetrw = 0
nnoremap <silent> ,,f :NERDTreeToggle<CR>
" }}}
" VimFiler.vimの設定 {{{
nnoremap <silent> ,,F :<C-u>VimFilerBufferDir<CR>
" }}}
" lightline.vimの設定 {{{
"        \ 'colorscheme': 'solarized',
let g:lightline = {
        \ 'mode_map': {'c': 'NORMAL'},
        \ 'active': {
        \   'left': [ [ 'mode', 'paste' ], [ 'fugitive', 'filename' ] ]
        \ },
        \ 'component_function': {
        \   'modified': 'MyModified',
        \   'readonly': 'MyReadonly',
        \   'fugitive': 'MyFugitive',
        \   'filename': 'MyFilename',
        \   'fileformat': 'MyFileformat',
        \   'filetype': 'MyFiletype',
        \   'fileencoding': 'MyFileencoding',
        \   'mode': 'MyMode'
        \ }
        \ }

function! MyModified()
  return &ft =~ 'help\|vimfiler\|gundo' ? '' : &modified ? '+' : &modifiable ? '' : '-'
endfunction

function! MyReadonly()
	"return &ft !~? 'help\|vimfiler\|gundo' && &readonly ? 'x' : ''
	return &ft !~? 'help\|vimfiler\|gundo' && &readonly ? '[RO]' : ''
endfunction

function! MyFilename()
  return ('' != MyReadonly() ? MyReadonly() . ' ' : '') .
        \ (&ft == 'vimfiler' ? vimfiler#get_status_string() :
        \  &ft == 'unite' ? unite#get_status_string() :
        \  &ft == 'vimshell' ? vimshell#get_status_string() :
        \ '' != expand('%:t') ? expand('%:t') : '[No Name]') .
        \ ('' != MyModified() ? ' ' . MyModified() : '')
endfunction

function! MyFugitive()
  try
    if &ft !~? 'vimfiler\|gundo' && exists('*fugitive#head')
      return fugitive#head()
    endif
  catch
  endtry
  return ''
endfunction

function! MyFileformat()
  return winwidth(0) > 70 ? &fileformat : ''
endfunction

function! MyFiletype()
  return winwidth(0) > 70 ? (strlen(&filetype) ? &filetype : 'no ft') : ''
endfunction

function! MyFileencoding()
  return winwidth(0) > 70 ? (strlen(&fenc) ? &fenc : &enc) : ''
endfunction

function! MyMode()
  return winwidth(0) > 60 ? lightline#mode() : ''
endfunction

" lightlineをReloadしたときにcallしておくもの
" https://github.com/itchyny/lightline.vim/issues/241
function! LightlineReload()
  call lightline#init()
  call lightline#colorscheme()
  call lightline#update()
endfunction
command! LightlineReload call LightlineReload()
" }}}
" SubstituteExplorerの設定 {{{
if !exists('g:vscode')
  nnoremap  <silent> <F8> :SubstituteExplorerWrapper<CR>
  nnoremap  <silent> ,,e :SubstituteExplorerWrapper<CR>
endif
" }}}
" Exploreの設定 {{{
let g:explHideFiles='\~$,\.swp$'
" }}}
" vim-fontzoomの設定 {{{
let g:fontzoom_no_default_key_mappings = 1	" デフォルトのmapを無効にする
" }}}
" vim-easy-align の設定 {{{
" ref: https://github.com/junegunn/vim-easy-align
"      https://baqamore.hatenablog.com/entry/2015/06/27/074459
"      https://news.mynavi.jp/techplus/article/techp5175/
" ヴィジュアルモードで選択し，easy-align 呼んで整形．(e.g. vip<Enter>)
"vmap <Enter> <Plug>(EasyAlign)
vmap ga <Plug>(EasyAlign)
"" easy-align を呼んだ上で，移動したりテキストオブジェクトを指定して整形．(e.g. gaip)
"nmap ga <Plug>(EasyAlign)
" }}}
" vim-rengbang の設定 {{{
" ref: https://github.com/deris/vim-rengbang
let g:rengbang_default_start    = 1 " default: 0
" }}}
" MultipleSearchの設定 {{{
let g:MultipleSearchMaxColors = 8 " default: 4  設定できる最大値は8っぽい
" }}}
" WinResizer {{{
" ref: https://github.com/simeji/winresizer
let g:winresizer_gui_enable = 1
let g:winresizer_vert_resize	= 1	" default: 10, The change width of window size when left or right key is pressed
let g:winresizer_horiz_resize	= 1	" default: 3, The change height of window size when down or up key is pressed

let g:winresizer_start_key	   = '<C-W><C-W><C-R>'
let g:winresizer_gui_start_key = '<C-W><C-W><C-G>'
" }}}
" YankRemoteUrl: github url generator {{{
" ref: https://github.com/Omochice/yank-remote-url.vim
let g:yank_remote_url#use_direct_hash = 0
" }}}
" vim-markdownの設定 {{{
function! MarkdownLevel()
  let h = matchstr(getline(v:lnum), '^#\+')
  if empty(h)
    return "="
  else
    return ">" . len(h)
  endif
endfunction

augroup MyMarkdownAuGroup
  autocmd!

  "autocmd BufEnter *.md setlocal foldexpr=MarkdownLevel()
  "autocmd BufEnter *.md setlocal foldmethod=expr
  autocmd BufNewFile,BufRead *.{md,mdwn,mkd,mkdn,mark*} setlocal foldexpr=MarkdownLevel()
  autocmd BufNewFile,BufRead *.{md,mdwn,mkd,mkdn,mark*} setlocal foldmethod=expr
augroup END
"let g:vim_markdown_initial_foldlevel=0
" }}}
" qfixhowm の設定 {{{
let QFixHowm_Key      = '<C-c>' " default: g
"let QFixHowm_Key           = 'g' " default: g
let QFixHowm_QuickMemoFile = 'Qmem-00-0000-00-00-000000.md'
let QFixHowm_FileType      = 'markdown'
let QFixHowm_Title         = '#'

"let howm_dir          = '~/textastic/howm'
let howm_dir          = '~/howm'
"let howm_filename     = 'drafts/%Y/%m/%Y-%m-%d-%H%M%S.md'
let howm_filename     = 'drafts/%Y-%m-%d-%H%M%S.md'
let howm_fileencoding = 'utf-8'
let howm_fileformat   = 'unix'

let QFixHowm_DiaryFile     = 'diary/%Y/%m/%Y-%m-%d-diary.md'
"let QFixHowm_DiaryFile     = 'diary/%Y/%m/%Y-%m-%d-%a-diary.md' ← 曜日を入れたいが %a を入れてしまうと実行時の曜日になってしまうのでファイルの日付と合わず正しく認識されない

let QFixHowm_ListReminderCacheTime = 0 " TODO一覧でキャッシュを利用しない
let g:qfixmemo_use_addtime = 0 " ファイル保存時のタイムスタンプを自動挿入しない

let g:QFixHowm_ReminderDefault_Deadline = 30 " 締切は30日前から表示する
let QFixHowm_ShowScheduleMenu = 30   " メニュー画面で、予定は30日前から表示する
let QFixHowm_ShowSchedule     = 30   " ,y の予定一覧で、予定は30日前から表示する

let g:QFixHowm_SwitchListActionLock = ['{ }', '{o}', '{x}'] " default: ['{ }', '{*}', '{-}']

" 保存時に1行目がタイトル行でなければ `# ` 行を自動挿入する処理だけを止める
" qfixhowm(plugin/env-cnv.vim)の QFixMemoBufWritePre() は未定義のときだけ定義されるので、ここで先に定義する
" 中身は env-cnv.vim と同じで、qfixmemo#AddTitle(1) の呼び出しだけを除いている
function! QFixMemoBufWritePre()
  if g:QFixHowm_Autoformat > 0
    if g:QFixHowm_SaveTime > -1
      " タイムスタンプ付加
      call qfixmemo#AddTime(1)
    endif
    if g:QFixHowm_SaveTime == 2
      " タイムスタンプアップデート
      call qfixmemo#UpdateTime(1)
    endif
    " ファイル末の空行を削除
    call qfixmemo#DeleteNullLines(1)
  endif
  " キーワード作成
  call qfixmemo#AddKeyword()
endfunction

" howm_dir のディレクトリがない環境では qfixmemo を無効化する
" (存在しないと IsQFixMemo() が howm_dir の親ディレクトリ配下の .md を全てメモと誤判定し、保存時にタイトル行が挿入される)
" howm_dir 未設定時の既定値 ~/howm はプラグイン読み込み時(env-cnv.vim)に設定され、.vimrc の時点では参照できないため同値を指定する
if !isdirectory(expand(get(g:, 'howm_dir', '~/howm')))
  let g:disable_qfixmemo = 1
endif

" vim-markdown の折りたたみが閉じた状態だと、qfixhowm がメニュー作成時に実行する
" `:$delete` が折りたたみ全体(--- 行の手前から末尾まで)を削除してしまうため、メニューでは折りたたみを無効化する
augroup HowmMenuNoFold
  autocmd!
  autocmd FileType markdown if bufname('%') =~# '__HOWM_MENU__$' | setlocal nofoldenable | endif
augroup END

" QFixHowm のキーバインドが動作しなくなったときにリカバリーする
function! RecoveryHowmKeybind()
  call qfixmemo#Init()
  nnoremap <buffer> <silent> <CR> :call QFixMemoUserModeCR()<CR>
  call howm_schedule#Init()
endfunction
"nnoremap <C-c>,k :call RecoveryHowmKeybind()<CR>
execute 'nnoremap ' . QFixHowm_Key . ',k :call RecoveryHowmKeybind()<CR>'

" howm_dir 配下のファイルに入ったら自動でリカバリーする
" (~/howm はシンボリックリンクで、Vim はリンク先の実パスでファイルを開くため、
"  qfixmemo の IsQFixMemo() がメモと判定できずキーバインドが設定されない)
" メニュー(__HOWM_MENU__)はメニュー作成中のカレントディレクトリが howm_dir のため howm_dir 配下と判定されるが、
" メニュー独自の <CR>(行の howm://… を開く)を上書きしてしまうので除外する
" 同様に Substitute Explorer(__Substitute_Explorer__)も表示中のディレクトリへ lchdir するため
" howm_dir 配下と判定されることがあり、<CR> が上書きされて E117(QFixMemoUserModeCR 未定義)になるので、
" 通常のファイル以外のバッファ(buftype が空でないもの)も除外する
augroup MyHowmAutoRecovery
  autocmd!
  autocmd BufEnter * if !get(g:, 'disable_qfixmemo', 0)
    \ && &buftype ==# ''
    \ && bufname('%') !=# '__HOWM_MENU__'
    \ && stridx(resolve(expand('%:p')), resolve(expand(g:howm_dir)) . '/') == 0
    \ | call RecoveryHowmKeybind() | endif
augroup END

function! InsertTitleForHowmDiary()
    let title = substitute(expand('%:t:r'), '-diary$', '', '')
    " 現在行の下に挿入
    "call append(line('.'), title)
    " 現在のカーソル位置に挿入
    execute "normal! a" . title
endfunction
command! InsertTitleForHowmDiary call InsertTitleForHowmDiary()

" qfixhowmのメニューで、長いファイル名の先頭を表示上だけ隠す {{{
" qfixhowmメニュー：ファイル名を表示幅で切り詰め、空白で揃える
let s:howm_name_width = 28   " ファイル名部分の表示幅（日本語は1文字2マス）(diaryの場合のパターンに合わせている)

function! s:HowmMenuAlign() abort
  if !search('^\%(howm\|sche\)://', 'nw') | return | endif
  for id in get(w:, 'howm_align_ids', [])
    silent! call matchdelete(id)
  endfor
  let w:howm_align_ids = []
  if empty(prop_type_get('howm_pad', {'bufnr': bufnr()}))
    call prop_type_add('howm_pad', {'bufnr': bufnr()})
  endif
  call prop_remove({'type': 'howm_pad', 'all': 1})
  let pat = '^\(\%(howm\|sche\)://\)\(.\{-}\)\(|\d\+|\)'
  let rows = []
  for lnum in range(1, line('$'))
    let m = matchlist(getline(lnum), pat)
    if empty(m) | continue | endif
    let [scheme, name, num] = [m[1], m[2], m[3]]
    " 表示幅が収まるまで先頭から削る
    let cut = 0
    while strdisplaywidth(strpart(name, cut)) > s:howm_name_width
      let cut += len(matchstr(name, '^.', cut))
    endwhile
    if cut > 0
      call add(w:howm_align_ids, matchaddpos('Conceal',
            \ [[lnum, len(scheme) + 1, cut]], 10, -1, {'conceal': ''}))
    endif
    let shown = strdisplaywidth(scheme . strpart(name, cut) . num)
    call add(rows, [lnum, len(scheme . name . num) + 1, shown])
  endfor
  if empty(rows) | return | endif
  " 一番長い行に合わせて、短い行の後ろに表示だけの空白を足す
  let target = max(map(copy(rows), 'v:val[2]'))
  for [lnum, col, shown] in rows
    if shown < target
      call prop_add(lnum, col, {'type': 'howm_pad', 'text': repeat(' ', target - shown)})
    endif
  endfor
  setlocal conceallevel=2 concealcursor=nc
endfunction

augroup HowmMenuAlign
  autocmd!
  autocmd BufWinEnter,BufEnter * call s:HowmMenuAlign()
augroup END
" }}}
" マークダウンファイルでのTodoハイライト設定 {{{
augroup markdown_todo
  autocmd!
  " `projectlocal.markdown.project` のようなfiletypeへの対応
  autocmd FileType * if &filetype =~ 'markdown' | call s:SetupMarkdownTodoHighlights() | endif
augroup END

function! s:SetupMarkdownTodoHighlights()
  " 一度syntaxを変更して手動で確かめたいときには以下をexで実行してから実施する
  " syntax clear TodoPending TodoDone TodoCancelled

  " 未着手    : { }
  " 対応済    : {*} {o}
  " キャンセル: {-} {x}
  syntax match TodoPending /{\s*}.*$/
  syntax match TodoDone /{[*o]}.*$/
  syntax match TodoCancelled /{[-x]}.*$/

  " ハイライトグループの定義
  highlight TodoPending ctermfg=Black ctermbg=Yellow guifg=#FFD700 cterm=bold gui=bold
  highlight TodoDone ctermfg=LightGreen guifg=#505050 cterm=none gui=italic
  highlight TodoCancelled ctermfg=LightYellow guifg=#505050 cterm=none gui=strikethrough
endfunction
" }}}
" }}}
" sonic template の設定 {{{
let g:sonictemplate_vim_template_dir = expand('~/.vim/settings/sonictemplate/templates')
" }}}
" eskk.vim の設定 {{{
if s:is_termux
  let g:eskk#directory = "~/.eskk"
  let g:eskk#dictionary = { 'path': "~/.eskk-jisyo", 'sorted': 0, 'encoding': 'utf-8', }
  let g:eskk#large_dictionary = { 'path': "~/.eskk/SKK-JISYO.L", 'sorted': 1, 'encoding': 'utf-8', }
endif
" }}}
" }}}
