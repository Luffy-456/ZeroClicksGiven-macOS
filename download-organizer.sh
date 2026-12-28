
#!/bin/bash

DOWNLOADS="$HOME/Downloads"

shopt -s nullglob

for file in "$DOWNLOADS"/*; do

    # Ignore directories and symbolic links
    [[ -f "$file" && ! -L "$file" ]] || continue

    filename="${file##*/}"

    # Extract lowercase extension
    if [[ "$filename" == *.* ]]; then
        ext=$(printf '%s' "${filename##*.}" | tr '[:upper:]' '[:lower:]')
    else
        ext=""
    fi

    # Ignore incomplete downloads
    case "$ext" in
        crdownload|download|part|partial|tmp|temp|filepart|opdownload|aria2|'!qb')
            continue ;;
    esac

    # Wait until file is at least 30 seconds old
    modified=$(stat -f %m "$file") || continue
    now=$(date +%s)

    (( now - modified < 30 )) && continue

    # Ignore files currently in use
    if /usr/sbin/lsof "$file" >/dev/null 2>&1; then
        continue
    fi

    # Categorize files
    case "$ext" in

        jpg|jpeg|png|gif|webp|heic|heif|svg|ico|bmp|tiff|tif|avif|jfif|jxl)
            folder="Images" ;;

        raw|cr2|cr3|nef|arw|dng|orf|raf|rw2)
            folder="Images/RAW" ;;

        mp4|mkv|mov|avi|webm|m4v|flv|wmv|mpeg|mpg|3gp|mts|m2ts|vob)
            folder="Videos" ;;

        mp3|flac|wav|m4a|aac|ogg|opus|wma|aiff|aif|alac|amr|mid|midi|ape|mka)
            folder="Audio" ;;

        pdf)
            folder="Documents/PDF" ;;

        doc|docx|txt|rtf|odt|pages|tex|md|markdown|log|wps)
            folder="Documents" ;;

        epub|mobi|azw|azw3|fb2|djvu|cbz|cbr)
            folder="Ebooks" ;;

        bib|ris|enw|nbib)
            folder="Research" ;;

        xlsx|xls|xlsm|xlsb|csv|tsv|ods|numbers)
            folder="Spreadsheets" ;;

        ppt|pptx|pptm|pps|ppsx|odp)
            folder="Presentations" ;;

        zip|rar|7z|tar|gz|xz|bz2|zst|tgz|tbz|tbz2|txz|lz|lz4|lzma|cab|001)
            folder="Archives" ;;

        dmg|pkg|mpkg)
            folder="Applications/macOS" ;;

        exe|msi|msix|appx|appxbundle|msixbundle)
            folder="Applications/Windows" ;;

        deb|rpm|appimage|flatpak|flatpakref|snap)
            folder="Applications/Linux" ;;

        apk|apks|xapk|apkm|aab)
            folder="Android/Applications" ;;

        dex|odex|vdex|oat|smali|arsc)
            folder="Android/Development" ;;

        ipa)
            folder="Applications/iOS" ;;

        c|cpp|cc|cxx|h|hpp|hxx)
            folder="Code/CPP" ;;

        java|class|jar|war|ear|kt|kts)
            folder="Code/Java-Kotlin" ;;

        py|pyw|pyc|ipynb|whl|pyi)
            folder="Code/Python" ;;

        html|htm|css|scss|sass|less|js|jsx|mjs|cjs|tsx|vue|svelte|wasm)
            folder="Code/Web" ;;

        ts)
            if /usr/bin/file -b "$file" | grep -qi 'MPEG'; then
                folder="Videos"
            else
                folder="Code/Web"
            fi ;;

        go|rs|zig|swift|cs|rb|php|dart|lua|r|pl|scala|ex|exs|hs|clj|asm|s|vb)
            folder="Code/Other" ;;

        sh|bash|zsh|fish|bat|cmd|ps1)
            folder="Code/Scripts" ;;

        json|jsonc|xml|yaml|yml|toml|ini|conf|cfg|plist|properties|gradle)
            folder="Code/Configuration" ;;

        patch|diff)
            folder="Code/Patches" ;;

        sql|db|sqlite|sqlite3|mdb|accdb|dbf|duckdb)
            folder="Databases" ;;

        parquet|feather|h5|hdf5|pkl|pickle|onnx|pt|pth|tflite|safetensors|gguf|npy|npz|arff|keras|joblib)
            folder="Data Science" ;;

        ttf|otf|woff|woff2|eot|ttc)
            folder="Fonts" ;;

        img|iso|bin|rawimg|simg|elf|mbn|dtb|dtbo|br)
            folder="Disk Images" ;;

        vmdk|vdi|vhd|vhdx|ova|ovf|qcow|qcow2)
            folder="Virtual Machines" ;;

        ko|so|dylib|dll|lib|a|o)
            folder="Development/Libraries" ;;

        pem|crt|cer|p12|pfx|jks|keystore|pub|gpg|asc|csr)
            folder="Certificates" ;;

        key)
            if grep -aqm1 'PRIVATE KEY' "$file"; then
                folder="Certificates"
            else
                folder="Presentations"
            fi ;;

        psd|psb|ai|eps|xd|fig|sketch|xcf|afdesign|afphoto)
            folder="Design" ;;

        blend|obj|fbx|stl|gltf|glb|dae|3ds|dwg|dxf|step|stp|iges|ply|3mf)
            folder="3D Models" ;;

        srt|ass|ssa|vtt|sub|idx)
            folder="Subtitles" ;;

        torrent)
            folder="Torrents" ;;

        eml|msg|mbox|pst|ost)
            folder="Emails" ;;

        ics|vcf|vcard)
            folder="Personal" ;;

        crx|xpi)
            folder="Browser Extensions" ;;

        url|webloc|lnk)
            folder="Shortcuts" ;;

        bak|backup|old|orig)
            folder="Backups" ;;

        *)
            folder="Others" ;;

    esac

    destination="$DOWNLOADS/$folder"

    # Create folder ONLY when a matching file exists
    if [[ ! -d "$destination" ]]; then
        mkdir -p "$destination" || continue
    fi

    # Prevent overwriting existing files
    target="$destination/$filename"
    count=1

    while [[ -e "$target" || -L "$target" ]]; do
        target="$destination/${count}_$filename"
        ((count++))
    done

    # Move the file
    if mv -n "$file" "$target" && [[ ! -e "$file" ]]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') | $filename -> $folder/"
    fi

done

