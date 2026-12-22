#!/bin/sh
# Install or update fleet for every harness on this machine:
#     curl -fsSL https://fleet.daer.dev/install.sh | sh
#     curl -fsSL https://fleet.daer.dev/install.sh | sh -s -- --claude --codex
# FLEET_VERSION pins a release, FLEET_HOME moves the install, FLEET_BASE points
# at another download host, FLEET_LANG=es speaks Spanish. Never needs sudo.
set -eu

base=${FLEET_BASE:-https://github.com/DanielEsc0911/fleet/releases}
fleet_home=${FLEET_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/fleet}
claude_link=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/fleet
agents_link=$HOME/.agents/skills/fleet
config=${XDG_CONFIG_HOME:-$HOME/.config}

# Harnesses that read ~/.agents/skills, so one link serves them all.
# flag|name|how to call the skill|command|config folder|agent files
# The folder is empty where other tools create it too (VS Code makes ~/.copilot).
shared_harnesses() {
    cat <<LIST
codex|Codex|\$fleet|codex|$HOME/.codex|$HOME/.codex/agents
opencode|OpenCode|/fleet|opencode|$config/opencode|$config/opencode/agents
antigravity|Antigravity|/fleet|agy|$HOME/.gemini/config|$HOME/.gemini/config/agents
kimi|Kimi Code|/skill:fleet|kimi|${KIMI_CODE_HOME:-$HOME/.kimi-code}|${KIMI_CODE_HOME:-$HOME/.kimi-code}/agents
mimo|MiMo Code|/fleet|mimo|$config/mimocode|$config/mimocode/agents
deepseek|DeepSeek Harness|/fleet|dsh|${DSH_HOME:-$HOME/.dsh}|
cursor|Cursor|/fleet|cursor|$HOME/.cursor|$HOME/.cursor/agents
grok|Grok Build|/fleet|grok|$HOME/.grok|$HOME/.grok/agents
copilot|Copilot CLI|/fleet|copilot||${COPILOT_HOME:-$HOME/.copilot}/agents
qwen|Qwen Code|/fleet|qwen|${QWEN_HOME:-$HOME/.qwen}|${QWEN_HOME:-$HOME/.qwen}/agents
droid|Factory Droid|/fleet|droid|$HOME/.factory|$HOME/.factory/droids
kilo|Kilo Code|/fleet|kilo|$config/kilo|$config/kilo/agents
kiro|Kiro|/fleet|kiro-cli|$HOME/.kiro|$HOME/.kiro/agents
auggie|Auggie|/skill:fleet|auggie|$HOME/.augment|$HOME/.augment/agents
LIST
}

lang=en
previous=
for argument in "$@"; do
    [ "$previous" = --lang ] && FLEET_LANG=$argument
    previous=$argument
done
case ${FLEET_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}} in
    es*) lang=es ;;
esac

t() {
    if [ "$lang" = es ]; then printf %s "$2"; else printf %s "$1"; fi
}

fancy=0
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != dumb ]; then
    case "${LC_ALL:-${LC_CTYPE:-${LANG:-}}}" in
        *[Uu][Tt][Ff]-8* | *[Uu][Tt][Ff]8*) fancy=1 ;;
    esac
fi

if [ "$fancy" = 1 ]; then
    case ${COLORTERM:-} in
        truecolor|24bit) accent_code='2;228;87;46' sea_code='2;31;131;128' ;;
        *) accent_code='5;166' sea_code='5;30' ;;
    esac
    reset=$(printf '\033[0m') bold=$(printf '\033[1m')
    accent=$(printf '\033[38;%sm' "$accent_code") sea=$(printf '\033[38;%sm' "$sea_code")
    muted=$(printf '\033[38;5;243m') alarm=$(printf '\033[38;5;167m')
    dot='·' ellipsis='…' cross='✗' arrow='→' rule='─────────────────────'
    tri_on='▸' tri_off='▹'
else
    reset='' bold='' accent='' sea='' muted='' alarm=''
    dot='-' ellipsis='...' cross='x' arrow='->' rule='---------------------'
    tri_on='>' tri_off='.'
fi

usage() {
    echo "$(t Usage Uso): curl -fsSL https://fleet.daer.dev/install.sh | sh -s -- [options]"
    echo
    echo "  --claude       $(t "link fleet into Claude Code" "enlaza fleet en Claude Code")"
    while IFS='|' read -r key name _; do
        echo "  $(pad "--$key" 14) $(t "link fleet into" "enlaza fleet en") $name"
    done <<LIST
$(shared_harnesses)
LIST
    echo "  -y, --yes      $(t "no questions; link every harness found" "sin preguntas; enlaza cada arnés encontrado")"
    echo "  --uninstall    $(t "remove the links and the installed copy" "quita los enlaces y la copia instalada")"
    echo "  --lang         $(t "en or es; by default, the one in your locale" "en o es; por defecto, el de tu sistema")"
    echo "  -h, --help     $(t "show this help" "muestra esta ayuda")"
    echo
    echo "  FLEET_VERSION  $(t "install this release instead of the latest (e.g. 1.0.0)" "instala esta versión en lugar de la última (p. ej. 1.0.0)")"
    echo "  FLEET_HOME     $(t "install here instead of ~/.local/share/fleet" "instala aquí en lugar de ~/.local/share/fleet")"
    echo "  FLEET_BASE     $(t "download releases from here instead of GitHub" "descarga las versiones desde aquí en lugar de GitHub")"
    echo "  FLEET_LANG     $(t "en or es, like --lang" "en o es, como --lang")"
    echo "  CLAUDE_CONFIG_DIR  $(t "Claude Code's config folder" "carpeta de configuración de Claude Code")"
    echo "  NO_COLOR       $(t "plain output, no colours" "salida simple, sin colores")"
}

columns() {
    size=$( (stty size </dev/tty) 2>/dev/null || true)
    case ${size#* } in
        '' | 0 | *[!0-9]*) echo 80 ;;
        *) echo "${size#* }" ;;
    esac
}

# printf pads by bytes, so each UTF-8 continuation byte widens the field by one.
pad() {
    extra=$(printf %s "$1" | LC_ALL=C tr -d '\000-\177\300-\377' | wc -c)
    printf "%-$((${2:-14} + extra))s" "$1"
}

# Cuts to a number of characters. Under LC_ALL=C awk sees bytes, and a UTF-8
# continuation byte (\200-\277) never starts a character.
clip() {
    printf %s "$1" | LC_ALL=C awk -v room="$2" -v more="$ellipsis" '
        function starts(c) { return c < "\200" || c >= "\300" }
        {
            n = 0
            for (i = 1; i <= length($0); i++) if (starts(substr($0, i, 1))) n++
            if (n <= room) { printf "%s", $0; exit }
            kept = ""; n = 0
            for (i = 1; i <= length($0); i++) {
                c = substr($0, i, 1)
                if (starts(c) && ++n > room - 1) break
                kept = kept c
            }
            if (room > 0) printf "%s%s", kept, more
        }'
}

tilde() {
    case $1 in
        "$HOME"/*) echo "~${1#"$HOME"}" ;;
        *) echo "$1" ;;
    esac
}

# Two cell rows print as one text row of half blocks. a is the lead, t the trailing pair.
mark_lines() {
    awk -v accent="$accent_code" -v sea="$sea_code" '
        function slot(role) { return role == "a" ? accent : role == "t" ? sea : "" }
        function fg(colour) { return "\033[38;" colour "m" }
        function bg(colour) { return "\033[48;" colour "m" }
        { rows[NR] = $0 }
        END {
            for (row = 1; row <= NR; row += 2) {
                line = ""
                for (column = 1; column <= 16; column++) {
                    top = slot(substr(rows[row], column, 1))
                    bottom = slot(substr(rows[row + 1], column, 1))
                    if (top == "" && bottom == "") line = line " "
                    else if (bottom == "") line = line fg(top) "▀\033[0m"
                    else if (top == "") line = line fg(bottom) "▄\033[0m"
                    else if (top == bottom) line = line fg(top) "█\033[0m"
                    else line = line fg(bottom) bg(top) "▄\033[0m"
                }
                print line
            }
        }' <<'CELLS'
                
 aaaaaaaa tttt  
 aaaaaaa  ttt   
 aaaaaa   tt    
 aaaaa    t     
 aaaa           
 aaa  tttttt    
 aa   ttttt     
 a    tttt      
      ttt       
 tttt tt        
 ttt  t         
 tt             
 t              
                
                
CELLS
}

greet() {
    echo
    if [ "$fancy" = 1 ] && [ "$(columns)" -ge 60 ]; then
        mark_lines >"$work/mark"
        awk 'NR == FNR { mark[FNR] = $0; marks = FNR; next } { fact[FNR + 1] = $0 }
            END { for (row = 1; row <= marks; row++) print "  " mark[row] "    " fact[row] }' "$work/mark" "$work/facts"
    else
        sed 's/^/  /' "$work/facts"
    fi
    echo
}

tris() {
    case $1 in
        0) echo "$accent$tri_on$muted $tri_off $tri_off$reset" ;;
        1) echo "$muted$tri_off $accent$tri_on$muted $tri_off$reset" ;;
        2) echo "$muted$tri_off $tri_off $accent$tri_on$reset" ;;
        *) echo "$accent$tri_on $tri_on $tri_on$reset" ;;
    esac
}

# A redrawn line that wraps leaves a copy behind on every frame, so each one
# stays inside the width the terminal has right now.
step_line() {
    room=$(($(columns) - 1 - 16 - $3 - 2))
    printf '\r  %s%s%s %s  %s\033[K' "$bold" "$(pad "$1" 13)" "$reset" "$2" "$(clip "$4" "$room")"
}

finish() {
    if [ "$fancy" = 1 ]; then
        step_line "$1" "${3:-$sea$(pad "$(t "done" listo)" 5)$reset}" "${4:-5}" "$2"
        echo
    else
        echo "  $(pad "$1" 13) $(pad "$(t "done" listo)" 5)  $2"
    fi
}

fail() {
    [ "$fancy" = 1 ] && printf '\r\033[K'
    echo
    echo "  $alarm$cross$reset $bold$1$reset"
    shift
    for line in "$@"; do echo "    $line"; done
    echo
    exit 1
}

# Runs a quiet command beside three cycling triangles, 120 ms a step.
with_tris() {
    label=$1 detail=$2
    shift 2
    "$@" </dev/null 2>>"$work/log" &
    pid=$!
    frame=0
    while [ "$fancy" = 1 ] && kill -0 "$pid" 2>/dev/null; do
        step_line "$label" "$(tris $((frame % 3)))" 5 "$detail"
        frame=$((frame + 1))
        sleep 0.12
    done
    wait "$pid"
}

sha256() {
    if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -c1-64
}

os_name() {
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        (. /etc/os-release && echo "${PRETTY_NAME:-Linux}")
    elif [ "$(uname -s)" = Darwin ]; then
        echo "macOS $(sw_vers -productVersion 2>/dev/null || true)"
    else
        uname -s
    fi
}

detect() {
    have_claude=0 found='' found_shared='' found_names=''
    if command -v claude >/dev/null 2>&1 || [ -d "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" ]; then
        have_claude=1 found="Claude Code"
    fi
    while IFS='|' read -r key name _ command folder _; do
        if command -v "$command" >/dev/null 2>&1 || { [ -n "$folder" ] && [ -d "$folder" ]; }; then
            found_shared="$found_shared $key"
            found_names="${found_names:+$found_names, }$name"
        fi
    done <<LIST
$(shared_harnesses)
LIST
    [ -n "$found_names" ] && found="${found:+$found, }$found_names"
    [ -n "$found" ] || found=$(t none ninguno)
}

resolve_version() {
    if [ -n "${FLEET_VERSION:-}" ]; then
        version=${FLEET_VERSION#v}
    else
        landed=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "$base/latest" 2>/dev/null || true)
        version=${landed##*/v}
    fi
    case $version in
        '' | *[!0-9.]* | .* | *. | *..*) bad=1 ;;
        *.*.*) bad=0 ;;
        *) bad=1 ;;
    esac
    if [ "$bad" = 1 ]; then
        fail "$(t "Couldn't work out the latest fleet release." "No pude averiguar la última versión de fleet.")" \
            "$(t "Pin one:" "Fija una:")  FLEET_VERSION=1.0.0 sh install.sh"
    fi
}

write_facts() {
    old=
    [ -r "$fleet_home/VERSION" ] && old=$(tr -d ' \n\r' <"$fleet_home/VERSION")
    if [ -z "$old" ]; then
        state=$(t "not yet" "todavía no")
    elif [ "$old" = "$version" ]; then
        state="$old $dot $(t reinstalling reinstalando)"
    else
        state="$(t Upgrading Actualizando) $old $arrow $version"
    fi
    room=$(($(columns) - 14))
    [ "$room" -ge 46 ] && room=$((room - 20))
    [ "$fancy" = 1 ] || room=1000
    {
        echo "${bold}fleet${reset}  ${muted}$(t installer instalador)${reset}"
        echo "$muted$rule$reset"
        echo "$(pad "$(t System Sistema)" 11)$(os_name) $dot $(uname -m)"
        echo "$(pad "$(t Installed Instalado)" 11)$state"
        echo "$(pad Release 11)$version"
        echo "$(pad "$(t Into En)" 11)$(tilde "$fleet_home")"
        echo "$(pad "$(t Found Encontrado)" 11)$(clip "$found" "$room")"
    } >"$work/facts"
}

# Moves the new tree into place; the old one comes back if the swap fails.
swap_in() {
    mkdir -p "$(dirname "$fleet_home")" || return 1
    had_old=0
    if [ -e "$fleet_home" ]; then
        mv "$fleet_home" "$fleet_home.old.$$" || return 1
        had_old=1
    fi
    if ! mv "$work/unpack/fleet-$version" "$fleet_home"; then
        [ "$had_old" = 1 ] && mv "$fleet_home.old.$$" "$fleet_home"
        return 1
    fi
    [ "$had_old" = 1 ] && rm -rf "$fleet_home.old.$$"
    return 0
}

# Links path $1 to the installed skill; anything real that sits there is kept as a backup.
link_skill() {
    mkdir -p "$(dirname "$1")" || return 1
    if [ -L "$1" ]; then
        ln -sfn "$fleet_home/skills/fleet" "$1"
        return
    fi
    if [ -e "$1" ]; then
        backup="$1.backup-$(date +%Y%m%d%H%M%S)"
        mv "$1" "$backup" || return 1
        echo "  $(t "Moved the existing" "Moví lo que había en") $(tilde "$1") $(t "to" "a") $(tilde "$backup")"
    fi
    ln -s "$fleet_home/skills/fleet" "$1"
}

ask() {
    # $1 question, $2 detected (1/0); sets answer=1 or 0
    if [ "$2" = 1 ]; then hint='[Y/n]'; else hint='[y/N]'; fi
    printf '  %s %s ' "$1" "$hint" >/dev/tty
    reply=
    read -r reply </dev/tty || reply=
    case $reply in
        [Yy]*) answer=1 ;;
        [Nn]*) answer=0 ;;
        *) answer=$2 ;;
    esac
}

choose() {
    [ "$explicit" = 0 ] || return 0
    want_claude=$have_claude want_shared=0
    [ -n "$found_shared" ] && want_shared=1
    if [ "$yes" = 0 ] && [ -r /dev/tty ] && (: </dev/tty) 2>/dev/null; then
        ask "$(t "Link fleet into Claude Code?" "¿Enlazar fleet en Claude Code?")" "$have_claude"; want_claude=$answer
        echo "  $(t "Most other harnesses share" "La mayoría de los demás arneses comparten") $(tilde "${agents_link%/fleet}")${found_names:+ ($found_names)}." >/dev/tty
        ask "$(t "Link fleet there?" "¿Enlazar fleet ahí?")" "$want_shared"; want_shared=$answer
        echo
    fi
    [ "$want_shared" = 0 ] || shared=$found_shared
}

link_all() {
    linked=0
    if [ "$want_claude" = 1 ]; then
        link_skill "$claude_link" || fail "$(t "Couldn't link" "No pude enlazar") $(tilde "$claude_link")."
        linked=1
        finish "$(t Linking Enlazando)" "Claude Code $arrow $(tilde "$claude_link")"
    fi
    if [ "$want_shared" = 1 ]; then
        link_skill "$agents_link" || fail "$(t "Couldn't link" "No pude enlazar") $(tilde "$agents_link")."
        linked=1
        names=
        while IFS='|' read -r key name _; do
            case " $shared " in *" $key "*) names="${names:+$names + }$name" ;; esac
        done <<LIST
$(shared_harnesses)
LIST
        finish "$(t Linking Enlazando)" "${names:-$(t "shared folder" "carpeta compartida")} $arrow $(tilde "$agents_link")"
    fi
}

outro() {
    echo
    if [ "$linked" = 0 ]; then
        echo "  $(t "fleet is installed but not linked into any harness. Link it by hand:" "fleet está instalado pero no enlazado en ningún arnés. Enlázalo a mano:")"
        echo "    ${bold}mkdir -p \"$(dirname "$claude_link")\" && ln -s \"$fleet_home/skills/fleet\" \"$claude_link\"$reset"
        echo "    ${bold}mkdir -p \"$(dirname "$agents_link")\" && ln -s \"$fleet_home/skills/fleet\" \"$agents_link\"$reset"
        echo "  $(t "(the second one serves every harness except Claude Code)" "(el segundo sirve a todos los arneses menos Claude Code)")"
        echo
        return
    fi
    echo "  $(t "Start with:" "Empieza con:")"
    [ "$want_claude" = 1 ] && echo "    $(pad "Claude Code" 17) ${bold}/fleet <task>$reset"
    if [ "$want_shared" = 1 ]; then
        while IFS='|' read -r key name call _; do
            case " $shared " in *" $key "*) echo "    $(pad "$name" 17) ${bold}$call <task>$reset" ;; esac
        done <<LIST
$(shared_harnesses)
LIST
        [ -n "$shared" ] || echo "    ${bold}/fleet <task>$reset"
    fi
    echo
    echo "  $(t "The first run in each harness does a one-time init: it picks the worker and checker models." \
        "La primera ejecución en cada arnés hace una configuración única: elige los modelos de worker y checker.")"
    case " $shared " in *" codex "*) echo "  $(t "In Codex, restart it after that init so it sees the new agents." "En Codex, reinícialo tras esa configuración para que vea los agentes nuevos.")" ;; esac
    if [ -n "$old" ] && [ "$old" != "$version" ]; then
        echo "  $(t "Your links and the agent files from that init are untouched." "Tus enlaces y los archivos de agentes de esa configuración siguen intactos.")"
    fi
    echo "  $(t "Run the same command again any time to update." "Vuelve a ejecutar el mismo comando cuando quieras para actualizar.")"
    echo
}

unlink_skill() {
    if [ -L "$1" ]; then
        target=$(readlink "$1")
        case $target in
            "$fleet_home"/*)
                rm -f "$1"
                echo "  $(t Removed Quitado) $(tilde "$1")"
                ;;
            *) echo "  $(t Kept Conservado) $(tilde "$1") ($(t "it points outside" "apunta fuera de") $(tilde "$fleet_home"))" ;;
        esac
    elif [ -e "$1" ]; then
        echo "  $(t Kept Conservado) $(tilde "$1") ($(t "not a link" "no es un enlace"))"
    fi
}

uninstall() {
    echo
    unlink_skill "$claude_link"
    unlink_skill "$agents_link"
    rm -rf "$fleet_home"
    echo "  $(t Removed Quitado) $(tilde "$fleet_home")"
    echo
    kept=
    while IFS='|' read -r _ _ _ _ _ agents; do
        [ -n "$agents" ] || continue
        for file in "$agents"/fleet-worker.* "$agents"/fleet-checker.*; do
            [ -f "$file" ] || continue
            [ -n "$kept" ] || echo "  $(t "The agent files from the init are kept. Delete them by hand if you want them gone:" \
                "Los archivos de agentes de la configuración se conservan. Bórralos a mano si quieres:")"
            kept=1
            echo "    $(tilde "$file")"
        done
    done <<LIST
|||||${CLAUDE_CONFIG_DIR:-$HOME/.claude}/agents
$(shared_harnesses)
LIST
    [ -z "$kept" ] || echo
}

main() {
    want_claude=0 want_shared=0 shared='' explicit=0 yes=0 remove=0
    skip=0
    for argument in "$@"; do
        if [ "$skip" = 1 ]; then
            skip=0
            case $argument in en | es) continue ;; esac
            echo "$(t "--lang needs en or es" "--lang necesita en o es"): $argument" >&2; usage >&2; exit 2
        fi
        case $argument in
            --claude) want_claude=1 explicit=1 ;;
            -y | --yes) yes=1 ;;
            --uninstall) remove=1 ;;
            --lang)
                skip=1
                ;;
            -h | --help) usage; exit 0 ;;
            *)
                case "|$(shared_harnesses | cut -d '|' -f 1 | tr '\n' '|')" in
                    *"|${argument#--}|"*) known=${argument#--} ;;
                    *) known= ;;
                esac
                if [ -z "$known" ] || [ "$argument" != "--$known" ]; then
                    echo "$(t "Unknown option" "Opción desconocida"): $argument" >&2; usage >&2; exit 2
                fi
                shared="$shared $known" want_shared=1 explicit=1
                ;;
        esac
    done

    [ "$skip" = 1 ] && { printf '%s\n' "$(t "--lang needs en or es" "--lang necesita en o es")" >&2; usage >&2; exit 2; }

    work=$(mktemp -d)
    trap 'rm -rf "$work"; [ "$fancy" = 1 ] && printf "\033[?25h"' EXIT
    trap 'exit 130' INT TERM

    case $fleet_home in
        "" | / | "$HOME" | "$HOME"/) bad_home=1 ;;
        *) bad_home=0 ;;
    esac
    if [ "$bad_home" = 1 ] || { [ -e "$fleet_home" ] && ! { [ -f "$fleet_home/VERSION" ] && [ -f "$fleet_home/skills/fleet/SKILL.md" ]; }; }; then
        fail "$(t "Refusing to touch $fleet_home: it is not a fleet install." "Me niego a tocar $fleet_home: no es una instalación de fleet.")" \
            "$(t "Point FLEET_HOME at an empty or new folder." "Apunta FLEET_HOME a una carpeta nueva o vacía.")"
    fi

    if [ "$remove" = 1 ]; then
        uninstall
        return
    fi

    for tool in curl tar gzip; do
        command -v "$tool" >/dev/null 2>&1 || fail "$(t "$tool is needed to install fleet." "Hace falta $tool para instalar fleet.")" \
            "$(t "Install $tool, then run this again." "Instala $tool y vuelve a ejecutar esto.")"
    done
    resolve_version
    detect
    write_facts
    greet
    [ "$fancy" = 1 ] && printf '\033[?25l'

    host=$(echo "$base" | awk -F/ '{ print $3 }')
    [ -n "$host" ] || host=$(t "local files" "archivos locales")
    release="$base/download/v$version"
    asset=fleet-$version.tar.gz
    signal=$(t Signal Señal)
    with_tris "$signal" "$host" curl -fsSL -o "$work/SHA256SUMS" "$release/SHA256SUMS" ||
        fail "$(t "Couldn't reach $host for release $version." "No pude conectar con $host para la versión $version.")" \
            "$(t "Check your connection. If $version is not a published release, drop FLEET_VERSION." \
                "Revisa tu conexión. Si $version no es una versión publicada, quita FLEET_VERSION.")"
    finish "$signal" "$host $(t reachable responde)" "$(tris 3)"

    fetching=$(t Fetching Descargando)
    with_tris "$fetching" "$asset" curl -fsSL -o "$work/$asset" "$release/$asset" ||
        fail "$(t "The download stopped before it finished." "La descarga se cortó antes de terminar.")" \
            "$(t "Check your connection and run the same command again." "Revisa tu conexión y vuelve a ejecutar el mismo comando.")"
    finish "$fetching" "$asset" "$(tris 3)"

    expected=$(awk -v name="$asset" '$2 == name || $2 == "*" name { print $1 }' "$work/SHA256SUMS")
    if [ -z "$expected" ] || [ "$expected" != "$(sha256 "$work/$asset")" ]; then
        fail "$(t "The download does not match its SHA-256 checksum, so nothing was installed." \
            "La descarga no coincide con su suma SHA-256, así que no se instaló nada.")" \
            "$(t "Run the same command again. If it keeps failing, open an issue:" \
                "Vuelve a ejecutar el mismo comando. Si sigue fallando, abre una incidencia:")" \
            "https://github.com/DanielEsc0911/fleet/issues"
    fi
    finish "$(t Verifying Verificando)" "$(t "SHA-256 matches" "SHA-256 coincide")"

    mkdir "$work/unpack"
    { tar -xzf "$work/$asset" -C "$work/unpack" 2>>"$work/log" && [ -f "$work/unpack/fleet-$version/skills/fleet/SKILL.md" ]; } ||
        fail "$(t "The download passed its checksum but is not a fleet release." "La descarga pasó la suma de control pero no es una versión de fleet.")" \
            "$(t "Run the same command again." "Vuelve a ejecutar el mismo comando.")"
    swap_in || fail "$(t "Couldn't write to" "No pude escribir en") $(tilde "$fleet_home")." \
        "$(t "Pick a folder you own:" "Elige una carpeta tuya:")  FLEET_HOME=\$HOME/fleet sh install.sh"
    finish "$(t Unpacking Extrayendo)" "$(tilde "$fleet_home")"

    choose
    link_all
    [ "$fancy" = 1 ] && printf '\033[?25h'
    outro
}

main "$@"
