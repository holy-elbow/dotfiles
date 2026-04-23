" =========================================================
" PLUGINS
" =========================================================
call plug#begin()

" core
Plug 'dense-analysis/ale' " LSP/Linting
Plug 'nordtheme/vim' " nord colorscheme

" navigation
Plug 'junegunn/fzf' " fzf wrapper
Plug 'junegunn/fzf.vim' " fzf default commands
Plug 'romainl/vim-cool' " stop search highlighting upon moving/entering insert mode
" git
Plug 'tpope/vim-fugitive' " vim git wrapper
Plug 'airblade/vim-gitgutter' " vim diff in signcolumn

" editing
Plug 'tpope/vim-commentary' " quick commenting binds
Plug 'tpope/vim-surround' " change/delete surrounding characters

Plug 'tpope/vim-unimpaired' " bunch of useful mappings

" testing
Plug 'vim-test/vim-test' " run language test suites on code

" frontend
Plug 'mattn/emmet-vim' " makes html tags bearable to use

" snippets
Plug 'SirVer/ultisnips' " snippet engine
Plug 'honza/vim-snippets' " bunch of snippets for a bunch of filetypes, better to write own but Im lazy

" latex
Plug 'lervag/vimtex', { 'for': 'tex' } " Full LaTeX support inside vim

" general
Plug 'vim-airline/vim-airline' " nice status bar
Plug 'vim-airline/vim-airline-themes' " themes for said bar
Plug 'sheerun/vim-polyglot' " tons of syntax highlighting for tons of languagues. Also minor formatting rules (not configured)

call plug#end()
" =========================================================
" BASIC SETTINGS
" =========================================================
set nocompatible " disables vi compatible mode (THIS IS GOOD)
set number " shows line numbers next to signcolumn
set relativenumber " shows line numbers as how far away each line is from current line
set ruler " shows cursor position in bottom right corner
set history=1000 " saves last X commands entered

set tabstop=4 " Easier to watch an explaination video for these four
set shiftwidth=4
set softtabstop=4 " http://vimcasts.org/episodes/tabs-and-spaces/
set expandtab

set autoindent " Self Explanatory
set smartindent " makes auto indent code syntax sensitive
set wrap " Enable word wrapping rather than infinite horizontal scroll
set linebreak " Prevent words from being split with word wrapping
set textwidth=0 " disables wrapping when hitting column count and only at display margins. Can be tweaked to liking (e.g. for filetypes)

set ignorecase " ignore case when searching
set smartcase " except if given capital letters
set incsearch " incremental searching (as you type) rather than typing than pressing enter to search
set hlsearch " Highlights search results

set hidden " Allows for switching vim buffers when work is unsaved (THIS IS INSANELY HELPFUL)
set autoread " Re-read files if modified outside of vim

" Disables arrow keys so you have to learn vim movement :)
noremap <Up> <NOP>
noremap <Down> <NOP>
noremap <Left> <NOP>
noremap <Right> <NOP>

au FocusGained,BufEnter * silent! checktime "checks for external modifications when swapping buffers

set backspace=eol,start,indent " Backspace over indents, line breaks, past where insert mode started (the default of only going to where insert was first called feels weird)
set whichwrap+=h,l " allows h and l to wrap to prev/next line

set encoding=utf8
syntax enable " enables syntax highlighting
filetype plugin indent on " enables auto detection of filetypes to load plugin/indent settings based on file type

let mapleader = "," " maps a leader key in normal/visual mode for advanced keybinds


" =========================================================
" UI / PERFORMANCE
" =========================================================
set lazyredraw " Only update screen when macros/commands finish executing rather than during
set updatetime=300 " How long vim waits before updating display after changes are made
set signcolumn=yes " Shows useful info next to line numbers, like git diff, marks, errors from linters
set cmdheight=1 " Total lines used for command-line. Tweak to liking
colorscheme nord " set colorscheme

" =========================================================
" BASIC KEYMAPS
" =========================================================
" move lines
nnoremap <M-j> mz:m+<CR>`z
nnoremap <M-k> mz:m-2<CR>`z
vnoremap <M-j> :m'>+<CR>`<my`>mzgv`yo`z
vnoremap <M-k> :m'<-2<CR>`>my`<mzgv`yo`z

" =========================================================
" COMPILE / RUN (MULTI-LANGUAGE)
" =========================================================
" Function I stole to compile and run programs from various languages. Infinitely Extendable.
function! CompileRun()
    write
    if &filetype == 'c'
        exec '!gcc % -o %< && ./%<'
    elseif &filetype == 'cpp'
        exec '!g++ % -o %< && ./%<'
    elseif &filetype == 'python'
        exec '!python3 %'
    elseif &filetype == 'java'
        exec '!javac % && java %<'
    elseif &filetype == 'javascript'
        exec '!node %'
    elseif &filetype == 'bash'
        exec '!bash %'
    elseif &filetype == 'rust'
        exec '!cargo run'
    endif
endfunction

nnoremap <F5> :call CompileRun()<CR>


" =========================================================
" FZF (CORE NAVIGATION SYSTEM)
" =========================================================
" Better to just read the fzf and fzf.vim wiki
set grepprg=rg\ --vimgrep\ --smart-case\ --hidden\ --glob\ '!.git/*'

let g:fzf_layout = { 'down': '40%' }
let g:fzf_buffers_jump = 1

let $FZF_DEFAULT_COMMAND = 'rg --files --hidden --glob "!.git/*" --glob "!node_modules/*"'

nnoremap <leader>f :Files<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <leader>h :History<CR>

nnoremap <leader>rg :Rg<CR>

nnoremap <leader>gs :GFiles?<CR>
nnoremap <leader>gc :Commits<CR>

let g:fzf_preview_window = ['right:50%', 'ctrl-/']

let g:fzf_action = {
\ 'ctrl-t': 'tab split',
\ 'ctrl-x': 'split',
\ 'ctrl-v': 'vsplit'
\ }

" =========================================================
" ALE (LSP + LINT ENGINE)
" =========================================================
" Better to read ALE wiki
let g:ale_disable_lsp = 0
let g:ale_completion_enabled = 1

let g:ale_fix_on_save = 1
let g:ale_lint_on_insert_leave = 1
let g:ale_lint_on_text_changed = 'never'

let g:ale_sign_error = '✘'
let g:ale_sign_warning = '▲'

" LSP-FIRST LINTERS
let g:ale_linters = {
\   'javascript': ['eslint', 'tsserver'],
\   'typescript': ['tsserver', 'eslint'],
\   'sh': ['shellcheck'],
\   'yaml': ['yamllint'],
\   'latex': ['texlab']
\}

" FORMATTERS
let g:ale_fixers = {
\   'javascript': ['eslint', 'prettier'],
\   'typescript': ['eslint', 'prettier'],
\   'sh': ['shfmt'],
\   'yaml': ['prettier'],
\   '*': ['remove_trailing_lines', 'trim_whitespace']
\}

" =========================================================
" VIM-TEST (UNIFIED TESTING)
" =========================================================
let test#strategy = "terminal"

nnoremap <leader>t :TestNearest<CR>
nnoremap <leader>T :TestFile<CR>
nnoremap <leader>a :TestSuite<CR>
nnoremap <leader>l :TestLast<CR>

" =========================================================
" VIM-COMMENTARY (ONLY COMMENT TOOL)
" =========================================================
" toggles comment status of line/selected text in visual mode
nnoremap <leader>/ gcc
vnoremap <leader>/ gc

" =========================================================
" EMMET (FRONTEND ONLY)
" =========================================================
let g:user_emmet_install_global = 0 " disables global install
autocmd FileType html,css,javascriptreact,typescriptreact EmmetInstall " installs emmet for these filetypes
let g:user_emmet_leader_key = ','

" =========================================================
" ULTI SNIPS
" =========================================================
" Read the UltiSnips Wiki
let g:UltiSnipsExpandTrigger = "<tab>"
let g:UltiSnipsJumpForwardTrigger = "<c-j>"
let g:UltiSnipsJumpBackwardTrigger = "<c-k>"
let g:UltiSnipsEditSplit = "vertical"
let g:UltiSnipsSnippetDirectories=["UltiSnips"]

" =========================================================
" VimTeX
" =========================================================
let g:vimtex_view_method = 'zathura' " Sets pdf viewer to open compiled LaTeX pdf in
let g:vimtex_compiler_method = 'latexmk' " Sets preferred LaTeX compiler

" =========================================================
" Vim-Airline
" =========================================================
" Read the wiki/help page
let g:airline#extensions#tabline#enabled = 1
let g:airline_theme='nord'

" =========================================================
" YAML
" =========================================================
autocmd FileType yaml setlocal ts=2 sts=2 sw=2 expandtab " sets YAML syntax stuff, probably not needed anymore but I keep just in case
