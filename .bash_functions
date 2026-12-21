# Custom .bashrc functions:
# Date: 2019-07-04
# Comment: fixed sourcing errors with explicit function definition
# updated: 2026-12-15

fprhost () {
# get fingerprint of host(s) prior to ssh
# 1st get host ip address: https://stackoverflow.com/questions/21336126
    local a=$(ip route get 8.8.8.8 | awk -F"src " 'NR==1{split($2,a," ");print a[1]}')
    local f=$(mktemp)
    ssh-keyscan "${1:-$a}" > "$f" 2>/dev/null
    ssh-keygen -lf "$f"
    rm -f "$f"
}

fprnet () {
# parallel scan subnet; returns sorted ssh fingerprints [-a | -t type]
    local key_opts=(-t ed25519)
    local OPTIND opt

    while getopts "at:" opt; do
        case "$opt" in
            a) key_opts=() ;;
            t) key_opts=(-t "$OPTARG") ;;
            *) echo "Usage: fprnet [-a | -t key_type] [subnet_prefix]" >&2; return 1 ;;
        esac
    done
    shift $((OPTIND - 1))

    # Default to 192.168.3, strip any trailing dot or .0/24 if provided
    local subnet="${1:-192.168.3}"
    subnet="${subnet%.0/24}"
    subnet="${subnet%.}"

    local f
    f=$(mktemp)
    printf "${subnet}.%d\n" {1..254} | xargs -P 32 -n 8 ssh-keyscan -T 1 "${key_opts[@]}" > "$f" 2>/dev/null

    if [[ -s "$f" ]]; then
        {
            printf "IP\tTYPE\tBITS\tFINGERPRINT\n"
            ssh-keygen -lf "$f" | awk '{
                gsub(/[()]/, "", $4)
                printf "%s\t%s\t%s\t%s\n", $3, $4, $1, $2
            }' | sort -V
        } | column -t -s $'\t'
    else
        echo "No SSH hosts found on ${subnet}.0/24."
    fi

    rm -f "$f"
}


gethist () {
# save unique commands from ~/.bash_history
# awk source-1: https://stackoverflow.com/questions/11532157/
# awk source-2: https://stackoverflow.com/questions/1444406/
    if [ -d ~/bash-history ]; then
        awk '!x[$0]++' ~/.bash_history > ~/bash-history/"$(date +%F_%T)"
    else
        printf "bash-history directory not found\n"
    fi
}

goup () {
# cd up n levels; allows for cd -; tests for valid number of levels
    local i=${1:-1}
    max=$(pwd | awk -F/ '{print NF-2}')
    if [ "$i" -le 0 ] || [ "$i" -gt "$max" ]; then
        cd "$HOME" || exit
    else
        cd "$( printf '%0.s../' $(seq 1 "$i") )" || exit
    fi
}

gpgfprfmt () {
# reformat gpg fingerprint with colons
    gpg -k "$1"
    printf '%s %s\n' 'colon formatted full fingerprint for' "$1"
    gpg -k --with-colons "$1" | grep fpr | sed 's/[fpr|:]//g;s/../&:/g;s/:$//g'
}

makehist () {
# create a file containing ALL unique commands in ~/bash-history directory
# awk source-1: https://stackoverflow.com/questions/11532157/
# awk source-2: https://stackoverflow.com/questions/1444406/
    if [ -d ~/bash-history ]; then
        cd "$HOME"
        sed 's/^[ ]*[0-9]\+[ ]*//' ~/bash-history/* | \
        awk '!x[$0]++' > ~/allhistory.txt
    else
        printf "bash-history directory not found\n"
    fi
}

rccheck () {
# show uninstalled (rc) packages
    dpkg -l | awk '/^rc/ {print $2}'
}

rcpurge () {
# purge uninstalled (rc) packages
    local pkgs
    mapfile -t pkgs < <(rccheck)

    if (( ${#pkgs[@]} == 0 )); then
        echo "No rc packages to purge."
        return 0
    fi

    sudo apt purge "${pkgs[@]}"
}

kernelcheck () {
# show orphaned kernel directories in /lib/modules and /usr/src
    local installed
    installed=$(dpkg-query -W -f='${Status}\t${Package}\n' 'linux-image-[0-9]*' 'linux-headers-[0-9]*' 2>/dev/null \
        | awk -F'\t' '$1 == "install ok installed" {
            sub(/^linux-(image|headers)-/, "", $2)
            print $2
        }' | sort -u)

    local dir ver found=0

    for dir in /lib/modules/*; do
        [[ -d "$dir" ]] || continue
        ver=$(basename "$dir")
        if ! grep -qxF "$ver" <<< "$installed"; then
            printf "Orphaned module dir: %s\n" "$dir"
            found=1
        fi
    done

    for dir in /usr/src/linux-headers-*; do
        [[ -d "$dir" ]] || continue
        ver=${dir#/usr/src/linux-headers-}
        if ! grep -qxF "$ver" <<< "$installed"; then
            printf "Orphaned header dir: %s\n" "$dir"
            found=1
        fi
    done

    (( found == 0 )) && echo "No orphaned kernel directories found."
}

shoalias () {
# list custom aliases and commands in ~/.bash_aliases
    [[ -f ~/.bash_aliases ]] || return 1

    local green=$'\033[0;32m'
    local reset=$'\033[0m'

    awk -F'=' -v g="$green" -v r="$reset" '
    /^alias / {
        name = $1
        sub(/^alias /, "", name)
        cmd = substr($0, index($0, "=") + 1)
        gsub(/^'\''|'\''$|^"|"$/, "", cmd)
        printf "%s%-16s%s  %s\n", g, name, r, cmd
    }' ~/.bash_aliases
}

shofuncs () {
# list functions and descriptions in ~/.bash_functions
    [[ -f ~/.bash_functions ]] || return 1

    local green=$'\033[0;32m'
    local reset=$'\033[0m'

    awk -v g="$green" -v r="$reset" '
    /^[a-zA-Z0-9_-]+ ?\(\)/ {
        sub(/ *\{/, "", $0)
        func_name = $0
        getline desc
        printf "%s%-16s%s  %s\n", g, func_name, r, desc
    }' ~/.bash_functions
}

utc () {
# show time in UTC
    date -Ru | awk '{printf "%s %s\n", $4, $5 }'
}
