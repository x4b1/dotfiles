# Keyboard bindings
# --------------------------------------
bindkey -v # Vim mode!
bindkey '^?' backward-delete-char # let Backspace pass the insert-mode start
bindkey ' ' magic-space

# https://github.com/pda/dotzsh/blob/b9be1262ceff553ed0c9d254c29a5a950cace85b/keyboard.zsh#L4-L10
# --------------------------------------
KEYTIMEOUT=1
