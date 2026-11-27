#!/usr/bin/env bash
# Fix permanente audio CS8409 (Linux 7.3+) + Pacman hook anti-regressione DKMS per MacBookPro14,1
# Eseguire con: sudo bash /home/ubermensch/scripts/fix-audio-permanent.sh

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Esegui come root: sudo bash $0" >&2
    exit 1
fi

echo "=== [1/4] Patch Linux 7.3+ (jacktbl linked list) su cirrus_apple.h ==="
python3 - <<'PY'
p = "/usr/local/src/snd_hda_macbookpro/patch_cirrus/cirrus_apple.h"
s = open(p).read()

if "KERNEL_VERSION(7, 3, 0)" in s:
    print("Patch Linux 7.3+ già presente in cirrus_apple.h, salto.")
else:
    old1 = """static struct hda_jack_tbl *
cs8409_any_jack_tbl_get_from_nid(struct hda_codec *codec, hda_nid_t nid)
{
        struct hda_jack_tbl *jack = codec->jacktbl.list;
        int i;

        if (!nid || !jack)
                return NULL;
        for (i = 0; i < codec->jacktbl.used; i++, jack++)
                if (jack->nid == nid)
                        return jack;
        return NULL;
}"""

    new1 = """static struct hda_jack_tbl *
cs8409_any_jack_tbl_get_from_nid(struct hda_codec *codec, hda_nid_t nid)
{
#if LINUX_VERSION_CODE >= KERNEL_VERSION(7, 3, 0)
        struct hda_jack_tbl *jack;

        if (!nid)
                return NULL;
        for (jack = codec->jacktbl; jack; jack = jack->next)
                if (jack->nid == nid)
                        return jack;
        return NULL;
#else
        struct hda_jack_tbl *jack = codec->jacktbl.list;
        int i;

        if (!nid || !jack)
                return NULL;
        for (i = 0; i < codec->jacktbl.used; i++, jack++)
                if (jack->nid == nid)
                        return jack;
        return NULL;
#endif
}"""

    old2 = """        if (jack)
                return jack;
        jack = snd_array_new(&codec->jacktbl);
        if (!jack)
                return NULL;
        jack->nid = nid;
#if LINUX_VERSION_CODE >= KERNEL_VERSION(5, 8, 0)
        jack->dev_id = dev_id;
#endif
        jack->jack_dirty = 1;
        if (existing_nid_jack) {
                jack->tag = existing_nid_jack->tag;

                /*
                 * Copy jack_detect from existing_nid_jack to avoid
                 * snd_hda_jack_detect_enable_callback_mst() making multiple
                 * SET_UNSOLICITED_ENABLE calls on the same pin.
                 */
                jack->jack_detect = existing_nid_jack->jack_detect;
        } else {
                jack->tag = codec->jacktbl.used;
        }"""

    new2 = """        if (jack)
                return jack;
#if LINUX_VERSION_CODE >= KERNEL_VERSION(7, 3, 0)
        jack = kzalloc(sizeof(*jack), GFP_KERNEL);
        if (!jack)
                return NULL;
        jack->nid = nid;
        jack->dev_id = dev_id;
        jack->jack_dirty = 1;
        if (!codec->jacktbl)
                codec->jacktbl = jack;
        else
                codec->jacktbl_last->next = jack;
        codec->jacktbl_last = jack;
        codec->jacktbl_used++;
#else
        jack = snd_array_new(&codec->jacktbl);
        if (!jack)
                return NULL;
        jack->nid = nid;
#if LINUX_VERSION_CODE >= KERNEL_VERSION(5, 8, 0)
        jack->dev_id = dev_id;
#endif
        jack->jack_dirty = 1;
#endif
        if (existing_nid_jack) {
                jack->tag = existing_nid_jack->tag;

                /*
                 * Copy jack_detect from existing_nid_jack to avoid
                 * snd_hda_jack_detect_enable_callback_mst() making multiple
                 * SET_UNSOLICITED_ENABLE calls on the same pin.
                 */
                jack->jack_detect = existing_nid_jack->jack_detect;
        } else {
#if LINUX_VERSION_CODE >= KERNEL_VERSION(7, 3, 0)
                jack->tag = codec->jacktbl_used;
#else
                jack->tag = codec->jacktbl.used;
#endif
        }"""

    old3 = """void cs_8409_dump_callback(struct hda_codec *codec)
{
        struct hda_jack_tbl *jack = codec->jacktbl.list;
        int i;
        struct hda_jack_callback *cb;

        for (i = 0; i < codec->jacktbl.used; i++, jack++) {
                for (cb = jack->callback; cb; cb = cb->next) {
\t\t        printk("snd_hda_intel: cs_8409_dump_callback jack num %d nid 0x%02x tag 0x%08x func %pF\\n",i,jack->nid,jack->tag,cb->func);
                }
        }

        return;
}"""

    new3 = """void cs_8409_dump_callback(struct hda_codec *codec)
{
#if LINUX_VERSION_CODE >= KERNEL_VERSION(7, 3, 0)
        struct hda_jack_tbl *jack;
        int i = 0;
        struct hda_jack_callback *cb;

        for (jack = codec->jacktbl; jack; jack = jack->next, i++) {
                for (cb = jack->callback; cb; cb = cb->next) {
\t\t        printk("snd_hda_intel: cs_8409_dump_callback jack num %d nid 0x%02x tag 0x%08x func %pF\\n",i,jack->nid,jack->tag,cb->func);
                }
        }
#else
        struct hda_jack_tbl *jack = codec->jacktbl.list;
        int i;
        struct hda_jack_callback *cb;

        for (i = 0; i < codec->jacktbl.used; i++, jack++) {
                for (cb = jack->callback; cb; cb = cb->next) {
\t\t        printk("snd_hda_intel: cs_8409_dump_callback jack num %d nid 0x%02x tag 0x%08x func %pF\\n",i,jack->nid,jack->tag,cb->func);
                }
        }
#endif

        return;
}"""

    assert old1 in s, "old1 non trovato"
    assert old2 in s, "old2 non trovato"
    assert old3 in s, "old3 non trovato"
    s = s.replace(old1, new1).replace(old2, new2).replace(old3, new3)
    open(p, "w").write(s)
    print("OK: patch Linux 7.3+ applicata a cirrus_apple.h.")
PY

echo "=== [2/4] Compilazione e installazione DKMS snd_hda_macbookpro ==="
dkms remove snd_hda_macbookpro/0.1 --all 2>/dev/null || true
chmod +x /usr/local/src/snd_hda_macbookpro/dkms.sh
(cd /usr/local/src/snd_hda_macbookpro && ./dkms.sh)

echo "=== [3/4] Installazione Pacman Hook anti-regressione DKMS ==="
cat <<'EOF' > /usr/local/bin/verify-macbook-dkms.sh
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
EOF
chmod +x /usr/local/bin/verify-macbook-dkms.sh

mkdir -p /etc/pacman.d/hooks
cat <<'EOF' > /etc/pacman.d/hooks/99-verify-macbook-dkms.hook
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = linux
Target = linux-headers
Target = dkms

[Action]
Description = Verifica moduli DKMS critici MacBook Pro A1708 (audio/SMC/webcam)...
When = PostTransaction
Exec = /usr/local/bin/verify-macbook-dkms.sh
EOF

echo "=== [4/4] Verifica finale DKMS ==="
/usr/local/bin/verify-macbook-dkms.sh
dkms status
rm -f /tmp/patch_cs8409.py

echo ""
echo "Fatto! Riavvia (oppure ricarica snd_hda_intel) per attivare subito l'audio dagli speaker."
