
setopt PROMPT_SUBST
typeset -F SECONDS
autoload -Uz add-zsh-hook

# ── prevent python venv / conda from mutating PROMPT ────
export VIRTUAL_ENV_DISABLE_PROMPT=1
export CONDA_CHANGEPS1=false

# ── colors (dynamic terminal theme colors) ──────────────
_clr_bracket="%F{white}"
_clr_user="%F{blue}"
_clr_path="%F{green}"
_clr_sym="%F{white}"
_clr_branch="%F{yellow}"
_clr_staged="%F{green}"
_clr_unstaged="%F{red}"
_clr_untracked="%F{cyan}"
_clr_stash="%F{magenta}"
_clr_ahead="%F{white}"
_clr_venv="%F{cyan}"
_clr_ctx="%F{blue}"
_clr_err="%F{red}"
_clr_jobs="%F{yellow}"
_clr_time="%F{white}"
_clr_prompt_ok="%F{white}"
_clr_prompt_err="%F{red}"
_clr_vi_cmd="%F{yellow}"
_clr_reset="%f"

# ── reusable prompt segment ([user@host path]) ──────────
_prompt_base="${_clr_bracket}[${_clr_user}%n@%m ${_clr_path}%~${_clr_bracket}]${_clr_reset}"

# ── internal state ──────────────────────────────────────
_prompt_timer=$SECONDS
_prompt_cmd_executed=0
_prompt_first_run=1
_prompt_last_exit=0
_prompt_pfx=""
_prompt_top_line=""
_prompt_vi_mode="ins"
_prompt_is_blank_enter=0

# ── cached layout segments (for async redraws) ──────────
_prompt_git_color=""
_prompt_git_plain=""
_prompt_env_color=""
_prompt_env_plain=""
_prompt_env_extra_cols=0
_prompt_right_str=""
_prompt_right_plain=""

# ── async git worker state ──────────────────────────────
_prompt_git_fd=""
_prompt_git_pid=0
_prompt_git_req_id=0
_prompt_git_tmp="${TMPDIR:-/tmp}/zsh_prompt_git_$$"

# ── helper: format elapsed duration ─────────────────────
function _prompt_format_duration() {
    local total=$1
    if (( total < 1.0 )); then
        printf "%.0fms" $(( total * 1000 ))
    elif (( total < 60.0 )); then
        printf "%.2fs" $total
    else
        local secs=${total%.*}
        local hours=$(( secs / 3600 ))
        local mins=$(( (secs % 3600) / 60 ))
        local rem_secs=$(( secs % 60 ))
        if (( hours > 0 )); then
            printf "%dh %02dm %02ds" $hours $mins $rem_secs
        else
            printf "%dm %02ds" $mins $rem_secs
        fi
    fi
}

# ── helper: assemble top line & full PROMPT ─────────────
function _prompt_build_layout() {
    local -a left_parts_color=()
    local -a left_parts_plain=()

    if [[ -n "$_prompt_git_plain" ]]; then
        left_parts_color+=("$_prompt_git_color")
        left_parts_plain+=("$_prompt_git_plain")
    fi
    if [[ -n "$_prompt_env_plain" ]]; then
        left_parts_color+=("$_prompt_env_color")
        left_parts_plain+=("$_prompt_env_plain")
    fi

    local left_str="${(j:  :)left_parts_color}"
    local left_plain="${(j:  :)left_parts_plain}"

    local lead_nl=""
    (( ! _prompt_is_blank_enter )) && lead_nl=$'\n'

    if [[ -n "$left_plain" || -n "$_prompt_right_plain" ]]; then
        local left_len=$(( ${#left_plain} + _prompt_env_extra_cols ))
        local right_len=${#_prompt_right_plain}
        local cols=${COLUMNS:-80}
        local pad=$(( cols - left_len - right_len - 1 ))
        (( pad < 1 )) && pad=1
        local padding=${(l:$pad:: :)}
        _prompt_top_line="${lead_nl}${left_str}${padding}${_prompt_right_str}"$'\n'
    else
        _prompt_top_line="${lead_nl}"
    fi

    local sym_color sym_char
    if [[ "$_prompt_vi_mode" == "cmd" ]]; then
        sym_color="${_clr_vi_cmd}"
        sym_char="❮"
    else
        [[ $_prompt_last_exit -eq 0 ]] && sym_color="${_clr_prompt_ok}" || sym_color="${_clr_prompt_err}"
        sym_char="\$"
    fi

    PROMPT="${_prompt_top_line}${_prompt_pfx}${_prompt_base} ${sym_color}${sym_char} ${_clr_reset}"
}

# ── async git worker & ZLE callback ─────────────────────
function _prompt_git_worker() {
    local dir="$1" req_id="$2" out_file="$3"
    local git_out
    git_out=$(git -C "$dir" status --porcelain=v2 --branch --show-stash 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        printf "%s\n\n\n" "$req_id" >| "$out_file"
        return
    fi

    local branch="" head_oid="" ahead=0 behind=0 stash_count=0
    local staged_count=0 unstaged_count=0 untracked_count=0
    local line xy

    while IFS= read -r line; do
        case "$line" in
            "# branch.head "*) branch="${line#\# branch.head }" ;;
            "# branch.oid "*)  head_oid="${line#\# branch.oid }" ;;
            "# branch.ab "*)
                local ab="${line#\# branch.ab }"
                ahead="${${ab%% *}#+}"
                behind="${${ab##* }#-}"
                ;;
            "# stash "*)       stash_count="${line#\# stash }" ;;
            "1 "*|"2 "*)
                xy="${${=line}[2]}"
                [[ "${xy:0:1}" != "." ]] && (( staged_count++ ))
                [[ "${xy:1:1}" != "." ]] && (( unstaged_count++ ))
                ;;
            "u "*)             (( unstaged_count++ )) ;;
            "? "*)             (( untracked_count++ )) ;;
        esac
    done <<< "$git_out"

    if [[ "$branch" == "(detached)" && -n "$head_oid" ]]; then
        branch="${head_oid:0:7}"
    elif [[ "$branch" == "(initial)" ]]; then
        branch="initial"
    fi

    local g_color="" g_plain=""
    if [[ -n "$branch" ]]; then
        local gs_color="" gs_plain=""
        local -a status_parts_color=() status_parts_plain=()

        (( staged_count > 0 ))    && { status_parts_color+=("${_clr_staged}+${staged_count}${_clr_reset}");       status_parts_plain+=("+${staged_count}"); }
        (( unstaged_count > 0 ))  && { status_parts_color+=("${_clr_unstaged}!${unstaged_count}${_clr_reset}");   status_parts_plain+=("!${unstaged_count}"); }
        (( untracked_count > 0 )) && { status_parts_color+=("${_clr_untracked}?${untracked_count}${_clr_reset}"); status_parts_plain+=("?${untracked_count}"); }
        (( stash_count > 0 ))     && { status_parts_color+=("${_clr_stash}*${stash_count}${_clr_reset}");         status_parts_plain+=("*${stash_count}"); }

        if (( ${#status_parts_plain} > 0 )); then
            gs_color+=" [${(j: :)status_parts_color}]"
            gs_plain+=" [${(j: :)status_parts_plain}]"
        fi

        (( ahead > 0 ))  && { gs_color+=" ${_clr_ahead}↑${ahead}${_clr_reset}";  gs_plain+=" ↑${ahead}"; }
        (( behind > 0 )) && { gs_color+=" ${_clr_ahead}↓${behind}${_clr_reset}"; gs_plain+=" ↓${behind}"; }

        g_plain="on ${branch}${gs_plain}"
        g_color="on ${_clr_branch}${branch}${_clr_reset}${gs_color}"
    fi

    printf "%s\n%s\n%s\n" "$req_id" "$g_color" "$g_plain" >| "$out_file"
}

function _prompt_git_callback() {
    local fd=$1
    zle -F "$fd"
    exec {fd}<&-
    _prompt_git_fd=""

    if [[ -r "$_prompt_git_tmp" ]]; then
        local res_id res_color res_plain
        {
            IFS= read -r res_id
            IFS= read -r res_color
            IFS= read -r res_plain
        } < "$_prompt_git_tmp"
        rm -f "$_prompt_git_tmp"

        if [[ "$res_id" == "$_prompt_git_req_id" ]]; then
            _prompt_git_color="$res_color"
            _prompt_git_plain="$res_plain"
            _prompt_build_layout
            zle && zle .reset-prompt
        fi
    fi
}

function _prompt_git_async_start() {
    if [[ -n "$_prompt_git_fd" ]]; then
        zle -F "$_prompt_git_fd" 2>/dev/null
        exec {_prompt_git_fd}<&- 2>/dev/null
        _prompt_git_fd=""
    fi
    if (( _prompt_git_pid > 0 )); then
        kill -9 $_prompt_git_pid 2>/dev/null
        _prompt_git_pid=0
    fi

    local check_dir="$PWD" in_git=0
    while [[ "$check_dir" != "/" ]]; do
        if [[ -e "$check_dir/.git" ]]; then
            in_git=1
            break
        fi
        check_dir="${check_dir:h}"
    done

    if (( ! in_git )); then
        _prompt_git_color=""
        _prompt_git_plain=""
        return
    fi

    if [[ -z "$_prompt_git_plain" ]]; then
        _prompt_git_color="${_clr_branch}on …${_clr_reset}"
        _prompt_git_plain="on …"
    fi

    (( _prompt_git_req_id++ ))
    local req_id=$_prompt_git_req_id

    exec {_prompt_git_fd}< <(_prompt_git_worker "$PWD" "$req_id" "$_prompt_git_tmp")
    _prompt_git_pid=$!
    zle -F "$_prompt_git_fd" _prompt_git_callback
}

# ── preexec: capture command and start timer ────────────
function _prompt_preexec() {
    _prompt_timer=$SECONDS
    _prompt_cmd_executed=1
}

# ── main prompt logic ───────────────────────────────────
function _prompt_precmd() {
    _prompt_last_exit=$?
    _prompt_vi_mode="ins"

    if [[ -n $_prompt_in_precmd ]]; then
        return
    fi
    _prompt_in_precmd=1

    local elapsed=0
    _prompt_is_blank_enter=0
    if (( _prompt_first_run )); then
        _prompt_first_run=0
        _prompt_empty_count=0
    elif (( _prompt_cmd_executed )); then
        elapsed=$(( SECONDS - _prompt_timer ))
        _prompt_cmd_executed=0
        _prompt_empty_count=0
    else
        _prompt_is_blank_enter=1
        (( _prompt_empty_count++ ))
        if (( _prompt_last_exit == 0 && _prompt_empty_count < 5 )); then
            _prompt_git_color=""
            _prompt_git_plain=""
            _prompt_env_color=""
            _prompt_env_plain=""
            _prompt_right_str=""
            _prompt_right_plain=""
            _prompt_pfx=""
            _prompt_build_layout
            _prompt_in_precmd=""
            return
        fi
    fi
    _prompt_timer=$SECONDS

    # ── 1. kick off non-blocking git check ──────────────
    _prompt_git_async_start

    # ── 2. python venv / conda + docker / k8s context ───
    local -a env_parts_color=()
    local -a env_parts_plain=()
    _prompt_env_extra_cols=0

    local py_env=""
    if [[ -n "$VIRTUAL_ENV" ]]; then
        local venv_project="${VIRTUAL_ENV:h}"
        if [[ "$PWD" == "$venv_project" || "$PWD" == "$venv_project/"* ]]; then
            py_env="${VIRTUAL_ENV:t}"
            [[ "$py_env" == ".venv" || "$py_env" == "venv" ]] && py_env="${venv_project:t}"
        fi
    elif [[ -n "$CONDA_DEFAULT_ENV" && "$CONDA_DEFAULT_ENV" != "base" ]]; then
        py_env="$CONDA_DEFAULT_ENV"
    fi
    if [[ -n "$py_env" ]]; then
        env_parts_color+=("${_clr_venv}(${py_env})${_clr_reset}")
        env_parts_plain+=("(${py_env})")
    fi

    if [[ -n "$DOCKER_CONTEXT" && "$DOCKER_CONTEXT" != "default" ]]; then
        env_parts_color+=("${_clr_ctx}🐳 ${DOCKER_CONTEXT}${_clr_reset}")
        env_parts_plain+=("🐳 ${DOCKER_CONTEXT}")
        (( _prompt_env_extra_cols++ ))
    fi

    local kube_cfg="${KUBECONFIG%%:*}"
    [[ -z "$kube_cfg" ]] && kube_cfg="$HOME/.kube/config"
    if [[ -r "$kube_cfg" ]]; then
        local kline kctx=""
        while IFS= read -r kline; do
            if [[ "$kline" == "current-context:"* ]]; then
                kctx="${kline#current-context:}"
                kctx="${${kctx##[[:space:]]#}%%[[:space:]]#}"
                kctx="${kctx//\"/}"
                break
            fi
        done < "$kube_cfg"
        if [[ -n "$kctx" ]]; then
            env_parts_color+=("${_clr_ctx}⎈ ${kctx}${_clr_reset}")
            env_parts_plain+=("⎈ ${kctx}")
        fi
    fi

    _prompt_env_color="${(j:  :)env_parts_color}"
    _prompt_env_plain="${(j:  :)env_parts_plain}"

    # ── 3. right side: exit code + elapsed time ─────────
    _prompt_right_str=""
    _prompt_right_plain=""
    if [[ $_prompt_last_exit -ne 0 ]]; then
        _prompt_right_str+="${_clr_err}✗${_prompt_last_exit}${_clr_reset}  "
        _prompt_right_plain+="✗${_prompt_last_exit}  "
    fi
    if (( elapsed >= 0.05 )); then
        local formatted_time=$(_prompt_format_duration $elapsed)
        _prompt_right_str+="${_clr_time}took ${formatted_time}${_clr_reset}"
        _prompt_right_plain+="took ${formatted_time}"
    fi

    # ── 4. job count indicator ──────────────────────────
    local jc=${(%):-%j}
    _prompt_pfx=""
    if (( jc > 0 )); then
        _prompt_pfx="${_clr_jobs}⚙${jc}${_clr_reset} "
    fi

    _prompt_build_layout
    unset _prompt_in_precmd
}

# ── auto activate/deactivate local .venv on cd ──────────
function _prompt_auto_venv() {
    if [[ -n "$VIRTUAL_ENV" ]]; then
        local venv_project="${VIRTUAL_ENV:h}"
        if [[ "$PWD" != "$venv_project" && "$PWD" != "$venv_project/"* ]]; then
            typeset -f deactivate >/dev/null && deactivate
        fi
    fi
    if [[ -z "$VIRTUAL_ENV" && -f "$PWD/.venv/bin/activate" ]]; then
        source "$PWD/.venv/bin/activate"
    fi
}

# ── ZLE widgets: Vi-mode switching & transient prompt ───
function _prompt_zle_keymap_select() {
    case $KEYMAP in
        vicmd)      _prompt_vi_mode="cmd"; print -n '\e[2 q' ;;
        viins|main) _prompt_vi_mode="ins"; print -n '\e[6 q' ;;
    esac
    _prompt_build_layout
    zle .reset-prompt
}

function _prompt_zle_line_init() {
    _prompt_vi_mode="ins"
    print -n '\e[6 q'
}

function _prompt_zle_line_finish() {
    [[ $CONTEXT == start ]] || return
    print -n '\e[2 q'
    PROMPT="${_prompt_base} ${_clr_sym}\$ ${_clr_reset}"
    zle .reset-prompt
}

function _prompt_zshexit() {
    rm -f "$_prompt_git_tmp"
    (( _prompt_git_pid > 0 )) && kill -9 $_prompt_git_pid 2>/dev/null
}

zle -N zle-keymap-select _prompt_zle_keymap_select
zle -N zle-line-init     _prompt_zle_line_init
zle -N zle-line-finish   _prompt_zle_line_finish

add-zsh-hook -d precmd  _prompt_precmd    2>/dev/null
add-zsh-hook -d preexec _prompt_preexec   2>/dev/null
add-zsh-hook -d chpwd   _prompt_auto_venv 2>/dev/null
add-zsh-hook -d zshexit _prompt_zshexit   2>/dev/null
add-zsh-hook precmd  _prompt_precmd
add-zsh-hook preexec _prompt_preexec

if (( EUID != 0 )); then
    add-zsh-hook chpwd _prompt_auto_venv
    _prompt_auto_venv
fi

add-zsh-hook zshexit _prompt_zshexit

TRAPWINCH() {
    _prompt_build_layout
    zle && zle reset-prompt
}
