#!/usr/bin/env bash
#prevents issues when running your script on another distro where bash is not at the assumed location. For example, #!/bin/bash would fail on Debian if bash was moved to /usr/bin/bash
#bash_strict_mode.md


set -euo pipefail
#-e: Exit when any executed command return non-zero code. 
#-u: Error out in case an undefined variable is substituted. While this is not always an error as a fair deal of correct code can be written while substituting undefined variables, typos or messed up refactorings manifests this way fairly often.
#-o#: Prevents errors in a pipeline from being masked. If any command in a pipeline fails, that return code will be used as the return code of the whole pipeline.


#-------- CONFIG --------

#List of folders to back up (absolute paths recommended)
SOURCES=(
  "/home/userbob/Documents"
  "/home/userbob/Pictures"
  "/home/userbob/Downloads"
  "/home/userbob/Desktop"
  "/home/userbob/IMSProg"
  "/home/userbob/Music"
  "/home/userbob/Scripts"
  "/home/userbob/Set\ background"
  "/home/userbob/TcryptVol"
  "/home/userbob/Videos"
  "/home/userbob/.config"
  "/home/userbob/.local"
  "/home/userbob/.ssh"
)

#Backup destination (local disk, external drive, or mounted NAS)
BACKUP_DEST="/media/userbob/USB_Backup"

#Log file
LOGFILE="$BACKUP_DEST/backup.log"

#rsync options - modify these to your requirements
RSYNC_OPTS=(
  -a        #archive mode (recursive, preserve perms, times, symlinks, etc.)
  -v        #verbose
  --delete  #delete files in backup that were deleted from source
  --human-readable
)

#-------- SCRIPT --------
#Check destination location exists
if mount | grep $BACKUP_DEST > /dev/null; then
  echo "===== Backup started: $(date) =====" >> "$LOGFILE"
  for SRC in "${SOURCES[@]}"; do
    if [[ -d "$SRC" ]]; then
      DEST="$BACKUP_DEST$(dirname "$SRC")"
      mkdir -p "$DEST"
      echo "Backing up $SRC -> $DEST" >> "$LOGFILE"
      rsync "${RSYNC_OPTS[@]}" "$SRC/" "$DEST/$(basename "$SRC")/" >> "$LOGFILE" 2>&1
    else
      echo "WARNING: Source not found: $SRC" >> "$LOGFILE"
    fi
  done
  echo "===== Backup finished: $(date) =====" >> "$LOGFILE"
  echo "" >> "$LOGFILE"
  echo "See $LOGFILE for results."
else
    echo "Are you certain that $BACKUP_DEST is mounted?"
fi

