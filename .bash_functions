# Custom .bashrc functions:
# Date: 2019-07-04
# Comment: fixed sourcing errors with explicit function definition
# updated: 2026-12-08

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
# get fingerprints of any systems on 192.168.3.0/24 subnet
    local f=$(mktemp)
    ssh-keyscan 192.168.3.{1..255} > "$f" 2>/dev/null
    ssh-keygen -lf "$f"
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

shofuncs () {
# list functions in ~/.bash_functions (use -h for descriptions)
    [[ -f ~/.bash_functions ]] || return 1

    local green=$'\033[0;32m'
    local reset=$'\033[0m'

    case "$1" in
        -h|--hint)
            grep --no-group-separator -A 1 -E '^[a-zA-Z0-9_-]+ ?\(\)' ~/.bash_functions \
                | sed -E "s/^([a-zA-Z0-9_-]+ ?\(\)) *\{/${green}\1${reset}/"
            ;;
        "")
            grep -E '^[a-zA-Z0-9_-]+ ?\(\)' ~/.bash_functions \
                | sed -E "s/^([a-zA-Z0-9_-]+ ?\(\)) *\{/${green}\1${reset}/"
            ;;
        \?|*)
            echo "Usage: shofuncs [-h|--hint]"
            return 1
            ;;
    esac
}

utc () {
# show time in UTC
    date -Ru | awk '{printf "%s %s\n", $4, $5 }'
}
