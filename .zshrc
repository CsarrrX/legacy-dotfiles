# Cargo to PATH 
export PATH="$HOME/.cargo/bin:$PATH"

# Nvim PATH
export PATH="$PATH:/opt/nvim-linux-x86_64/bin"

# Configuración de Miniconda
export PATH="$HOME/miniconda3/bin:$PATH"

# Local PATH
export PATH="$HOME/.local/bin:$PATH"

if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    . "$HOME/miniconda3/etc/profile.d/conda.sh"
fi

# Inkscape
alias ink1='python3 ~/inkscape-shortcut-manager/main.py'
alias ink2='inkscape-figures watch --no-daemon'

# Inicio de starship
eval "$(starship init zsh)"

# To-do
alias te='nvim ~/.todo.tex'
alias td='~/legacy-dotfiles/scripts/to-do'

# Git 
alias git_all='git add . && git commit -m "changes" && git push'

# Editor
export EDITOR="nvim"
export VISUAL="nvim"

fastfetch
to-do
# --- Preguntar si abrir calendario al iniciar terminal ---
if [[ -o interactive ]]; then
    printf "\033[38;2;122;162;247m󰃭\033[0m \033[38;2;192;202;245m¿Entrar al calendario?\033[0m \033[38;2;86;95;137m[\033[38;2;158;206;106ms\033[38;2;86;95;137m/\033[38;2;247;118;142mN\033[38;2;86;95;137m]:\033[0m "
    read -rk 1 _open_cal
    [[ "$_open_cal" != $'\n' ]] && echo ""
    if [[ "$_open_cal" == [sSyY] ]]; then
        cal-to-do
    fi
    unset _open_cal
fi

