syntax on 
colorscheme tokyonight-storm
set encoding=utf-8
set fileencoding=utf-8

augroup filetypedetect
	au BufRead,BufNewFile /home/*/.ssh/config.local setfiletype sshconfig
augroup END

