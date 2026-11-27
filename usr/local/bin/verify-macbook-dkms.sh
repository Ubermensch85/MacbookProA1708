#!/usr/bin/env bash
# Verifica post-aggiornamento che tutti i moduli DKMS critici del MacBookPro14,1 siano installati
set -u

KVER=$(pacman -Q linux 2>/dev/null | awk '{print $2}' | sed 's/\.arch/-arch/')
[[ -z "$KVER" ]] && KVER=$(uname -r)

MISSING=()
for mod in applesmc-next facetimehd snd_hda_macbookpro; do
    if ! dkms status | grep -qE "^${mod}/.*, ${KVER}, .*: installed"; then
        MISSING+=("$mod")
    fi
done

if (( ${#MISSING[@]} > 0 )); then
    echo ""
    echo -e "\033[1;31m========================================================================\033[0m"
    echo -e "\033[1;31m[ATTENZIONE MACBOOK A1708] Moduli DKMS NON installati per ${KVER}:\033[0m"
    echo -e "\033[1;33m  -> ${MISSING[*]}\033[0m"
    echo -e "\033[1;31mControlla /var/lib/dkms/<modulo>/*/build/make.log prima di riavviare!\033[0m"
    echo -e "\033[1;31m========================================================================\033[0m"
    echo ""
else
    echo -e "\033[1;32m[MacBook A1708] Tutti i moduli DKMS (applesmc-next, facetimehd, snd_hda_macbookpro) OK per ${KVER}.\033[0m"
fi
