# #####
# When "tar" is used, make sure to thoroughly test the recipe and
# check whether the flag "--touch" is required.
#
# By default, tar preserves the original mtime of the files, which
# implies that the compressed archive will always have a newer mtime
# than the files contained in it. Therefore, targets that have tar
# files as prerequisite will always be rebuilt.
#
#
# #####
# Avoid sub-shells as much as possible since they are a source of
# unexpected behavior.
#
# Some examples:
#
# cd / && echo $(realpath .)          => does NOT print "/"
# echo $(logname)                     => prints an empty string
# basename a.b; echo $(basename a.b)  => prints "a.b", then "a"
#
# The "problem" with the above basename example (and maybe with
# realpath) may be that make seems to have its own implementation of
# these commands and, in such cases, "hijacks" and interprets "$(...)"
# as syntax sugar for them instead of passing it to the shell, which
# would normally run them in a sub-shell. The documentation for the
# built-in basename can be found at:
# https://www.gnu.org/software/make/manual/html_node/File-Name-Functions.html


# Set these variables so that they have pertinent values even if the
# Makefile is ran using sudo.
HOME  = /home/${USER}
USER != logname

PWD != pwd


EMACS_D := ${HOME}/.emacs.d


PACKAGES := curl git tree wget
PACKAGES += emacs emacs-common-non-dfsg
PACKAGES += fortune-mod
PACKAGES += make make-doc

# build-essential dependencies
# Install these directly instead of installing build-essential to avoid
# having to install dpkg-dev and rust crap (coreutils-from-uutils).
BUILD_ESSENTIAL := libc-dev gcc g++ make libcrypt-dev

# LanguageTool dependency
PACKAGES += default-jre

# asdf-nodejs dependencies
PACKAGES += g++ make python3 python3-pip

# asdf-ruby dependencies
PACKAGES += autoconf libdb-dev libffi-dev
PACKAGES += libgdbm-dev libgdbm6 libgmp-dev libncurses5-dev
PACKAGES += libreadline6-dev libssl-dev libyaml-dev patch rustc
PACKAGES += uuid-dev zlib1g-dev

# Apps & Fonts
PACKAGES += mpv fonts-jetbrains-mono


.PHONY : bash git install languagetool mpv
.PHONY : fortune
.PHONY : emacs emacs-gnome-keyboard
.PHONY : asdf-vm asdf-nodejs asdf-ruby



install : /etc/apt/preferences.d/blacklist
	apt update && apt install -y ${PACKAGES} ${BUILD_ESSENTIAL}

/etc/apt/preferences.d/blacklist : apt-blacklist
	cp --update apt-blacklist $@



git : ${HOME}/.config/git/config

${HOME}/.config/git/config :
	mkdir -p $(@D)
	ln -sf $(realpath ./gitconfig) $@



ssh : | ${HOME}/.ssh              \
        ${HOME}/.ssh/config       \
        ${HOME}/.ssh/config.local

${HOME}/.ssh :
	mkdir -p  $@
	chmod 700 $@

${HOME}/.ssh/config : ./ssh_config | ${HOME}/.ssh
	cp --update $< $@
	chmod 600 $@

${HOME}/.ssh/config.local : | ${HOME}/.ssh
	echo "# This file is included by ~/.ssh/config"        >  $@
	echo "# Use this file for local configurations that"   >> $@
	echo "# should not be put under version control."      >> $@
	chmod 600 $@



mpv : ${HOME}/.config/mpv/mpv.conf

${HOME}/.config/mpv/mpv.conf : mpv.conf
	mkdir -p $(@D)
	ln -sf $(realpath ./mpv.conf) $@



bash : ${HOME}/.bashrc \
       ${HOME}/.bash_aliases \
       fortune

${HOME}/.bashrc : /etc/skel/.bashrc bashrc
	## Assemble ~/.bashrc
# head and the "-" as argument to cat are used in order to filter out
# the Local Variable list pertinent to Emacs in ./bashrc.
	head --lines=-3 ./bashrc | cat /etc/skel/.bashrc - > $@

${HOME}/.bash_aliases : bash_aliases
	cp --update bash_aliases $@



${HOME}/.irbrc : irbrc
	cat $< > $@

${HOME}/.rdbgrc :
	## Don't step into gems when debugging ruby code
	echo "config set skip_path /\/\.asdf\/installs\/ruby\//" > $@



${HOME}/.xprofile : nvidia-xprofile
	## Avoid screen tearing in Xorg
	cat nvidia-xprofile > $@



languagetool : ${HOME}/.local/LanguageTool

${HOME}/.local/LanguageTool : ${HOME}/.local/LanguageTool-6.6.zip
	rm -rf ${HOME}/.local/LanguageTool-6.6/
	unzip -q $< -d $(<D)
	ln -sf ${HOME}/.local/LanguageTool-6.6/ $@

${HOME}/.local/LanguageTool-6.6.zip :
	wget -O $@ "https://languagetool.org/download/LanguageTool-6.6.zip"



asdf-vm : bash asdf-nodejs asdf-ruby ${HOME}/.local/bin/asdf

${HOME}/.local/bin/asdf : ${HOME}/.local/asdf-v0.18.0-linux-amd64.tar.gz
	mkdir -p $(@D)
	tar --extract --gunzip --touch --file=$< --directory=$(@D)

${HOME}/.local/asdf-v0.18.0-linux-amd64.tar.gz :
	wget --quiet --show-progress -O $@ \
	"https://github.com/asdf-vm/asdf/releases/download/v0.18.0/$(@F)"



asdf-nodejs : | ${HOME}/.asdf/plugins/nodejs

${HOME}/.asdf/plugins/nodejs : | ${HOME}/.local/bin/asdf
	$| plugin add nodejs "https://github.com/asdf-vm/asdf-nodejs.git"



asdf-ruby : | ${HOME}/.asdf/plugins/ruby

${HOME}/.asdf/plugins/ruby : | ${HOME}/.local/bin/asdf
	$| plugin add ruby "https://github.com/asdf-vm/asdf-ruby.git"



emacs : ${EMACS_D}/init.el ${EMACS_D}/custom.el \
        ${EMACS_D}/elisp   ${EMACS_D}/templates \
        ${HOME}/.local/share/emacs/bookmarks    \
        ${HOME}/.local/state/emacs/projects     \
        fortune

${EMACS_D} :
	mkdir -p ${EMACS_D}

${EMACS_D}/custom.el :
	touch $@

${EMACS_D}/init.el   \
${EMACS_D}/elisp     \
${EMACS_D}/templates : | ${EMACS_D}
	ln -sf $(realpath ./$(@F)) ${EMACS_D}

${HOME}/.local/share/emacs/bookmarks : bookmarks
	mkdir -p $(@D)
	ln -sf $(realpath ./bookmarks) $@

${HOME}/.local/state/emacs/projects :
	mkdir -p $(@D)
# "{PWD}/" and "(subst ...)" are used here to ensure the resulting
# path ends with exactly one trailing /, which seems to be project.el
# new standard. Having no trailing / still works, but then project.el
# will add a second, redundant entry containing a trailing /.
	printf ";;; -*- lisp-data -*-\n((\"$(subst //,/,${PWD}/)\"))\n" > $@



fortune : | ${HOME}/.config/fortunes \
            ${HOME}/.config/fortunes/quotes.dat \
            ${HOME}/.config/fortunes/bible.dat

${HOME}/.config/fortunes : | fortunes
	ln -sf $(realpath ./fortunes) $@

${HOME}/.config/fortunes/quotes.dat : ./fortunes/quotes \
                                      | ${HOME}/.config/fortunes
	strfile -s $< $@

${HOME}/.config/fortunes/bible.dat : ./fortunes/bible \
                                      | ${HOME}/.config/fortunes
	strfile -s $< $@



vim: | ${HOME}/.vim/vimrc                              \
       ${HOME}/.vim/pack/plugins/start/tokyonight.vim  \
       ${HOME}/.vim/pack/plugins/start/vim-sensible

${HOME}/.vim/vimrc : | ./vimrc
	mkdir -p $(@D)
	ln -sf $(realpath $(firstword $|)) $@

${HOME}/.vim/pack/plugins/start/tokyonight.vim :
	mkdir -p $(@D)
	git clone --depth 1 "https://github.com/DanBradbury/tokyonight.vim.git" $@

${HOME}/.vim/pack/plugins/start/vim-sensible :
	mkdir -p $(@D)
	git clone --depth 1 "https://github.com/tpope/vim-sensible" $@



emacs-gnome-keyboard :
# You can use dconf-editor to browse, test some settings and do some
# simple searches, but gsettings is better for searching since it
# dumps KEYS AND VALUES; it also lists hidden stuff, such as the emoji
# hotkey thing:
# $ gsettings list-recursively | grep -i ...

	## Remap CapsLock -> Ctrl, AltGr -> Alt
	gsettings set org.gnome.desktop.input-sources xkb-options \
	              "['ctrl:nocaps', 'lv3:ralt_alt']"

	## Allow Emacs to use M-SPC and C-M-SPC
	gsettings set org.gnome.desktop.wm.keybindings activate-window-menu \
	              "@as []"

	## Allow Emacs to use C-M-d
	gsettings set org.gnome.desktop.wm.keybindings show-desktop \
	              "['<Super>d']"

	## Allow Emacs to use C-M-t
	gsettings set org.gnome.settings-daemon.plugins.media-keys terminal \
	              "@as []"

	## Allow Emacs to use <Super> + <Arrows>
	gsettings set org.gnome.shell.extensions.tiling-assistant \
	              restore-window  "@as []"
	gsettings set org.gnome.shell.extensions.tiling-assistant \
	              tile-left-half  "@as []"
	gsettings set org.gnome.shell.extensions.tiling-assistant \
	              tile-maximize   "@as []"
	gsettings set org.gnome.shell.extensions.tiling-assistant \
	              tile-right-half "@as []"
	gsettings set org.gnome.mutter.keybindings \
	              toggle-tiled-left  "@as []"
	gsettings set org.gnome.mutter.keybindings \
	              toggle-tiled-right "@as []"

	## Allow Emacs to use <Shift> + <Super> + <Arrows>
	gsettings set org.gnome.desktop.wm.keybindings \
	              move-to-monitor-down  "@as []"
	gsettings set org.gnome.desktop.wm.keybindings \
	              move-to-monitor-left  "@as []"
	gsettings set org.gnome.desktop.wm.keybindings \
	              move-to-monitor-right "@as []"
	gsettings set org.gnome.desktop.wm.keybindings \
	              move-to-monitor-up    "@as []"

	## Allow Emacs to use C-. and C-;
# NOTE: Don't ever use dconf to refactor this code because it doesn't
#       work with the key in question; this specific key can only be
#       set using gsettings.
	gsettings set org.freedesktop.ibus.panel.emoji hotkey "@as []"
