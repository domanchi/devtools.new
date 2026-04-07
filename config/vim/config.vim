" add colors in vim
syntax on
set colorcolumn=80
highlight Folded ctermbg=Black

" silent is necessary to swallow the error if the colorscheme has not yet
" been installed yet.
silent! colorscheme gruvbox
set background=dark

" fallback color, if gruvbox doesn't work.
"colorscheme monokai

" split windows that actually make sense
set splitbelow
set splitright

" display line numbers in vim
set number

" show column / row number
set ruler

" Folding configs
set foldmethod=syntax   " because indent acts weird with empty lines
set nofoldenable        " so files won't open closed

" Better searching
set incsearch
set hlsearch

" As of Vim8, we need to set this value for "normal" backspace operations.
set backspace=indent,eol,start

" Set indentations.
set tabstop=4 softtabstop=0 expandtab shiftwidth=4 smarttab
autocmd FileType html setlocal shiftwidth=2 tabstop=2

" Set to system clipboard
set clipboard=unnamedplus
